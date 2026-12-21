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
    def test_bad_url(self):
        with self.assertRaises(ValueError):
            m.source_url('https://evil.test/sets/gw-123',m.PRODUCT)
        with self.assertRaises(ValueError):
            m.source_url('/search/gw-123',m.PRODUCT)

if __name__=='__main__': unittest.main()
