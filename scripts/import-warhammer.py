#!/usr/bin/env python3
"""Warhammer.com reference importer; default is a read-only name audit."""
import argparse
import fcntl
import importlib.util
import json
import re
import sys
import time
import urllib.parse
from pathlib import Path

spec = importlib.util.spec_from_file_location("miniset_shared", Path(__file__).with_name("import-miniset.py"))
shared = importlib.util.module_from_spec(spec)
spec.loader.exec_module(shared)

BASE = "https://www.warhammer.com"
# This public category URL initially loads the Age of Sigmar catalogue. The
# actual faction must be selected and verified, not inferred from the URL.
START = BASE + "/en-GB/shop/age-of-sigmar/destruction/gloomspite-gitz"  # live-tested catalogue entry point
PAGE = re.compile(r"/en-GB/shop/([A-Za-z0-9:-]+)")
PHOTO = re.compile(r"/app/resources/catalog/product/920x950/(\d{11})_[A-Za-z0-9_.-]+\.(?:jpg|jpeg|png|webp)", re.I)
CARD = 'main [id="base"]'
ALLIANCES = {
    "Order": ["Cities of Sigmar", "Daughters of Khaine", "Fyreslayers", "Idoneth Deepkin", "Kharadron Overlords", "Lumineth Realm-lords", "Seraphon", "Stormcast Eternals", "Sylvaneth"],
    "Chaos": ["Blades of Khorne", "Disciples of Tzeentch", "Hedonites of Slaanesh", "Maggotkin of Nurgle", "Skaven", "Slaves to Darkness"],
    "Destruction": ["Gloomspite Gitz", "Ogor Mawtribes", "Orruk Warclans", "Sons of Behemat"],
    "Death": ["Flesh-eater Courts", "Nighthaunt", "Ossiarch Bonereapers", "Soulblight Gravelords"],
}
FACTIONS = {shared.slug(name): (alliance, name) for alliance, names in ALLIANCES.items() for name in names}
EXTRACT = """els => els.map(el => {
    const a=el.querySelector('h3 a'), img=el.querySelector('img');
    return {name:a?.textContent?.trim(), link:a?.getAttribute('href'),
            image:img?.getAttribute('src'), alt:img?.getAttribute('alt')};
})"""


def checked_url(value, pattern):
    u = urllib.parse.urlsplit(urllib.parse.urljoin(BASE, value or ""))
    if (u.scheme, u.netloc) != ("https", "www.warhammer.com") or not pattern.fullmatch(u.path) or u.fragment:
        raise ValueError("Unexpected Warhammer URL: " + str(value))
    return u


def product(raw, faction):
    name = " ".join((raw.get("name") or "").split())
    alt = " ".join((raw.get("alt") or "").split())
    # Never use tags, descriptions, alt text, filename, or slug as the name.
    if not shared.complete_name(name) or not alt or shared.normalized(name) != shared.normalized(alt):
        raise ValueError("Missing or inconsistent product title: " + repr(raw))
    page = checked_url(raw.get("link"), PAGE)
    image = checked_url(raw.get("image"), PHOTO)
    if page.query:
        raise ValueError("Unexpected product page query")
    # Two distinct builds can share a kit SKU. Use the actual product-page
    # slug, not the SKU, and keep the case-sensitive URLs as published.
    pid = PAGE.fullmatch(page.path).group(1).lower().replace(":", "-")
    return dict(product_id=pid, name=name, name_complete=True, faction=faction,
                sku=PHOTO.fullmatch(image.path).group(1), page_url=page.geturl(),
                image_url=BASE + image.path)


class Source(shared.Source):
    base = BASE
    host = "www.warhammer.com"
    label = "Warhammer"


class ImageImporter(shared.ImageImporter):
    provider_slug = "warhammer-aos"
    storage_prefix = "warhammer"
    rpc = "add_warhammer_reference"

    def validate_selected(self, selected, product_id):
        page = checked_url(selected["page_url"], PAGE)
        image = checked_url(selected["image_url"], PHOTO)
        if page.query or image.query or PAGE.fullmatch(page.path).group(1).lower().replace(":", "-") != product_id:
            raise ValueError("Product ID does not match source page")
        if PHOTO.fullmatch(image.path).group(1) != selected["sku"]:
            raise ValueError("Image SKU does not match indexed SKU")
        return image.geturl(), page.geturl()


def fetch_faction(faction, source):
    from playwright.sync_api import sync_playwright
    if faction not in FACTIONS:
        raise RuntimeError("No verified store faction mapping: " + faction)
    alliance, label = FACTIONS[faction]
    if not source.robots.can_fetch(shared.UA, START):
        raise RuntimeError("robots.txt disallows catalogue")
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        try:
            page = browser.new_page(locale="en-GB")
            denied = []
            def observed(response):
                if response.status in (401, 403, 429) and urllib.parse.urlsplit(response.url).hostname == source.host:
                    denied.append((response.status, response.url, response.headers.get("retry-after")))
            page.on("response", observed)

            def pause():
                page.wait_for_timeout(source.delay * 1000)
                if denied:
                    status, url, retry = denied[0]
                    if status == 429:
                        shared.atomic(source.cooldown_path, {"until": shared.retry_after_until(retry, time.time(), source.delay), "url": url})
                    raise RuntimeError(f"Warhammer HTTP {status}: {url}; stopping")
                if page.get_by_text(re.compile("verify (that )?you are human|access denied", re.I)).count():
                    raise RuntimeError("Access challenge; stopping without attempting to bypass")
            shared.check_cooldown(source.cooldown_path)
            pause()
            print(f"Opening Warhammer catalogue: {START}", flush=True)
            response = page.goto(START, wait_until="domcontentloaded", timeout=60000)
            status = response.status if response is not None else None
            print(f"Catalogue response: HTTP {status} — {page.url}", flush=True)
            pause()
            if response is None or response.status >= 400:
                raise RuntimeError(f"Unable to load public catalogue: HTTP {status} — {page.url}")
            page.locator(CARD).first.wait_for(timeout=30000)
            reject = page.get_by_role("button", name="Reject Cookies", exact=True)
            if reject.is_visible():
                reject.click()
            def select(label):
                field = page.get_by_role("checkbox", name=label, exact=True)
                field.wait_for(timeout=20000)
                if not field.is_checked():
                    field.check()
                    pause()
                if not field.is_checked():
                    raise RuntimeError("Catalogue filter not selected: " + label)
            select("Grand Alliance " + alliance)
            select(label)
            select("Miniature Kit")
            def read():
                # Filter chip confirms the faction and product type are live.
                chip = page.get_by_role("button", name=re.compile(re.escape(label) + r"\s*Cancel filter chip", re.I))
                if not chip.is_visible() or not page.get_by_role("checkbox", name="Miniature Kit", exact=True).is_checked():
                    raise RuntimeError("Expected faction and kit filter not active")
                count = page.get_by_text(re.compile(r"^Showing \d+ of \d+$")).inner_text(timeout=20000)
                shown, total = map(int, re.findall(r"\d+", count))
                cards = page.locator(CARD).evaluate_all(EXTRACT)
                if shown != len(cards) or not cards:
                    raise RuntimeError("Inconsistent catalogue result count")
                return cards, shown, total
            printed = set()
            def show_titles(cards, shown, total):
                print(f"{label}: {shown}/{total} products visible", flush=True)
                for raw in cards:
                    p = product(raw, faction)
                    if p["product_id"] not in printed:
                        printed.add(p["product_id"])
                        print(f"  GW TITLE: {p['name']} [{p['product_id']}]", flush=True)
            cards, shown, total = read()
            show_titles(cards, shown, total)
            while shown < total:
                previous = shown
                page.locator("#show-more").click()
                pause()
                cards, shown, total = read()
                if shown <= previous:
                    raise RuntimeError("Pagination did not advance")
                show_titles(cards, shown, total)
            products = [product(raw, faction) for raw in cards]
            if len({p["product_id"] for p in products}) != len(products):
                raise RuntimeError("Duplicate product-page identifiers; investigate before import")
            return products
        finally:
            browser.close()
            shared.Source.last = time.monotonic()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--faction", action="append")
    parser.add_argument("--state-dir", type=Path, default=Path(".warhammer-import"))
    parser.add_argument("--catalog-json", type=Path, help="Local list of id/name_en/faction_name rows for offline testing")
    parser.add_argument("--products-json", type=Path, help="Offline raw card data captured for exactly one selected faction")
    parser.add_argument("--delay", type=int, default=20)
    parser.add_argument("--refresh", action="store_true")
    parser.add_argument("--report-only", action="store_true")
    parser.add_argument("--show-names", action="store_true", help="Print all Wahapedia names and actual candidate titles (default for a single faction)")
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--apply-exact", action="store_true")
    modes.add_argument("--apply-review", action="store_true")
    modes.add_argument("--apply-approved", type=Path)
    parser.add_argument("--rights-note", default="")
    args = parser.parse_args()
    applying = args.apply_exact or args.apply_review or args.apply_approved
    if args.delay < 10:
        parser.error("--delay must be >= 10")
    if applying and (args.catalog_json or args.products_json or not args.rights_note.strip()):
        parser.error("Applying requires live Supabase and documented image rights")
    if args.products_json and (not args.faction or len(args.faction) != 1):
        parser.error("--products-json requires exactly one faction")
    if args.refresh and (args.report_only or args.apply_review or args.apply_approved):
        parser.error("--refresh requires crawling")
    directory = args.state_dir
    directory.mkdir(mode=0o700, parents=True, exist_ok=True)
    with (directory / "lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        db = None if args.catalog_json else shared.Supabase()
        rows = json.loads(args.catalog_json.read_text()) if args.catalog_json else db.catalogue()
        if args.faction:
            rows = [r for r in rows if shared.slug(r["faction_name"]) in {shared.slug(f) for f in args.faction}]
        if not rows:
            raise RuntimeError("No catalogue rows selected")
        existing = shared.existing_references(db) if db else {r["id"] for r in rows if r.get("has_reference_image")}
        parents = sorted({shared.slug(r["faction_name"]) for r in rows if r["id"] not in existing})
        checkpoint = directory / "checkpoint.json"
        state = json.loads(checkpoint.read_text()) if checkpoint.exists() else {}
        source = None
        def get_source():
            nonlocal source
            if source is None:
                shared.check_cooldown(directory / "cooldown.json")
                source = Source(args.delay, directory / "cooldown.json")
            return source
        importer = ImageImporter(db, args.rights_note, directory / "image-results.json", source_factory=get_source) if applying else None
        if importer:
            existing.update(importer.existing)
        def report():
            products = {p["faction"] + ":" + p["product_id"]: p for value in state.values() for p in value["products"]}
            result = shared.candidates(rows, products, existing | (importer.existing if importer else set()))
            for row in result:
                if row["status"] == "missing" and shared.slug(row["faction"]) not in state:
                    row["status"] = "not_indexed"
            shared.atomic(directory / "report.json", result)
            return result
        def audit():
            selected = [p for f in parents for p in state.get(f, {}).get("products", [])]
            shared.atomic(directory / "products.json", selected)
            result = report()
            if args.show_names or (args.faction and len(args.faction) == 1):
                print("\nWahapedia → Games Workshop name comparison:", flush=True)
                for row in result:
                    values = " | ".join(p["name"] for p in row["candidates"]) or "—"
                    print(f"  [{row['status']}] {row['name']} → {values}", flush=True)
            print({s: sum(r["status"] == s for r in result) for s in ("exact", "review", "ambiguous", "missing", "existing", "not_indexed")}, flush=True)
            return result
        def apply_exact():
            if args.apply_exact:
                result = report()
                importer.apply(result, {r["id"]: r["candidates"][0]["product_id"] for r in result
                    if r["status"] == "exact" and state.get(shared.slug(r["faction"]), {}).get("complete")})
        try:
            if args.apply_review:
                shared.apply_review(importer, report(), directory / "review-approved.json")
            elif args.apply_approved:
                importer.apply(report(), json.loads(args.apply_approved.read_text()))
            else:
                if args.refresh:
                    for f in parents:
                        state.pop(f, None)
                    shared.atomic(checkpoint, state)
                apply_exact()
                if not args.report_only:
                    for f in parents:
                        if state.get(f, {}).get("complete"):
                            continue
                        if args.products_json:
                            products = [product(raw, f) for raw in json.loads(args.products_json.read_text())]
                        elif f not in FACTIONS:
                            print("No current store faction mapping:", f, flush=True)
                            continue
                        else:
                            products = fetch_faction(f, get_source())
                        # Offline captures may be partial; never mark complete.
                        state[f] = {"complete": not bool(args.products_json), "products": products}
                        shared.atomic(checkpoint, state)
                        if args.products_json:
                            for p in products:
                                print(f"{f}: {p['name']} [{p['product_id']}]", flush=True)
                        apply_exact()
        finally:
            audit()
            if importer:
                importer.summary()
        if importer and any(r["status"] in ("missing", "error") for r in importer.results.values()):
            sys.exit(1)


if __name__ == "__main__":
    try:
        main()
    except Exception as error:
        print("Stopped safely:", error, file=sys.stderr)
        sys.exit(1)

