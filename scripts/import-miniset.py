#!/usr/bin/env python3
"""Private AoS catalogue enrichment. Default: metadata-only, resumable dry run."""
import argparse
import io
import json
import os
import re
import ssl
import http.client
from datetime import datetime, timezone
from email.utils import parsedate_to_datetime
import sys
import time
import unicodedata
import urllib.error
import urllib.parse
import urllib.request
import urllib.robotparser
from difflib import SequenceMatcher
from html.parser import HTMLParser
from pathlib import Path
import fcntl

BASE = "https://miniset.net"
ROOT = "/sets/games-workshop/warhammer-age-of-sigmar"
UA = "MiniatureLab/1.0 (private catalogue import)"
BUCKET = "catalog-reference"
# Legacy categories are explicitly associated with their parent faction.
CATEGORY_PARENT = {
    "gitmob-grots": "gloomspite-gitz", "moonclan-grots": "gloomspite-gitz",
    "spiderfang-grots": "gloomspite-gitz", "troggoths": "gloomspite-gitz",
    "clan-eshin": "skaven", "clan-pestilens": "skaven", "clan-verminus": "skaven",
    "extremis-chamber": "stormcast-eternals", "lizardmen": "seraphon",
}
LIMIT = 8 * 1024 * 1024
PRODUCT = re.compile(r"^/sets/(gw-[a-zA-Z0-9-]+)$")
IMAGE = re.compile(r"^/files/set/(gw-[a-zA-Z0-9-]+)-\d+\.(jpg|jpeg|png|webp)$", re.I)


def normalized(value):
    s = unicodedata.normalize("NFKD", value.casefold())
    s = "".join(c for c in s if not unicodedata.combining(c))
    return " ".join(re.sub(r"[^a-z0-9]+", " ", s.replace("’", "").replace("'", "")).split())


def slug(value):
    return normalized(value).replace(" ", "-")


def unit_name(value):
    return normalized(re.sub(r"\s*\(\d+ models?\)\s*$", "", value, flags=re.I))


def source_url(value, pattern):
    u = urllib.parse.urlsplit(urllib.parse.urljoin(BASE, value))
    if (u.scheme, u.netloc) != ("https", "miniset.net") or u.query or u.fragment or not pattern.fullmatch(u.path):
        raise ValueError("Unexpected Miniset URL")
    return BASE + u.path


def usable_name(value):
    return bool(normalized(value)) and not re.fullmatch(r"\s*\[type=[^\]]+\]\s*", value, re.I)


def complete_name(value):
    return usable_name(value) and not value.rstrip().endswith(("...", "…"))


class Listing(HTMLParser):
    def __init__(self, faction):
        super().__init__(convert_charrefs=True)
        self.faction = faction
        self.pending = None
        self.anchor = None
        self.canonical = None
        self.products = {}
        self.pages = set()
        self.page_pattern = re.compile(re.escape(ROOT + "/" + faction) + r"(?:/page-[1-9]\d*)?")
        self.gallery_count = 0

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "link" and "canonical" in a.get("rel", "").split():
            self.canonical = a.get("href")
        if tag != "a":
            return
        href = a.get("href", "")
        path = urllib.parse.urlsplit(href).path
        classes = a.get("class", "").split()
        if "colorbox" in classes:
            self.pending = None
            self.gallery_count += 1
            if IMAGE.fullmatch(path):
                try:
                    self.pending = (a.get("title", ""), source_url(href, IMAGE))
                except ValueError:
                    pass
        elif PRODUCT.fullmatch(path) and "black_link" in classes and self.pending:
            caption, image = self.pending
            self.pending = None
            product_id = PRODUCT.fullmatch(path).group(1)
            if IMAGE.fullmatch(urllib.parse.urlsplit(image).path).group(1) != product_id:
                return
            try:
                self.anchor = (product_id, caption, image, source_url(href, PRODUCT), [])
            except ValueError:
                pass
        elif self.page_pattern.fullmatch(path):
            try:
                self.pages.add(source_url(href, self.page_pattern).removesuffix("/page-1"))
            except ValueError:
                pass

    def handle_data(self, data):
        if self.anchor is not None:
            self.anchor[-1].append(data)

    def handle_endtag(self, tag):
        if tag != "a" or self.anchor is None:
            return
        product_id, caption, image, page, parts = self.anchor
        self.anchor = None
        title = " ".join("".join(parts).split())
        if not complete_name(title) and complete_name(caption):
            prefix = normalized(title.rstrip(".… "))
            if usable_name(title) and prefix and normalized(caption).startswith(prefix):
                title = caption
        self.products[product_id] = dict(product_id=product_id, name=title,
            name_complete=complete_name(title), image_url=image, page_url=page, faction=self.faction)


def repair_html(state, path, factions, files):
    """Repair indexed titles from saved listings, without fetching or marking pages visited."""
    updated = 0
    pattern = re.compile(re.escape(ROOT) + r"/([a-z0-9-]+)(?:/page-[1-9]\d*)?")
    for file in files:
        listing = Listing("")
        listing.feed(file.read_text(encoding="utf-8"))
        url = source_url(listing.canonical or "", pattern)
        category = pattern.fullmatch(urllib.parse.urlsplit(url).path).group(1)
        if category not in factions:
            raise RuntimeError("Saved page is outside selected factions: " + url)
        faction = CATEGORY_PARENT.get(category, category)
        count = 0
        for pid, product in listing.products.items():
            key = faction + ":" + pid
            old = state["products"].get(key)
            if old is not None and product["name_complete"] and (
                    old["name"] != product["name"] or not old.get("name_complete", True)):
                state["products"][key] = {**old, "name": product["name"], "name_complete": True}
                count += 1
        updated += count
        print(f"Offline repair: {file.name} — {len(listing.products)} products, {count} titles repaired", flush=True)
    atomic(path, state)
    return updated


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


def temporary_connection_error(error):
    reason = error.reason if isinstance(error, urllib.error.URLError) else error
    # Certificate verification, protocol negotiation failures and HTTP errors are not retried.
    return isinstance(reason, (ssl.SSLEOFError, TimeoutError, ConnectionResetError,
                               http.client.RemoteDisconnected, http.client.IncompleteRead))


def retry_after_until(value, now, minimum=10):
    if value:
        try:
            if value.strip().isascii() and value.strip().isdigit():
                return max(now + minimum, now + int(value.strip()))
            date = parsedate_to_datetime(value)
            if date.tzinfo is None:
                date = date.replace(tzinfo=timezone.utc)
            return max(now + minimum, date.timestamp())
        except (ValueError, TypeError, OverflowError):
            pass
    return now + 12 * 60 * 60


def check_cooldown(path):
    if path is not None and path.exists():
        saved = json.loads(path.read_text())
        if saved["until"] > time.time():
            until = datetime.fromtimestamp(saved["until"], timezone.utc).astimezone().isoformat()
            raise RuntimeError(f"Miniset rate limit: do not contact before {until}; "
                               "retry only if automated access is permitted")


class Source:
    last = None  # monotonic timestamp when the preceding request finished
    base = BASE
    host = "miniset.net"
    label = "Miniset"

    def __init__(self, min_delay=10, cooldown_path=None):
        self.opener = urllib.request.build_opener(NoRedirect())
        self.min_delay = max(10, min_delay)
        self.delay = self.min_delay
        self.cooldown_path = cooldown_path
        raw, kind = self.get(self.base + "/robots.txt", check_robots=False)
        if kind != "text/plain":
            raise RuntimeError(f"Unexpected robots.txt response: {kind}")
        self.robots = urllib.robotparser.RobotFileParser()
        self.robots.parse(raw.decode("utf-8").splitlines())
        rates = [self.robots.request_rate(agent) for agent in (UA, "*")]
        self.delay = max(self.min_delay, self.robots.crawl_delay(UA) or 0,
                         self.robots.crawl_delay("*") or 0,
                         *(rate.seconds / rate.requests for rate in rates if rate and rate.requests > 0))

    def get(self, url, check_robots=True):
        if urllib.parse.urlsplit(url).netloc != self.host:
            raise ValueError("Unexpected source host")
        if check_robots and not self.robots.can_fetch(UA, url):
            raise RuntimeError("robots.txt disallows requested URL: " + url)
        for attempt in range(3):
            check_cooldown(self.cooldown_path)
            if Source.last is not None:
                time.sleep(max(0, Source.last + self.delay - time.monotonic()))
            print(f"{datetime.now().astimezone().isoformat(timespec='seconds')} {self.label} GET {url}", flush=True)
            request = urllib.request.Request(url, headers={"User-Agent": UA})
            try:
                with self.opener.open(request, timeout=30) as response:
                    data = response.read(LIMIT + 1)
                    if len(data) > LIMIT:
                        raise RuntimeError("Source response exceeds size limit")
                    return data, response.headers.get_content_type()
            except urllib.error.HTTPError as error:
                if error.code == 429:
                    header = error.headers.get("Retry-After") if error.headers else None
                    until = retry_after_until(header, time.time(), self.min_delay)
                    if self.cooldown_path is not None:
                        atomic(self.cooldown_path, {"until": until, "url": url, "retry_after": header})
                    deadline = datetime.fromtimestamp(until, timezone.utc).astimezone().isoformat()
                    raise RuntimeError(f"{self.label} HTTP 429 at {url}; Retry-After: {header or 'not supplied'}; "
                                       f"stopping until at least {deadline}") from error
                print(f"{self.label} HTTP {error.code}: {url}", file=sys.stderr, flush=True)
                raise
            except (OSError, http.client.HTTPException) as error:
                if attempt == 2 or not temporary_connection_error(error):
                    raise RuntimeError(f"{self.label} request failed at {url}: {error}") from error
                print(f"Temporary connection error at {url}: {error}; "
                      f"retry {attempt + 1}/2 in {30 * (2 ** attempt)}s", file=sys.stderr, flush=True)
            finally:
                Source.last = time.monotonic()
            time.sleep(30 * (2 ** attempt))


def atomic(path, value):
    temp = path.with_suffix(".tmp")
    temp.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")
    temp.replace(path)


class Supabase:
    def __init__(self):
        self.url = os.environ.get("SUPABASE_URL", "").rstrip("/")
        self.key = os.environ.get("SUPABASE_SERVICE_ROLE_KEY", "")
        parsed = urllib.parse.urlsplit(self.url)
        if parsed.scheme != "https" or not parsed.hostname or not parsed.hostname.endswith(".supabase.co") or parsed.netloc != parsed.hostname or parsed.path or parsed.query or parsed.fragment or not self.key:
            raise RuntimeError("Set SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY locally")
        self.opener = urllib.request.build_opener(NoRedirect())

    def request(self, path, method="GET", body=None, content_type="application/json", headers=None):
        h = {"apikey": self.key, "Authorization": "Bearer " + self.key, "Content-Type": content_type}
        h.update(headers or {})
        if body is not None and not isinstance(body, bytes):
            body = json.dumps(body).encode()
        for attempt in range(3):
            try:
                with self.opener.open(urllib.request.Request(self.url + path, data=body, method=method, headers=h), timeout=30) as r:
                    data = r.read()
                    return json.loads(data) if data else None
            except urllib.error.HTTPError:
                raise
            except (OSError, http.client.HTTPException) as error:
                if method != "GET" or attempt == 2 or not temporary_connection_error(error):
                    raise RuntimeError(f"Supabase {method} {path.split('?')[0]} failed: {error}") from error
                print(f"Temporary Supabase GET error at {path.split('?')[0]}; retry {attempt + 1}/2", file=sys.stderr, flush=True)
                time.sleep(30 * (2 ** attempt))

    def table(self, name, params):
        return self.request("/rest/v1/" + name + "?" + urllib.parse.urlencode(params))

    def pages(self, name, params):
        offset = 0
        while True:
            batch = self.table(name, {**params, "limit": 500, "offset": offset})
            yield from batch
            if len(batch) < 500:
                break
            offset += len(batch)

    def catalogue(self):
        sources = self.table("catalog_sources", {"select": "id", "slug": "eq.wahapedia-aos4"})
        if len(sources) != 1:
            raise RuntimeError("Apply Wahapedia migration and import first")
        return [dict(id=r["id"], name_en=r["name_en"], faction_name=r["factions"]["name_en"])
                for r in self.pages("catalog_miniatures", {"select": "id,name_en,factions!inner(name_en)", "source_id": "eq."+sources[0]["id"], "status": "eq.active", "kind": "in.(unit,model)", "order": "id.asc"})]


# Broader name matching only suggests candidates; it never grants auto-approval.
PACKAGE_SUFFIX = re.compile(
    r"\s*[\[(](?:\d+\s*(?:models?|miniatures?|figures?|pcs|pieces)|"
    r"(?:19|20)\d{2}|(?:old|new|previous|original) (?:version|edition|sculpt))[\])]\s*$",
    re.I,
)
IRREGULAR_PLURALS = {
    "men": "man", "women": "woman", "wolves": "wolf", "elves": "elf",
    "dwarves": "dwarf", "knives": "knife", "heroes": "hero",
    "zombies": "zombie", "skies": "sky",
}


def singular(word):
    if word in IRREGULAR_PLURALS:
        return IRREGULAR_PLURALS[word]
    if len(word) > 4 and word.endswith("ies"):
        return word[:-3] + "y"
    if len(word) > 4 and word.endswith(("ches", "shes", "sses", "xes", "zzes")):
        return word[:-2]
    if len(word) > 3 and word.endswith("s") and not word.endswith(("ss", "us", "is", "os")):
        return word[:-1]
    return word


def review_tokens(value, faction):
    # Only remove narrowly defined packaging/edition metadata and faction prefixes.
    previous = None
    while previous != value:
        previous = value
        value = PACKAGE_SUFFIX.sub("", value)
    words = normalized(value.replace("&", " and ")).split()
    prefixes = [("warhammer", "age", "of", "sigmar"), tuple(faction.split("-"))]
    previous = None
    while words != previous:
        previous = words[:]
        for prefix in prefixes:
            if prefix and len(words) > len(prefix) and tuple(words[:len(prefix)]) == prefix:
                words = words[len(prefix):]
        if len(words) > 1 and words[0] == "the":
            words = words[1:]
    return tuple(singular(word) for word in words)


def review_match(a, b):
    if not a or not b:
        return None
    if a == b:
        return (0.98, "normalized_variant")
    if "".join(a) == "".join(b):
        return (0.96, "compound_or_spacing")
    if sorted(a) == sorted(b):
        return (0.94, "word_order")
    left, right = set(a), set(b)
    shared = left & right
    # Retain short connective words in the identity but do not match on them alone.
    meaningful = shared - {"a", "an", "the", "of", "and", "with", "on", "in", "for", "to"}
    overlap = len(shared) / max(len(left), len(right))
    if meaningful and (overlap >= 0.60 or (
        (left <= right or right <= left)
        and (len(meaningful) >= 2 or (len(meaningful) == 1
             and len(next(iter(meaningful))) >= 7 and min(len(left), len(right)) == 1))
    )):
        return (min(0.92, 0.65 + overlap * 0.27), "shared_name")
    # Short character/unit names can be embedded in a longer product title
    # (e.g. Mollog -> Mollog's Mob). Do not require 60% overlap for these.
    # Whole tokens only, never raw substrings or a generic role in isolation.
    short, long = sorted((a, b), key=len)
    generic = {"boss", "hero", "lord", "king", "queen", "mage", "guard", "knight",
               "warrior", "champion", "captain", "model", "miniature", "unit",
               "mob", "band", "warband", "army", "set", "pack", "goblin", "troop"}
    if (len(short) == 1 and len(long) > 1 and len(short[0]) >= 4
            and short[0] in meaningful and short[0] not in generic):
        return (0.80, "contained_name")
    a_text, b_text = " ".join(a), " ".join(b)
    if min(len(a_text), len(b_text)) >= 8:
        similarity = SequenceMatcher(None, a_text, b_text, autojunk=False).ratio()
        if similarity >= 0.90 and (meaningful or len(a) == len(b) == 1):
            return (min(0.89, similarity * 0.92), "similar_spelling")
    return None


def candidates(rows, products, existing=()):
    existing = set(existing)
    by_name = {}
    by_faction = {}
    for p in products.values():
        if not p.get("name_complete", True) or not complete_name(p["name"]):
            continue
        faction = p["faction"]
        by_name.setdefault((faction, normalized(p["name"])), []).append(p)
        by_faction.setdefault(faction, []).append((p, review_tokens(p["name"], faction)))
    report = []
    for row in rows:
        faction = slug(row["faction_name"])
        id_ = row.get("id", row.get("external_id"))
        if id_ in existing:
            report.append({"id": id_, "name": row["name_en"], "faction": row["faction_name"],
                           "status": "existing", "candidates": []})
            continue
        found = by_name.get((faction, unit_name(row["name_en"])), [])
        # Deduplicate by actual product; distinct editions stay ambiguous.
        found = sorted({p["product_id"]: p for p in found}.values(), key=lambda p: p["product_id"])
        status = "exact" if len(found)==1 else "ambiguous" if found else "missing"
        if not found:
            a = review_tokens(row["name_en"], faction)
            scored = {}
            for p, b in by_faction.get(faction, []):
                match = review_match(a, b)
                if match is None:
                    continue
                score, reason = match
                old = scored.get(p["product_id"])
                if old is None or score > old[0]:
                    scored[p["product_id"]] = (score, {**p, "match_score": round(score, 3), "match_reason": reason})
            found = [p for _, p in sorted(scored.values(), key=lambda x: (-x[0], x[1]["product_id"]))[:5]]
            if found:
                status = "review"
        report.append({"id": row.get("id", row.get("external_id")), "name": row["name_en"],
            "faction": row["faction_name"], "status": status, "candidates": found})
    return report


def crawl(state, path, factions, max_pages, on_progress=None, source_factory=None):
    source = None
    for f in factions:
        state["pending"].setdefault(f, [BASE + ROOT + "/" + f])
    count = 0
    visited = set(state["visited"])
    while any(state["pending"][f] for f in factions):
        if max_pages and count >= max_pages:
            break
        faction = next(f for f in factions if state["pending"][f])
        queue = state["pending"][faction]
        url = queue[0]
        if url in visited:
            queue.pop(0)
            atomic(path, state)
            if on_progress:
                on_progress()
            continue
        if source is None:
            source = (source_factory or Source)()
        page, content_type = source.get(url)
        if content_type != "text/html":
            raise RuntimeError("Unexpected listing type; checkpoint preserved")
        parser = Listing(faction)
        parser.feed(page.decode("utf-8"))
        if not parser.products:
            raise RuntimeError("No recognisable products; checkpoint preserved: " + url)
        for pid, product in parser.products.items():
            canonical = CATEGORY_PARENT.get(faction, faction)
            key = canonical + ":" + pid
            old = state["products"].get(key)
            if old and complete_name(old["name"]) and old.get("name_complete", True) and not product["name_complete"]:
                continue
            state["products"][key] = {**product, "faction": canonical}
        queue.pop(0)
        visited.add(url)
        state["visited"].append(url)
        queue.extend(sorted(parser.pages - visited - set(queue)))
        atomic(path, state)
        count += 1
        print(f"{count}: {faction} — {len(parser.products)} products, {len(state['products'])} indexed", flush=True)
        if on_progress:
            on_progress()


def image_to_webp(data, kind, url):
    from PIL import Image, UnidentifiedImageError
    # Some image servers use a generic binary MIME or non-standard JPEG alias.
    # Never accept HTML, an access-denied page, or unrecognised image data.
    accepted = {"image/jpeg", "image/jpg", "image/pjpeg", "image/png", "image/webp",
                "application/octet-stream", "binary/octet-stream"}
    if kind not in accepted:
        raise RuntimeError(f"Unexpected image type: {kind}; URL: {url}")
    try:
        with Image.open(io.BytesIO(data), formats=["JPEG", "PNG", "WEBP"]) as im:
            if im.width * im.height > 30_000_000:
                raise RuntimeError(f"Image exceeds pixel limit; URL: {url}")
            im.thumbnail((768, 768))
            buf = io.BytesIO()
            im.convert("RGB").save(buf, "WEBP", quality=83)
            return buf.getvalue()
    except (UnidentifiedImageError, OSError, Image.DecompressionBombError) as e:
        raise RuntimeError(f"Invalid or unsupported image data ({kind}); URL: {url}") from e


def completed_parents(state, parents):
    return {parent for parent in parents if all(
        category in state["pending"] and not state["pending"][category]
        for category in {parent} | {k for k, v in CATEGORY_PARENT.items() if v == parent}
    )}


def existing_references(db):
    return {r["catalog_miniature_id"] for r in db.pages("catalog_assets", {
        "select": "catalog_miniature_id", "kind": "eq.reference_image",
        "is_available": "eq.true", "order": "id.asc"})}


class ImageImporter:
    provider_slug = "miniset-aos"
    storage_prefix = "miniset"
    rpc = "add_miniset_reference"

    def validate_selected(self, selected, product_id):
        image_url = source_url(selected["image_url"], IMAGE)
        page_url = source_url(selected["page_url"], PRODUCT)
        if PRODUCT.fullmatch(urllib.parse.urlsplit(page_url).path).group(1) != product_id or IMAGE.fullmatch(urllib.parse.urlsplit(image_url).path).group(1) != product_id:
            raise RuntimeError("Product ID does not match source URL")
        return image_url, page_url

    def __init__(self, db, rights_note, results_path, image_dir=None, source_factory=None):
        if not rights_note.strip():
            raise RuntimeError("Supply documented image rights / permission with --rights-note")
        from PIL import Image
        Image.MAX_IMAGE_PIXELS = 30_000_000
        if len(db.table("catalog_sources", {"slug": "eq." + self.provider_slug, "select": "id"})) != 1:
            raise RuntimeError("Apply provider migration first: " + self.provider_slug)
        self.db = db
        self.rights_note = rights_note
        self.results_path = results_path
        self.image_dir = image_dir
        self.existing = existing_references(db)
        self.results = {}
        self.source = None
        self.source_factory = source_factory
        self.uploaded = set()

    def record(self, row, product, status, detail=None):
        result = {"name": row["name"], "product_id": product, "status": status}
        if detail:
            result["detail"] = detail
        self.results[row["id"]] = result
        atomic(self.results_path, self.results)
        print(f"Image {status}: {row['name']}" + (f" — {detail}" if detail else ""), flush=True)

    def summary(self):
        counts = {status: sum(r["status"] == status for r in self.results.values())
                  for status in ("saved", "existing", "missing", "error")}
        print("Images:", counts, flush=True)

    def read_image(self, product_id, image_url):
        if self.image_dir is not None:
            files = [self.image_dir / (product_id + ext)
                     for ext in (".jpg", ".jpeg", ".png", ".webp")]
            files = [p for p in files if p.is_file()]
            if len(files) != 1:
                return None
            with files[0].open("rb") as f:
                data = f.read(LIMIT + 1)
            if len(data) > LIMIT:
                raise RuntimeError("Local image exceeds size limit: " + str(files[0]))
            return image_to_webp(data, "application/octet-stream", str(files[0]))
        if self.source is None:
            self.source = (self.source_factory or Source)()
        try:
            data, kind = self.source.get(image_url)
        except urllib.error.HTTPError as e:
            if e.code in (404, 410):
                return None
            raise
        return image_to_webp(data, kind, image_url)

    def apply(self, report, approvals):
        known = {row["id"]: row for row in report}
        for id_, product_id in approvals.items():
            if id_ in known and id_ in self.existing:
                continue
            if id_ not in known or not any(p["product_id"] == product_id for p in known[id_]["candidates"]):
                raise RuntimeError("Approval does not match candidate: " + id_)
        for row in report:
            id_ = row["id"]
            if id_ not in approvals or id_ in self.results:
                continue
            product_id = approvals[id_]
            if id_ in self.existing:
                self.record(row, product_id, "existing")
                continue
            try:
                selected = next(p for p in row["candidates"] if p["product_id"] == product_id)
                image_url, page_url = self.validate_selected(selected, product_id)
                path = self.storage_prefix + "/" + product_id + ".webp"
                if path not in self.uploaded:
                    try:
                        self.db.request("/storage/v1/object/info/" + BUCKET + "/" + path)
                    except urllib.error.HTTPError as e:
                        if e.code not in (400, 404):
                            raise
                        print(f"Reading approved reference: {row['name']} — {image_url}", flush=True)
                        image = self.read_image(product_id, image_url)
                        if image is None:
                            self.record(row, product_id, "missing", "Image unavailable or local file missing/ambiguous")
                            continue
                        self.db.request("/storage/v1/object/" + BUCKET + "/" + path, "POST", image, "image/webp", {"x-upsert": "false"})
                    self.uploaded.add(path)
                saved = self.db.request("/rest/v1/rpc/" + self.rpc, "POST", {
                    "p_miniature": id_, "p_storage_path": path, "p_page_url": page_url,
                    "p_image_url": image_url, "p_rights_note": self.rights_note})
                if saved is not True and saved is not False:
                    raise RuntimeError("Unexpected response from provider RPC")
                self.existing.add(id_)
                self.record(row, product_id, "saved" if saved else "existing")
            except (RuntimeError, ValueError, OSError) as e:
                self.record(row, product_id, "error", str(e))
                raise



def apply_review(importer, report, approvals_path):
    """Review candidates interactively; never auto-select a suggested image."""
    approvals = json.loads(approvals_path.read_text()) if approvals_path.exists() else {}
    if not isinstance(approvals, dict):
        raise RuntimeError("Review approvals must be a UUID -> product ID mapping")
    pending = [row for row in report if row["status"] == "review"
               and row["id"] not in importer.existing]
    print(f"Review: {len(pending)} miniatures without an existing reference", flush=True)
    for position, row in enumerate(pending, 1):
        print(f"\n[{position}/{len(pending)}] {row['name']} — {row['faction']}", flush=True)
        choices = row["candidates"]
        old = approvals.get(row["id"])
        if old is not None and any(p["product_id"] == old for p in choices):
            print(f"Resuming previous explicitly approved product: {old}", flush=True)
            importer.apply([row], {row["id"]: old})
            continue
        if old is not None:
            print("Previous approval no longer matches an available candidate; review again.", flush=True)
        for number, candidate in enumerate(choices, 1):
            evidence = candidate.get("match_reason", "")
            score = candidate.get("match_score")
            label = f"{evidence}, score {score:.2f}" if isinstance(score, (int, float)) else evidence
            print(f"  {number}. {candidate['name']} ({candidate['product_id']}) [{label}]")
            print(f"     {candidate['page_url']}")
            print(f"     {candidate['image_url']}", flush=True)
        while True:
            try:
                answer = input("Approve one candidate [1-5], Enter/s = skip, q = quit: ").strip().lower()
            except (EOFError, KeyboardInterrupt):
                print("\nReview stopped; confirmed choices preserved.", flush=True)
                return
            if answer == "q":
                return
            if answer in ("", "s"):
                break
            if answer.isascii() and answer.isdigit() and len(answer) <= 2 and 1 <= int(answer) <= len(choices):
                selected = choices[int(answer) - 1]["product_id"]
                # Persist the operator's choice before any image/network operation.
                approvals[row["id"]] = selected
                atomic(approvals_path, approvals)
                importer.apply([row], {row["id"]: selected})
                break
            print("Invalid selection; no image approved.", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--state-dir", default=".miniset-import")
    parser.add_argument("--catalog-json", help="Local dry-run source (no Supabase)")
    parser.add_argument("--faction", action="append", help="Limit to named faction(s)")
    parser.add_argument("--delay", type=int, default=10, help="Minimum seconds after each Miniset response (at least 10; robots.txt may require more)")
    parser.add_argument("--max-pages", type=int, default=0, help="Stop after N listing pages (0 = all)")
    parser.add_argument("--refresh", action="store_true", help="Start a fresh index for selected factions")
    parser.add_argument("--repair-html", type=Path, action="append", help="Repair existing indexed names from saved Miniset listing HTML; no crawl or image imports")
    parser.add_argument("--report-only", action="store_true", help="Match existing checkpoint without contacting Miniset")
    parser.add_argument("--apply-approved", help="JSON object of catalogue UUID to approved Miniset product ID; skip crawl")
    parser.add_argument("--apply-review", action="store_true", help="Interactively approve review candidates and import selected images; skip crawl")
    parser.add_argument("--apply-exact", action="store_true", help="Apply unambiguous exact matches after explicit rights verification for all selected images")
    parser.add_argument("--image-dir", type=Path, help="Use authorized local image files named by Miniset product ID; requires --apply-approved or --apply-review")
    parser.add_argument("--rights-note", default="", help="Document permitted usage for approved images")
    args = parser.parse_args()
    if args.delay < 10:
        parser.error("--delay must be >= 10")
    if args.max_pages < 0:
        parser.error("--max-pages must be >= 0")
    applying = bool(args.apply_approved or args.apply_exact or args.apply_review)
    if sum(map(bool, (args.apply_approved, args.apply_exact, args.apply_review))) > 1:
        parser.error("Choose one approval mode")
    if args.image_dir is not None and (not (args.apply_approved or args.apply_review) or not args.image_dir.is_dir()):
        parser.error("--image-dir requires --apply-approved or --apply-review and an existing directory")
    if args.repair_html and (applying or args.refresh):
        parser.error("--repair-html cannot be combined with apply modes or --refresh")
    if args.catalog_json and applying:
        parser.error("Cannot apply a local dry run")
    if applying and not args.rights_note.strip():
        parser.error("You must verify reuse rights before applying and document them in --rights-note")
    directory = Path(args.state_dir)
    directory.mkdir(mode=0o700, parents=True, exist_ok=True)
    with (directory / "lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        db = None if args.catalog_json else Supabase()
        rows = json.loads(Path(args.catalog_json).read_text()) if args.catalog_json else db.catalogue()
        if args.faction:
            rows = [r for r in rows if slug(r["faction_name"]) in {slug(f) for f in args.faction}]
        if not rows:
            raise RuntimeError("No catalogue rows selected")
        path = directory / "checkpoint.json"
        state = json.loads(path.read_text()) if path.exists() else {"pending": {}, "visited": [], "products": {}}
        parents = {slug(r["faction_name"]) for r in rows}
        factions = sorted(parents | {k for k,v in CATEGORY_PARENT.items() if v in parents})
        if args.repair_html:
            repair_html(state, path, factions, args.repair_html)
        if args.refresh:
            if args.report_only or args.apply_approved or args.apply_review:
                parser.error("--refresh requires crawling")
            for f in factions:
                state["pending"].pop(f, None)
            state["visited"] = [url for url in state["visited"] if not any(url == BASE+ROOT+"/"+f or url.startswith(BASE+ROOT+"/"+f+"/") for f in factions)]
            state["products"] = {k:v for k,v in state["products"].items() if v["faction"] not in parents}
            atomic(path, state)
        source = None
        def get_source():
            nonlocal source
            if source is None:
                source = Source(args.delay, directory / "miniset-cooldown.json")
            return source

        importer = None
        if applying:
            importer = ImageImporter(db, args.rights_note, directory / "image-results.json", args.image_dir, get_source)

        existing = importer.existing if importer else existing_references(db) if db else {
            r.get("id", r.get("external_id")) for r in rows if r.get("has_reference_image")}
        def write_report():
            report = candidates(rows, state["products"], existing)
            atomic(directory / "report.json", report)
            return report

        def apply_completed():
            report = write_report()
            if args.apply_exact:
                completed = completed_parents(state, parents)
                approvals = {r["id"]: r["candidates"][0]["product_id"] for r in report
                             if r["status"] == "exact" and slug(r["faction"]) in completed}
                importer.apply(report, approvals)

        try:
            if args.apply_review:
                apply_review(importer, write_report(), directory / "review-approved.json")
            elif args.apply_approved:
                report = write_report()
                approvals = json.loads(Path(args.apply_approved).read_text())
                if not isinstance(approvals, dict):
                    raise RuntimeError("Approval file must be a UUID -> product ID mapping")
                importer.apply(report, approvals)
            else:
                # Recover completed factions from old checkpoints before any further listing requests.
                apply_completed()
                if not args.report_only and not args.repair_html:
                    crawl(state, path, factions, args.max_pages, on_progress=apply_completed, source_factory=get_source)
        finally:
            report = write_report()
            print({s: sum(r["status"] == s for r in report)
                   for s in ("exact", "ambiguous", "review", "missing", "existing")}, flush=True)
            if importer:
                importer.summary()
        if importer and any(r["status"] in ("missing", "error") for r in importer.results.values()):
            sys.exit(1)

if __name__ == "__main__":
    try:
        main()
    except (RuntimeError, ValueError, OSError, urllib.error.HTTPError) as e:
        print("Stopped safely:", e, file=sys.stderr)
        sys.exit(1)
