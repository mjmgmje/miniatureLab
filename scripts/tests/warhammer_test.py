import importlib.util
import pathlib
import json
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location('warhammer', pathlib.Path(__file__).parents[1] / 'import-warhammer.py')
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
FACTION = 'gloomspite-gitz'
RAW = dict(name='Dankhold Troggoth', alt='Dankhold Troggoth',
           link='/en-GB/shop/Gloomspite-Gitz-Dankhold-Troggoth-2019',
           image='/app/resources/catalog/product/920x950/99120209153_GloomspiteGitzDANKHOLDTROGGOTHCharacterREPACKAGED1.jpg?fm=webp&w=320&h=330')


class WarhammerTests(unittest.TestCase):
    def test_title_and_image(self):
        p = m.product(RAW, FACTION)
        self.assertEqual(p['name'], 'Dankhold Troggoth')
        self.assertEqual(p['sku'], '99120209153')
        self.assertEqual(p['product_id'], 'gloomspite-gitz-dankhold-troggoth-2019')
        self.assertNotIn('?', p['image_url'])
        self.assertEqual(m.ImageImporter.validate_selected(None, p, p['product_id']), (p['image_url'], p['page_url']))

    def test_tags_and_truncated_names_fail(self):
        for name in ('[type=mini_finished]', 'Dankhold Tro...', '', 'Online Only'):
            with self.subTest(name=name), self.assertRaises(ValueError):
                m.product({**RAW, 'name': name}, FACTION)

    def test_shared_sku_different_builds(self):
        a = m.product(RAW, FACTION)
        b = m.product(dict(name='Dankhold Troggboss', alt='Dankhold Troggboss',
            link='/en-GB/shop/Gloomspite-Gitz-Dankhold-Troggboss-2019',
            image=RAW['image'].replace('REPACKAGED1', 'REPACKAGED2')), FACTION)
        self.assertEqual(a['sku'], b['sku'])
        self.assertNotEqual(a['product_id'], b['product_id'])
        self.assertNotEqual(a['image_url'], b['image_url'])
        rows = [dict(id=str(i), name_en=p['name'], faction_name='Gloomspite Gitz') for i,p in enumerate([a,b])]
        report = m.shared.candidates(rows, {'a': a, 'b': b}, {'0'})
        self.assertEqual([r['status'] for r in report], ['existing', 'exact'])
        self.assertEqual(report[0]['candidates'], [])
        self.assertEqual(report[1]['candidates'], [b])

    def test_other_host_rejected(self):
        with self.assertRaises(ValueError):
            m.product({**RAW, 'image': 'https://evil.test'+RAW['image']}, FACTION)

    def test_existing_approval_never_downloads(self):
        importer = object.__new__(m.ImageImporter)
        importer.existing = {'saved'}
        importer.results = {}
        with patch.object(importer, 'record') as record, patch.object(importer, 'read_image') as read:
            importer.apply([dict(id='saved', name='Dankhold Troggoth', candidates=[])], {'saved': 'old'})
        read.assert_not_called()
        self.assertEqual(record.call_args.args[2], 'existing')

    def test_cli_shows_names_and_distinguishes_unindexed(self):
        with tempfile.TemporaryDirectory() as d:
            root = pathlib.Path(d)
            catalogue = root / "rows.json"
            catalogue.write_text(json.dumps([
                dict(id="saved", name_en="Squig Herd", faction_name="Gloomspite Gitz", has_reference_image=True),
                dict(id="pending", name_en="Dankhold Troggoth", faction_name="Gloomspite Gitz"),
            ]))
            products = root / "cards.json"
            products.write_text(json.dumps([RAW]))
            command = [sys.executable, str(pathlib.Path(__file__).parents[1] / "import-warhammer.py"),
                       "--faction", "Gloomspite Gitz", "--catalog-json", str(catalogue),
                       "--state-dir", str(root / "state")]
            pending = subprocess.run(command + ["--report-only"], check=True, capture_output=True, text=True)
            self.assertIn("[not_indexed] Dankhold Troggoth", pending.stdout)
            self.assertIn("[existing] Squig Herd", pending.stdout)
            indexed = subprocess.run(command + ["--products-json", str(products)], check=True, capture_output=True, text=True)
            self.assertIn("[exact] Dankhold Troggoth → Dankhold Troggoth", indexed.stdout)
            self.assertIn("[existing] Squig Herd", indexed.stdout)

    def test_saved_html_uses_product_link_and_verifies_complete_filtered_page(self):
        html = f"""
        <main>
          <button>Miniature Kit<img alt="Cancel filter chip"></button>
          <button>Age of Sigmar &gt; Grand Alliance Destruction &gt; Gloomspite Gitz<img alt="Cancel filter chip"></button>
          <div id="base"><img src="{RAW['image']}" alt="Dankhold Troggoth">
            <button>Online Only</button>
            <h3><a href="{RAW['link']}"><span>Dankhold</span> Troggoth</a></h3>
          </div>
          <p>Showing <span>1</span> of <span>1</span></p>
          <script>throw new Error("never execute scripts")</script>
        </main>"""
        with tempfile.TemporaryDirectory() as d:
            f = pathlib.Path(d) / "listing.html"
            f.write_text(html)
            self.assertEqual(m.saved_products(f, FACTION), [m.product(RAW, FACTION)])
            for broken in (html.replace("Gloomspite Gitz", "Orruk Warclans"),
                           html.replace("of <span>1", "of <span>2"),
                           html.replace("<span>Dankhold</span> Troggoth", "[type=mini_finished]")):
                f.write_text(broken)
                with self.assertRaises(ValueError):
                    m.saved_products(f, FACTION)

    def test_all_factions_reuse_checkpoint_skip_existing_and_apply_in_order(self):
        from unittest.mock import Mock
        rows = [
            dict(id="g", name_en="Dankhold Troggoth", faction_name="Gloomspite Gitz"),
            dict(id="s", name_en="Clanrats", faction_name="Skaven"),
            dict(id="t", name_en="Liberators", faction_name="Stormcast Eternals"),
            dict(id="saved", name_en="Chainrasps", faction_name="Nighthaunt"),
        ]
        db = Mock()
        db.catalogue.return_value = rows
        events = []
        importer = Mock()
        importer.existing = {"saved"}
        importer.results = {}
        def apply(report, approvals):
            events.append(("apply", tuple(approvals)))
            importer.existing.update(approvals)
            importer.results.update({id_: {"status": "saved"} for id_ in approvals})
        importer.apply.side_effect = apply
        def fetch(faction, source, headed):
            self.assertTrue(headed)
            events.append(("fetch", faction))
            name, pid = ("Clanrats", "clanrats") if faction == "skaven" else ("Liberators", "liberators")
            return [dict(name=name, product_id=pid, faction=faction)]
        with tempfile.TemporaryDirectory() as d:
            root = pathlib.Path(d)
            (root / "checkpoint.json").write_text(json.dumps({
                FACTION: {"complete": True, "products": [m.product(RAW, FACTION)]},
            }))
            with patch.object(sys, "argv", ["import-warhammer.py", "--state-dir", d,
                     "--apply-exact", "--rights-note", "mock permission only"]), \
                 patch.object(m.shared, "Supabase", return_value=db), \
                 patch.object(m.shared, "existing_references", return_value={"saved"}), \
                 patch.object(m, "ImageImporter", return_value=importer), \
                 patch.object(m, "Source", return_value=Mock()), \
                 patch.object(m, "fetch_faction", side_effect=fetch):
                m.main()
            self.assertEqual(events, [
                ("apply", ("g",)),
                ("fetch", "skaven"), ("apply", ("s",)),
                ("fetch", "stormcast-eternals"), ("apply", ("t",)),
            ])


if __name__ == '__main__':
    unittest.main()
