import importlib.util
import io
import pathlib
import tempfile
import unittest
from unittest.mock import patch
spec=importlib.util.spec_from_file_location('miniset',pathlib.Path(__file__).parents[1]/'import-miniset.py')
m=importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

FACTION='gloomspite-gitz'
URL=m.BASE+m.ROOT+'/'+FACTION
PAGE=f'''
<a class="colorbox" href="https://miniset.net/files/set/gw-123-0.jpg" title="Dankhold Troggoth">img</a>
<a class="black_link" href="/sets/gw-123">Dankhold Tro...</a>
<a class="colorbox" href="https://evil.test/files/set/gw-234-0.jpg" title="Bad">img</a>
<a class="black_link" href="/sets/gw-234">Bad</a>
<a href="{m.ROOT}/{FACTION}/page-2">next</a>
<a href="/search/foo">search</a>
'''
class ImportTests(unittest.TestCase):
    def test_listing(self):
        p=m.Listing(FACTION);p.feed(PAGE)
        self.assertEqual(list(p.products),['gw-123'])
        self.assertEqual(p.products['gw-123']['name'],'Dankhold Troggoth')
        self.assertEqual(p.pages,{URL+'/page-2'})
    def test_listing_uses_visible_name_not_photo_type(self):
        p = m.Listing(FACTION)
        p.feed(PAGE.replace('title="Dankhold Troggoth"', 'title="[type=mini_finished]"')
                   .replace('Dankhold Tro...</a>', '<span>Dankhold</span> Troggoth</a>'))
        self.assertEqual(p.products["gw-123"]["name"], "Dankhold Troggoth")
        self.assertTrue(p.products["gw-123"]["name_complete"])

    def test_listing_without_photo_caption_and_truncated_title(self):
        p = m.Listing(FACTION)
        p.feed(PAGE.replace(' title="Dankhold Troggoth"', '')
                   .replace('Dankhold Tro...</a>', 'Dankhold Troggoth</a>'))
        self.assertEqual(p.products["gw-123"]["name"], "Dankhold Troggoth")
        p = m.Listing(FACTION)
        p.feed(PAGE.replace('title="Dankhold Troggoth"', 'title="[type=mini_finished]"'))
        self.assertFalse(p.products["gw-123"]["name_complete"])
        rows = [{"id": "one", "name_en": "Dankhold Tro", "faction_name": "Gloomspite Gitz"}]
        self.assertEqual(m.candidates(rows, p.products)[0]["status"], "missing")

    def test_repair_saved_html_preserves_checkpoint_progress(self):
        p = m.Listing(FACTION)
        p.feed(PAGE)
        product = {**p.products["gw-123"], "name": "[type=mini_finished]"}
        state = {"products": {FACTION + ":gw-123": product},
                 "visited": [URL], "pending": {FACTION: [URL + "/page-2"]}}
        with tempfile.TemporaryDirectory() as d:
            html = pathlib.Path(d) / "saved.html"
            html.write_text(f'<link rel="canonical" href="{URL}">' + PAGE)
            target = pathlib.Path(d) / "checkpoint.json"
            with patch.object(m, "Source", side_effect=AssertionError("network")):
                self.assertEqual(m.repair_html(state, target, [FACTION], [html]), 1)
                self.assertEqual(m.repair_html(state, target, [FACTION], [html]), 0)
            self.assertEqual(state["products"][FACTION + ":gw-123"]["name"], "Dankhold Troggoth")
            self.assertEqual(state["products"][FACTION + ":gw-123"]["image_url"], product["image_url"])
            self.assertEqual(state["visited"], [URL])
            self.assertEqual(state["pending"], {FACTION: [URL + "/page-2"]})

    def test_existing_references_are_not_candidates(self):
        rows = [{"id": id_, "name_en": "Mollog", "faction_name": "Gloomspite Gitz"}
                for id_ in ("saved", "missing")]
        products = {"mob": {"product_id": "gw-123", "name": "Mollog's Mob", "faction": FACTION}}
        report = m.candidates(rows, products, {"saved"})
        self.assertEqual([r["status"] for r in report], ["existing", "review"])
        self.assertEqual(report[0]["candidates"], [])
        self.assertEqual(report[1]["candidates"][0]["product_id"], "gw-123")
        # Previous approvals for a saved reference should be harmless.
        importer = object.__new__(m.ImageImporter)
        importer.existing = {"saved"}
        importer.results = {}
        with patch.object(importer, "record") as record:
            importer.apply(report, {"saved": "gw-123"})
        self.assertEqual(record.call_args.args[2], "existing")

    def test_wrong_product(self):
        p=m.Listing(FACTION);p.feed(PAGE.replace('href="/sets/gw-123"','href="/sets/gw-456"'))
        self.assertFalse(p.products)
    def test_match(self):
        p=m.Listing(FACTION);p.feed(PAGE)
        rows=[{'id':'one','name_en':'Dankhold Troggoth','faction_name':'Gloomspite Gitz'},
              {'id':'two','name_en':'Dankhold Troggoth','faction_name':'Skaven'}]
        self.assertEqual([x['status'] for x in m.candidates(rows,p.products)],['exact','missing'])
        duplicate={**p.products,'duplicate':{**p.products['gw-123'],'product_id':'gw-456'}}
        self.assertEqual(m.candidates(rows,duplicate)[0]['status'],'ambiguous')
    def test_ranked_name_variants_are_review_only(self):
        names = [
            ("gw-001", "Gloomspite Gitz - Dankhold Troggoths (2 miniatures)"),
            ("gw-002", "Warhammer Age of Sigmar: The Dankhold Troggoth"),
            ("gw-003", "Troggoth Dankhold"),
            ("gw-004", "Dankhold Troggoth with club"),
            ("gw-005", "Dankhold Troggoths (2020)"),
            ("gw-006", "Dankhold Troggoth (old version)"),
            ("gw-007", "Dankhold Troggoth Boss"),
        ]
        rows = [{"id": "one", "name_en": "Dankhold Troggoth", "faction_name": "Gloomspite Gitz"}]
        products = {pid: {"name": name, "product_id": pid, "faction": FACTION} for pid, name in names}
        # Same product can appear in more than one indexed listing.
        products["duplicate"] = products["gw-001"].copy()
        products["other"] = {"name": "Dankhold Troggoth", "product_id": "gw-999", "faction": "skaven"}
        report = m.candidates(rows, products)[0]
        self.assertEqual(report["status"], "review")
        self.assertEqual([p["product_id"] for p in report["candidates"]],
                         ["gw-001", "gw-002", "gw-005", "gw-006", "gw-003"])
        self.assertEqual(report["candidates"][0]["match_reason"], "normalized_variant")
        self.assertEqual(report["candidates"][-1]["match_reason"], "word_order")
        self.assertEqual(m.candidates(rows, dict(reversed(list(products.items())))), [report])

    def test_name_matching_examples(self):
        for left, right, reason in [
            ("Bloodreavers", "Blood Reaver", "compound_or_spacing"),
            ("Bloodreavers", "Bloodreaverz", "similar_spelling"),
            ("Flesh Hounds", "Flesh Hound (5 models)", "normalized_variant"),
            ("Doom Wolves", "Doom Wolf", "normalized_variant"),
            ("Lord of Khorne", "Lord of Khorne on foot", "shared_name"),
            ("Wolves and Hounds", "Wolves & Hounds", "normalized_variant"),
            ("Bloodreaver", "Bloodreaver champion", "shared_name"),
        ]:
            with self.subTest(left=left, right=right):
                result = m.review_match(m.review_tokens(left, "blades-of-khorne"),
                                        m.review_tokens(right, "blades-of-khorne"))
                self.assertIsNotNone(result)
                self.assertEqual(result[1], reason)

    def test_unrelated_names_do_not_match(self):
        for left, right in [("Lord of Chaos", "Queen of Order"),
                            ("Orc", "Orb"), ("Bloodreaver", "Skulltaker")]:
            with self.subTest(left=left, right=right):
                self.assertIsNone(m.review_match(m.review_tokens(left, FACTION),
                                                 m.review_tokens(right, FACTION)))

    def test_mollog_mob_is_review_not_exact(self):
        rows = [{"id": "mollog", "name_en": "Mollog", "faction_name": "Gloomspite Gitz"}]
        products = {
            "mob": {"product_id": "gw-99120209058", "name": "Gloomspite Gitz: Mollog's Mob", "faction": FACTION},
            "other-faction": {"product_id": "gw-other", "name": "Mollog", "faction": "skaven"},
        }
        result = m.candidates(rows, products)[0]
        self.assertEqual(result["status"], "review")
        self.assertEqual([p["product_id"] for p in result["candidates"]], ["gw-99120209058"])
        self.assertEqual(result["candidates"][0]["match_reason"], "contained_name")

    def test_short_contained_name_is_whole_token_and_not_generic(self):
        for left, right, expected in [
            ("Bolg", "Bolg's warband", True),
            ("Mollog", "Mollog's Mighty Mob", True),
            ("Mollog", "Mollogaz Mob", False),
            ("Lord", "Lord of Khorne", False),
            ("Guard", "Royal Guard of the Realm", False),
        ]:
            with self.subTest(left=left, right=right):
                result = m.review_match(m.review_tokens(left, FACTION), m.review_tokens(right, FACTION))
                self.assertEqual(result is not None, expected)

    def test_review_requires_explicit_selection_and_persists_it(self):
        import json
        def row(id_, status="review"):
            return {"id": id_, "name": id_, "faction": "Gloomspite Gitz", "status": status,
                    "candidates": [{"product_id": pid, "name": pid,
                                    "page_url": m.BASE + "/sets/" + pid,
                                    "image_url": m.BASE + "/files/set/" + pid + "-0.jpg"}
                                   for pid in ("gw-001", "gw-002")]}
        class FakeImporter:
            existing = {"existing"}
            def __init__(self): self.calls = []
            def apply(self, report, approvals):
                self.calls.append(approvals)
        with tempfile.TemporaryDirectory() as d:
            path = pathlib.Path(d) / "review-approved.json"
            importer = FakeImporter()
            report = [row("one"), row("two"), row("three"), row("existing"), row("exact", "exact")]
            with patch("builtins.input", side_effect=["9", "2", "", "q"]):
                m.apply_review(importer, report, path)
            self.assertEqual(importer.calls, [{"one": "gw-002"}])
            self.assertEqual(json.loads(path.read_text()), {"one": "gw-002"})
            resumed = FakeImporter()
            with patch("builtins.input", side_effect=["q"]):
                m.apply_review(resumed, report, path)
            self.assertEqual(resumed.calls, [{"one": "gw-002"}])

    def test_review_persists_choice_before_failed_import(self):
        import json
        row = {"id": "mollog", "name": "Mollog", "faction": "Gloomspite Gitz",
               "status": "review", "candidates": [{"product_id": "gw-001", "name": "Mollog's Mob",
                   "page_url": m.BASE + "/sets/gw-001", "image_url": m.BASE + "/files/set/gw-001-0.jpg"}]}
        class FailedImporter:
            existing = set()
            def apply(self, report, approvals):
                raise RuntimeError("offline")
        with tempfile.TemporaryDirectory() as d:
            path = pathlib.Path(d) / "review-approved.json"
            with patch("builtins.input", return_value="1"), self.assertRaisesRegex(RuntimeError, "offline"):
                m.apply_review(FailedImporter(), [row], path)
            self.assertEqual(json.loads(path.read_text()), {"mollog": "gw-001"})

    def test_exact_unchanged_with_variant(self):
        row = {"id": "one", "name_en": "Dankhold Troggoth", "faction_name": "Gloomspite Gitz"}
        products = {"a": {"name": "Dankhold Troggoth", "product_id": "gw-123", "faction": FACTION},
                    "b": {"name": "Dankhold Troggoths", "product_id": "gw-456", "faction": FACTION}}
        self.assertEqual(m.candidates([row], products)[0]["status"], "exact")
        self.assertEqual(len(m.candidates([row], products)[0]["candidates"]), 1)

    @unittest.skipUnless(importlib.util.find_spec("PIL"), "Pillow required for image tests")
    def test_generic_mime_valid_image(self):
        from PIL import Image
        data = io.BytesIO()
        Image.new("RGB", (1000, 100), "red").save(data, "JPEG")
        for mime in ("image/jpeg", "image/jpg", "application/octet-stream"):
            result = m.image_to_webp(data.getvalue(), mime, URL)
            with Image.open(io.BytesIO(result)) as image:
                self.assertEqual(image.format, "WEBP")
                self.assertEqual(image.size, (768, 77))

    @unittest.skipUnless(importlib.util.find_spec("PIL"), "Pillow required for image tests")
    def test_reject_html_and_invalid_binary(self):
        for mime in ("text/html", "application/octet-stream", "image/jpeg"):
            with self.subTest(mime=mime), self.assertRaisesRegex(RuntimeError, mime):
                m.image_to_webp(b"<html>Access denied</html>", mime, URL)

    def test_resume(self):
        class Fake:
            def get(self,url):
                return (PAGE if url==URL else PAGE.replace('<a href="'+m.ROOT+'/'+FACTION+'/page-2">next</a>','')).encode(),'text/html'
        with tempfile.TemporaryDirectory() as d,patch.object(m,'Source',Fake):
            p=pathlib.Path(d)/'state.json'
            state={'pending':{},'visited':[],'products':{}}
            m.crawl(state,p,[FACTION],1)
            self.assertEqual(state['pending'][FACTION],[URL+'/page-2'])
            m.crawl(state,p,[FACTION],0)
            self.assertEqual(len(state['visited']),2)
            self.assertFalse(state['pending'][FACTION])
    def test_completed_factions_with_subcategories(self):
        state = {"pending": {FACTION: [], "gitmob-grots": [], "moonclan-grots": [],
                             "spiderfang-grots": [], "troggoths": ["pending"], "blades-of-khorne": []}}
        self.assertEqual(m.completed_parents(state, {FACTION, "blades-of-khorne"}), {"blades-of-khorne"})
        state["pending"]["troggoths"] = []
        self.assertEqual(m.completed_parents(state, {FACTION, "blades-of-khorne"}), {FACTION, "blades-of-khorne"})

    @unittest.skipUnless(importlib.util.find_spec("PIL"), "Pillow required for image tests")
    def test_partial_crawl_saves_before_next_faction_fails(self):
        from PIL import Image
        import urllib.error
        faction = "beasts-of-chaos"
        url = m.BASE + m.ROOT + "/" + faction
        page = PAGE.replace(FACTION, faction).replace(
            f'<a href="{m.ROOT}/{faction}/page-2">next</a>', '')
        image = io.BytesIO()
        Image.new("RGB", (20, 20)).save(image, "JPEG")
        class FakeSource:
            def get(self, address):
                if address == url:
                    return page.encode(), "text/html"
                if "/files/" in address:
                    return image.getvalue(), "application/octet-stream"
                raise urllib.error.HTTPError(address, 403, "Forbidden", {}, None)
        class FakeDB:
            def __init__(self):
                self.saved = set()
                self.objects = set()
            def table(self, *args):
                return [{"id": "source"}]
            def pages(self, *args):
                return [{"catalog_miniature_id": value} for value in self.saved]
            def request(self, path, method="GET", body=None, *args):
                if "/object/info/" in path:
                    if path.replace("/info/", "/") not in self.objects:
                        raise urllib.error.HTTPError(path, 404, "missing", {}, None)
                    return {}
                if "/storage/" in path:
                    self.objects.add(path)
                    return {}
                self.saved.add(body["p_miniature"])
                return True
        rows = [{"id": "one", "name_en": "Dankhold Troggoth", "faction_name": "Beasts of Chaos"}]
        state = {"pending": {}, "visited": [], "products": {}}
        with tempfile.TemporaryDirectory() as d, patch.object(m, "Source", FakeSource):
            db = FakeDB()
            results = pathlib.Path(d) / "results.json"
            importer = m.ImageImporter(db, "test permission", results)
            def progress():
                report = m.candidates(rows, state["products"])
                complete = m.completed_parents(state, {faction})
                importer.apply(report, {r["id"]: r["candidates"][0]["product_id"] for r in report
                                         if r["status"] == "exact" and faction in complete})
            with self.assertRaises(urllib.error.HTTPError):
                m.crawl(state, pathlib.Path(d) / "state.json", [faction, "blades-of-khorne"], 0, progress)
            self.assertEqual(db.saved, {"one"})
            self.assertEqual(importer.results["one"]["status"], "saved")
            self.assertTrue(results.exists())
            restarted = m.ImageImporter(db, "test permission", results)
            restarted.apply(m.candidates(rows, state["products"]), {"one": "gw-123"})
            self.assertEqual(restarted.results["one"]["status"], "existing")
            self.assertEqual(len(db.objects), 1)

    @unittest.skipUnless(importlib.util.find_spec("PIL"), "Pillow required for image tests")
    def test_local_image_never_contacts_source(self):
        from PIL import Image
        with tempfile.TemporaryDirectory() as d, patch.object(m, "Source", side_effect=AssertionError("network")):
            directory = pathlib.Path(d)
            Image.new("RGB", (20, 20)).save(directory / "gw-123.jpg")
            importer = object.__new__(m.ImageImporter)
            importer.image_dir = directory
            self.assertTrue(importer.read_image("gw-123", URL))
            self.assertIsNone(importer.read_image("gw-456", URL))

    def test_missing_image_can_continue_but_403_stops(self):
        import urllib.error
        importer = object.__new__(m.ImageImporter)
        importer.image_dir = None
        class FakeSource:
            def get(self, url):
                raise urllib.error.HTTPError(url, int(url), "error", {}, None)
        importer.source = FakeSource()
        self.assertIsNone(importer.read_image("gw-1", "404"))
        with self.assertRaises(urllib.error.HTTPError):
            importer.read_image("gw-1", "403")

    def test_miniset_waits_after_each_response_including_robots_and_images(self):
        from email.message import Message
        class Clock:
            now = 0.0
            def sleep(self, seconds):
                self.now += seconds
            def monotonic(self):
                return self.now
        clock = Clock()
        starts = []
        class Response:
            def __init__(self, address):
                self.address = address
                self.headers = Message()
                self.headers["Content-Type"] = "text/plain" if address.endswith("robots.txt") else "image/jpeg"
            def __enter__(self):
                return self
            def __exit__(self, *args):
                clock.now += 2  # the transfer itself takes two seconds
            def read(self, *args):
                return b"User-agent: *\nAllow: /\n"
        class Opener:
            def open(self, request, timeout):
                starts.append(clock.now)
                return Response(request.full_url)
        with patch.object(m.Source, "last", None), patch.object(m.time, "sleep", clock.sleep), \
             patch.object(m.time, "monotonic", clock.monotonic), \
             patch.object(m.urllib.request, "build_opener", return_value=Opener()):
            source = m.Source(10)
            source.get(URL)
            source.get(m.BASE + "/files/set/gw-123-0.jpg")
            # A second instance must not reset the shared delay.
            m.Source(10)
        self.assertEqual(starts, [0, 12, 24, 36])

    def test_robots_delay_is_not_reduced(self):
        from email.message import Message
        class Response:
            headers = Message()
            headers["Content-Type"] = "text/plain"
            def __enter__(self): return self
            def __exit__(self, *args): pass
            def read(self, *args): return b"User-agent: *\nCrawl-delay: 45\nRequest-rate: 1/60\n"
        class Opener:
            def open(self, *args, **kwargs): return Response()
        with patch.object(m.Source, "last", None), patch.object(m.urllib.request, "build_opener", return_value=Opener()):
            self.assertEqual(m.Source(10).delay, 60)

    def test_429_persists_cooldown_without_retry(self):
        import json
        import urllib.error
        from email.message import Message
        headers = Message()
        headers["Retry-After"] = "120"
        with tempfile.TemporaryDirectory() as d:
            path = pathlib.Path(d) / "cooldown.json"
            with patch.object(m.Source, "last", None), patch.object(m.time, "time", return_value=1000), \
                 patch.object(m.urllib.request, "build_opener") as factory:
                factory.return_value.open.side_effect = urllib.error.HTTPError(URL, 429, "Too Many Requests", headers, None)
                with self.assertRaisesRegex(RuntimeError, "HTTP 429"):
                    m.Source(10, path)
                self.assertEqual(json.loads(path.read_text())["until"], 1120)
                with self.assertRaisesRegex(RuntimeError, "do not contact"):
                    m.Source(10, path)
                self.assertEqual(factory.return_value.open.call_count, 1)
        self.assertEqual(m.retry_after_until(None, 1000), 44200)
        self.assertEqual(m.retry_after_until("Thu, 01 Jan 1970 00:20:00 GMT", 1000), 1200)

    def test_ssl_eof_retries_bounded_but_certificate_error_does_not(self):
        import ssl
        import urllib.error
        with patch.object(m.Source, "last", None), patch.object(m.time, "sleep") as sleep, \
             patch.object(m.urllib.request, "build_opener") as factory:
            factory.return_value.open.side_effect = urllib.error.URLError(ssl.SSLEOFError("EOF"))
            with self.assertRaisesRegex(RuntimeError, "robots.txt"):
                m.Source()
            self.assertEqual(factory.return_value.open.call_count, 3)
            self.assertIn(unittest.mock.call(30), sleep.call_args_list)
            self.assertIn(unittest.mock.call(60), sleep.call_args_list)
        with patch.object(m.Source, "last", None), patch.object(m.urllib.request, "build_opener") as factory:
            factory.return_value.open.side_effect = urllib.error.URLError(ssl.SSLCertVerificationError("bad cert"))
            with self.assertRaises(RuntimeError):
                m.Source()
            self.assertEqual(factory.return_value.open.call_count, 1)

    def test_403_does_not_retry(self):
        import urllib.error
        with patch.object(m.Source, "last", None), patch.object(m.urllib.request, "build_opener") as factory:
            factory.return_value.open.side_effect = urllib.error.HTTPError(URL, 403, "Forbidden", {}, None)
            with self.assertRaises(urllib.error.HTTPError):
                m.Source()
            self.assertEqual(factory.return_value.open.call_count, 1)

    def test_bad_url(self):
        with self.assertRaises(ValueError):
            m.source_url('https://evil.test/sets/gw-123',m.PRODUCT)
        with self.assertRaises(ValueError):
            m.source_url('/search/gw-123',m.PRODUCT)

if __name__=='__main__': unittest.main()
