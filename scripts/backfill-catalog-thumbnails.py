#!/usr/bin/env python3
"""Generate 256px WebP thumbnails from already-imported private reference images.

Dry run by default. Uses the same local service-role configuration as the importers.
No external image requests and no changes to the original images.
"""
import argparse
import hashlib
import importlib.util
import io
import re
import urllib.parse
import urllib.request
from pathlib import Path

spec = importlib.util.spec_from_file_location("miniset_shared", Path(__file__).with_name("import-miniset.py"))
shared = importlib.util.module_from_spec(spec)
spec.loader.exec_module(shared)

BUCKET = "catalog-reference"
PATH = re.compile(r"(miniset|warhammer)/[A-Za-z0-9-]+\.webp\Z")


def thumbnail(data):
    from PIL import Image
    with Image.open(io.BytesIO(data), formats=["WEBP"]) as image:
        if image.width * image.height > 30_000_000:
            raise ValueError("Reference exceeds pixel limit")
        image.thumbnail((256, 256))
        output = io.BytesIO()
        image.convert("RGB").save(output, "WEBP", quality=78)
        return output.getvalue()


def download(db, path):
    url = db.url + "/storage/v1/object/authenticated/" + BUCKET + "/" + urllib.parse.quote(path)
    headers = {"apikey": db.key, "Authorization": "Bearer " + db.key}
    with db.opener.open(urllib.request.Request(url, headers=headers), timeout=30) as response:
        payload = response.read(5 * 1024 * 1024 + 1)
    if len(payload) > 5 * 1024 * 1024:
        raise ValueError("Reference exceeds bucket size limit")
    return payload


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="Upload thumbnails and update asset rows")
    parser.add_argument("--limit", type=int, default=0, help="Limit asset rows; 0 means all")
    args = parser.parse_args()
    if args.limit < 0:
        parser.error("--limit cannot be negative")
    db = shared.Supabase()
    # Materialize before updating rows so offset pagination doesn't skip rows.
    rows = [row for row in db.pages("catalog_assets", {
        "select": "id,storage_path", "kind": "eq.reference_image",
        "is_available": "eq.true", "thumbnail_path": "is.null", "order": "id.asc",
    }) if PATH.fullmatch(row.get("storage_path") or "")]
    if args.limit:
        rows = rows[:args.limit]
    print(f"{len(rows)} reference assets need thumbnails")
    if not args.apply:
        print("Dry run: pass --apply to write thumbnails.")
        return
    uploaded = set()
    for row in rows:
        path = row["storage_path"]
        name = "thumbs/" + hashlib.sha256(path.encode()).hexdigest() + ".webp"
        if name not in uploaded:
            payload = thumbnail(download(db, path))
            db.request("/storage/v1/object/" + BUCKET + "/" + name, "POST", payload, "image/webp", {"x-upsert": "true"})
            uploaded.add(name)
        db.request("/rest/v1/catalog_assets?" + urllib.parse.urlencode({"id": "eq." + row["id"], "storage_path": "eq." + path}),
                   "PATCH", {"thumbnail_path": name})
        print(f"Thumbnail ready: {path}", flush=True)


if __name__ == "__main__":
    main()
