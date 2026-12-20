import importlib.util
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
