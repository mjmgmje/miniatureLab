-- Catálogo real de pinturas importado desde Paint Commons (CC0 1.0).
-- Fuente: https://github.com/paintcommons/catalog
-- Los colores son aproximados y salen de cartas o muestras publicadas.
-- No inventa nombres, referencias ni hex.
-- Vuelve a generar este archivo con: npm run sync:paints

insert into public.catalog_sources (slug, name, kind, homepage_url)
values ('paintcommons', 'Paint Commons', 'provider', 'https://github.com/paintcommons/catalog')
on conflict (slug) do update
set name = excluded.name,
    homepage_url = excluded.homepage_url,
    last_success_at = now();

insert into public.paint_brands (slug, name)
values ('citadel', 'Citadel')
on conflict (slug) do update set name = excluded.name;

insert into public.paint_brands (slug, name)
values ('the-army-painter', 'The Army Painter')
on conflict (slug) do update set name = excluded.name;

insert into public.paint_brands (slug, name)
values ('vallejo', 'Vallejo')
on conflict (slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'air', 'Air'
from public.paint_brands
where slug = 'citadel'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'base', 'Base'
from public.paint_brands
where slug = 'citadel'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'contrast', 'Contrast'
from public.paint_brands
where slug = 'citadel'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'dry', 'Dry'
from public.paint_brands
where slug = 'citadel'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'glaze', 'Glaze'
from public.paint_brands
where slug = 'citadel'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'layer', 'Layer'
from public.paint_brands
where slug = 'citadel'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'shade', 'Shade'
from public.paint_brands
where slug = 'citadel'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'spray', 'Spray'
from public.paint_brands
where slug = 'citadel'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'technical', 'Technical'
from public.paint_brands
where slug = 'citadel'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'tone-pro', 'Tone Pro'
from public.paint_brands
where slug = 'citadel'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'd-d-nolzur-s-marvelous-pigments', 'D&D Nolzur''s Marvelous Pigments'
from public.paint_brands
where slug = 'the-army-painter'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'infinity', 'Infinity'
from public.paint_brands
where slug = 'the-army-painter'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'masterclass-john-blanche', 'Masterclass John Blanche'
from public.paint_brands
where slug = 'the-army-painter'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'speedpaint-2-0', 'Speedpaint 2.0'
from public.paint_brands
where slug = 'the-army-painter'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'speedpaint-original', 'Speedpaint (original)'
from public.paint_brands
where slug = 'the-army-painter'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'warpaints-air', 'Warpaints Air'
from public.paint_brands
where slug = 'the-army-painter'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'warpaints-fanatic', 'Warpaints Fanatic'
from public.paint_brands
where slug = 'the-army-painter'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'warpaints-fanatic-effects', 'Warpaints Fanatic Effects'
from public.paint_brands
where slug = 'the-army-painter'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'warpaints-fanatic-metallic', 'Warpaints Fanatic Metallic'
from public.paint_brands
where slug = 'the-army-painter'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'warpaints-fanatic-wash', 'Warpaints Fanatic Wash'
from public.paint_brands
where slug = 'the-army-painter'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'warpaints-original', 'Warpaints (original)'
from public.paint_brands
where slug = 'the-army-painter'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'warpaints-original-metallic', 'Warpaints (original) Metallic'
from public.paint_brands
where slug = 'the-army-painter'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'warpaints-primer', 'Warpaints Primer'
from public.paint_brands
where slug = 'the-army-painter'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'warpaints-tone', 'Warpaints Tone'
from public.paint_brands
where slug = 'the-army-painter'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'zombicide-paint-set', 'Zombicide Paint Set'
from public.paint_brands
where slug = 'the-army-painter'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'arte-deco', 'Arte Deco'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'arte-deco-colores-fluoresecents', 'Arte Deco Colores Fluoresecents'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'game-air', 'Game Air'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'game-color', 'Game Color'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'game-color-fluo', 'Game Color Fluo'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'game-color-ink', 'Game Color Ink'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'game-color-metallic', 'Game Color Metallic'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'game-color-special-fx', 'Game Color Special FX'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'game-color-varnish', 'Game Color Varnish'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'game-ink', 'Game Ink'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'game-wash', 'Game Wash'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'hobby-paint', 'Hobby Paint'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'liquid-gold', 'Liquid Gold'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'mecha-color', 'Mecha Color'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'mecha-color-fluorescent', 'Mecha Color Fluorescent'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'mecha-color-metallic', 'Mecha Color Metallic'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'mecha-color-weathering', 'Mecha Color Weathering'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'metal-color', 'Metal Color'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'model-air', 'Model Air'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'model-color', 'Model Color'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'model-color-metallic', 'Model Color Metallic'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'model-color-varnish', 'Model Color Varnish'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'nocturna-models', 'Nocturna Models'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'panzer-aces', 'Panzer Aces'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'premium-airbrush-color', 'Premium Airbrush Color'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'squidmar-color', 'Squidmar Color'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'squidmar-color-fluorescent', 'Squidmar Color Fluorescent'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'squidmar-color-ink', 'Squidmar Color Ink'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'squidmar-color-metallic', 'Squidmar Color Metallic'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'surface-primer', 'Surface Primer'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'true-metallic-metal-airbrush', 'True Metallic Metal Airbrush'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'true-metallic-metal-base', 'True Metallic Metal Base'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'true-metallic-metal-light', 'True Metallic Metal Light'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'true-metallic-metal-shade', 'True Metallic Metal Shade'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'varnish', 'Varnish'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'wash-fx', 'Wash FX'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'weathering-fx', 'Weathering FX'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'xpress-color', 'Xpress Color'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paint_ranges (brand_id, slug, name)
select id, 'xpress-color-intense', 'Xpress Color Intense'
from public.paint_brands
where slug = 'vallejo'
on conflict (brand_id, slug) do update set name = excluded.name;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('citadel', 'air', 'Abaddon Black', null, 'acrylic', '#111111', 'Paint Commons · current · warhammer-colour-chart-2026', '390a1eb2-f5cb-4412-9167-737997e8b5eb'),
    ('citadel', 'air', 'Administratum Grey', null, 'acrylic', '#93979A', 'Paint Commons · current · warhammer-colour-chart-2026', 'fee0b3ef-b378-4bd1-9231-ee55f1502f4f'),
    ('citadel', 'air', 'Air Caste Thinner', null, 'acrylic', '#FFFFFF', 'Paint Commons · current · warhammer-colour-chart-2026', 'fbfad2b5-feca-495c-914f-3ec7ddd14096'),
    ('citadel', 'air', 'Angron Red Clear', null, 'acrylic', '#D07E67', 'Paint Commons · current · warhammer-colour-chart-2026', 'c1965eca-d136-4295-b522-044386cf4ae2'),
    ('citadel', 'air', 'Averland Sunset', null, 'acrylic', '#DE8F30', 'Paint Commons · current · warhammer-colour-chart-2026', 'a32f08c0-7e2f-4a56-9474-67a6ad6c6354'),
    ('citadel', 'air', 'Balor Brown', null, 'acrylic', '#875408', 'Paint Commons · current · miniature-paints', '7298caa3-ada6-4d0b-85f4-968f835d74d9'),
    ('citadel', 'air', 'Balthasar Gold', null, 'metallic', '#C49A88', 'Paint Commons · current · warhammer-colour-chart-2026', '0b126ce8-7db0-469c-a1ca-1da7752cd16b'),
    ('citadel', 'air', 'Baneblade Brown', null, 'acrylic', '#756858', 'Paint Commons · current · warhammer-colour-chart-2026', '90dfd5f0-0302-4ca1-a8d8-dfe2417d3e1e'),
    ('citadel', 'air', 'Caledor Sky', null, 'acrylic', '#366699', 'Paint Commons · current · miniature-paints', '885fbd87-5178-4ab8-aa4a-961212440ff1'),
    ('citadel', 'air', 'Calgar Blue', null, 'acrylic', '#2A497F', 'Paint Commons · current · miniature-paints', '44693bdd-4386-4942-afd2-3e8eb8b836e7'),
    ('citadel', 'air', 'Caliban Green', null, 'acrylic', '#2E4241', 'Paint Commons · current · warhammer-colour-chart-2026', 'a8dbfbaa-db04-4fd1-b0ac-fdb5e162ee50'),
    ('citadel', 'air', 'Calth Blue Clear', null, 'acrylic', '#73B1E1', 'Paint Commons · current · warhammer-colour-chart-2026', '24856a93-70fb-4320-88ac-9824061ca74d'),
    ('citadel', 'air', 'Castellan Green', null, 'acrylic', '#3A4235', 'Paint Commons · current · warhammer-colour-chart-2026', '270bdbad-7b12-43cd-bbeb-dd038abebc0c'),
    ('citadel', 'air', 'Castellax Bronze', null, 'metallic', '#C68351', 'Paint Commons · current · miniature-paints', '3f567cb8-cb74-488e-85d5-39c4e2e310ac'),
    ('citadel', 'air', 'Chemos Purple', null, 'acrylic', '#4F356C', 'Paint Commons · current · miniature-paints', 'bcbd6641-9036-49c9-af3d-5024cf8d2516'),
    ('citadel', 'air', 'Corvus Black', null, 'acrylic', '#13181E', 'Paint Commons · current · warhammer-colour-chart-2026', '3cc6a0bd-3848-496a-bb59-7ed1bff5a91f'),
    ('citadel', 'air', 'Dawnstone', null, 'acrylic', '#717574', 'Paint Commons · current · warhammer-colour-chart-2026', '7dfae7be-b2e7-416f-befa-d721487b3529'),
    ('citadel', 'air', 'Death Korps Drab', null, 'acrylic', '#3D4539', 'Paint Commons · current · miniature-paints', 'f78aa8b4-7af9-4dac-a169-5ca1c96e1d53'),
    ('citadel', 'air', 'Deathclaw Brown', null, 'acrylic', '#AF634F', 'Paint Commons · current · miniature-paints', '7b97fe94-27da-45eb-b19d-a2f6ab436a58'),
    ('citadel', 'air', 'Deathshroud Clear', null, 'acrylic', '#1C1C1B', 'Paint Commons · current · miniature-paints', 'f51b190d-7a6d-47bd-a9ed-42a9b853d2b2'),
    ('citadel', 'air', 'Deathworld Forest', null, 'acrylic', '#54523B', 'Paint Commons · current · warhammer-colour-chart-2026', '62ceab75-1c60-43fa-abbe-e3500eabf427'),
    ('citadel', 'air', 'Dryad Bark', null, 'acrylic', '#2B2A24', 'Paint Commons · current · miniature-paints', '71123c17-1d43-4958-9611-6309bcd3aa36'),
    ('citadel', 'air', 'Eidolon Purple Clear', null, 'acrylic', '#8F78AF', 'Paint Commons · current · warhammer-colour-chart-2026', 'eacc1ec6-8f92-4382-b21e-0bf8d9fe8556'),
    ('citadel', 'air', 'Elysian Green', null, 'acrylic', '#777A43', 'Paint Commons · current · warhammer-colour-chart-2026', '272bccb6-3f6e-43a3-8317-ad2b1384ddfd'),
    ('citadel', 'air', 'Evil Sunz Scarlet', null, 'acrylic', '#C12529', 'Paint Commons · current · warhammer-colour-chart-2026', '1a43578d-3249-4ec0-87f9-502049e379de'),
    ('citadel', 'air', 'Fenrisian Grey', null, 'acrylic', '#7CA4BE', 'Paint Commons · current · warhammer-colour-chart-2026', '3d747977-7c0e-40da-aeef-9547a32cf3f8'),
    ('citadel', 'air', 'Flash Gitz Yellow', null, 'acrylic', '#F8C02F', 'Paint Commons · current · warhammer-colour-chart-2026', '0a8dac07-c5df-428e-ba3d-ef726a9f14a2'),
    ('citadel', 'air', 'Gal Vorbak Red', null, 'acrylic', '#4B213C', 'Paint Commons · current · miniature-paints', 'c9b4e102-de66-4c0a-9eff-bb59c1bd0176'),
    ('citadel', 'air', 'Genestealer Purple', null, 'acrylic', '#7658A5', 'Paint Commons · current · miniature-paints', '63f6eae0-59ac-49ee-ae65-1ba60329a6f7'),
    ('citadel', 'air', 'Grey Knights Steel', null, 'metallic', '#A8BBCB', 'Paint Commons · current · warhammer-colour-chart-2026', '2190a09a-56d5-45f1-a53a-9a26b00e8688'),
    ('citadel', 'air', 'Iron Hands Steel', null, 'metallic', '#B2A79F', 'Paint Commons · current · miniature-paints', 'be314fc5-44d8-44b2-bf0c-669bbec7d992'),
    ('citadel', 'air', 'Ironbreaker', null, 'metallic', '#899092', 'Paint Commons · current · miniature-paints', 'c7265ef4-031e-4ecf-81cc-79b828499998'),
    ('citadel', 'air', 'Kakophoni Purple', null, 'acrylic', '#8869AE', 'Paint Commons · current · miniature-paints', '0a30089e-275d-47a6-9855-fab376fe0f64'),
    ('citadel', 'air', 'Kantor Blue', null, 'acrylic', '#2A3D5B', 'Paint Commons · current · warhammer-colour-chart-2026', '9d96036f-74ae-46fd-b987-894a1e7b0c26'),
    ('citadel', 'air', 'Karak Stone', null, 'acrylic', '#B7945C', 'Paint Commons · current · miniature-paints', '34334803-aa40-493b-854b-af340b4fae57'),
    ('citadel', 'air', 'Khorne Red', null, 'acrylic', '#68262A', 'Paint Commons · current · warhammer-colour-chart-2026', 'e17da106-3993-44fe-964d-e20b7568e5cd'),
    ('citadel', 'air', 'Kislev Flesh', null, 'acrylic', '#E6A98C', 'Paint Commons · current · warhammer-colour-chart-2026', '96f30f87-c0bf-45b4-a870-9350b71e7bfc'),
    ('citadel', 'air', 'Leadbelcher', null, 'metallic', '#A5A1A0', 'Paint Commons · current · warhammer-colour-chart-2026', '5a8c4fc9-5e5b-4663-8576-7ac123b28985'),
    ('citadel', 'air', 'Lothern Blue', null, 'acrylic', '#37A2CE', 'Paint Commons · current · warhammer-colour-chart-2026', '6c670a43-2c42-4648-aeb5-b25a1901d784'),
    ('citadel', 'air', 'Lupercal Green', null, 'acrylic', '#002C2B', 'Paint Commons · current · miniature-paints', '5bc9c52f-ea30-4670-8ded-11316043124b'),
    ('citadel', 'air', 'Macragge Blue', null, 'acrylic', '#2D437C', 'Paint Commons · current · warhammer-colour-chart-2026', '2a259517-47ee-414c-9f45-edc4be858723'),
    ('citadel', 'air', 'Mechanicus Standard Grey', null, 'acrylic', '#4C565F', 'Paint Commons · current · warhammer-colour-chart-2026', 'e41bf04d-3757-4e48-9bb1-c60b32fe120d'),
    ('citadel', 'air', 'Mephiston Red', null, 'acrylic', '#831B1C', 'Paint Commons · current · warhammer-colour-chart-2026', '18455a38-91e6-47b2-be96-ecc4f6d35f3a'),
    ('citadel', 'air', 'Moot Green', null, 'acrylic', '#599938', 'Paint Commons · current · warhammer-colour-chart-2026', '9b3c7e38-e5f8-4f49-af1e-5b08ab49c471'),
    ('citadel', 'air', 'Mortarion Green Clear', null, 'acrylic', '#6B9271', 'Paint Commons · current · warhammer-colour-chart-2026', '1eeb224e-9c32-4fbd-a890-d8a0d71f49de'),
    ('citadel', 'air', 'Mournfang Brown', null, 'acrylic', '#532E1E', 'Paint Commons · current · warhammer-colour-chart-2026', '2b91928c-3070-4620-ad47-89c9d1bffe30'),
    ('citadel', 'air', 'Night Lords Blue', null, 'acrylic', '#282F41', 'Paint Commons · current · warhammer-colour-chart-2026', '6fd0acec-4184-40ed-bd15-9c6adb525b11'),
    ('citadel', 'air', 'Nocturne Green', null, 'acrylic', '#162A29', 'Paint Commons · current · miniature-paints', 'fc177ab0-36dd-4057-8fd0-2ec21d85d58a'),
    ('citadel', 'air', 'Ogryn Camo', null, 'acrylic', '#AAA472', 'Paint Commons · current · warhammer-colour-chart-2026', '620e7658-a43c-459b-962f-d040e45c7f15'),
    ('citadel', 'air', 'Phalanx Yellow', null, 'acrylic', '#FCD52F', 'Paint Commons · current · warhammer-colour-chart-2026', '1f65f573-b1b5-4f6c-b696-70c70247a97e'),
    ('citadel', 'air', 'Phoenician Purple', null, 'acrylic', '#4F486A', 'Paint Commons · current · warhammer-colour-chart-2026', '97449f54-4fb3-439e-8483-31d9c42419d7'),
    ('citadel', 'air', 'Pyroclast Orange Clear', null, 'acrylic', '#ED8022', 'Paint Commons · current · miniature-paints', 'a333236b-862e-49ac-aa3a-66ea4708af06'),
    ('citadel', 'air', 'Relictor Gold', null, 'metallic', '#EAC58F', 'Paint Commons · current · miniature-paints', '65997678-176c-4322-9fe4-0f1f2a7a6cc3'),
    ('citadel', 'air', 'Runefang Steel', null, 'metallic', '#D8D8DA', 'Paint Commons · current · warhammer-colour-chart-2026', '692b2046-ea3c-4db4-9321-3f247b0d2053'),
    ('citadel', 'air', 'Russ Grey', null, 'acrylic', '#6485A8', 'Paint Commons · current · warhammer-colour-chart-2026', 'c697f8ac-c6a0-49b6-a76b-731e4328c245'),
    ('citadel', 'air', 'Sigismund Yellow Clear', null, 'acrylic', '#FFE32F', 'Paint Commons · current · miniature-paints', 'ed4ccde7-90e5-445d-848e-b6b958db521a'),
    ('citadel', 'air', 'Sons of Horus Green', null, 'acrylic', '#00545E', 'Paint Commons · current · miniature-paints', 'ed59ce56-43e9-468a-b5c3-0fc7bf513d6f'),
    ('citadel', 'air', 'Steel Legion Drab', null, 'acrylic', '#584E2D', 'Paint Commons · current · miniature-paints', 'dbcdec3a-98c1-43b4-bdce-9f139fd8525c'),
    ('citadel', 'air', 'Straken Green', null, 'acrylic', '#597F1C', 'Paint Commons · current · miniature-paints', 'c344e9d8-f984-4ed6-b840-6111dc692856'),
    ('citadel', 'air', 'Sybarite Green', null, 'acrylic', '#17A166', 'Paint Commons · current · miniature-paints', 'fcace1a0-4ab1-4d87-9c76-96b5aba79512'),
    ('citadel', 'air', 'Tallarn Sand', null, 'acrylic', '#A07409', 'Paint Commons · current · miniature-paints', '07003ce9-74f2-4b3e-a29b-843f5b663a77'),
    ('citadel', 'air', 'Tau Light Ochre', null, 'acrylic', '#BC6B10', 'Paint Commons · current · miniature-paints', 'f2e91195-3cfd-4654-9254-8b2d8a7d7cf9'),
    ('citadel', 'air', 'Temple Guard Blue', null, 'acrylic', '#008E9C', 'Paint Commons · current · warhammer-colour-chart-2026', 'b195ebc2-c7cd-4ec6-a2d0-e1460cd712c7'),
    ('citadel', 'air', 'Terminatus Stone', null, 'acrylic', '#C8B79D', 'Paint Commons · current · miniature-paints', '2ee84c73-5bda-4d3f-97eb-17a26436ce2c'),
    ('citadel', 'air', 'Thallax Gold', null, 'metallic', '#E2B784', 'Paint Commons · current · warhammer-colour-chart-2026', '4d668699-1ef5-4eda-85a0-8c92690c41e4'),
    ('citadel', 'air', 'The Fang', null, 'acrylic', '#465572', 'Paint Commons · current · warhammer-colour-chart-2026', '60b60665-b946-4f3f-af6a-61815ab66c46'),
    ('citadel', 'air', 'Troll Slayer Orange', null, 'acrylic', '#F46E39', 'Paint Commons · current · warhammer-colour-chart-2026', '50641fdd-adab-491a-89f6-2e3dd4d1139b'),
    ('citadel', 'air', 'Tuskgor Fur', null, 'acrylic', '#863231', 'Paint Commons · current · miniature-paints', 'e15ad302-034b-43dc-b43b-321e6a8b2805'),
    ('citadel', 'air', 'Typhon Ash', null, 'acrylic', '#C9BA9D', 'Paint Commons · current · warhammer-colour-chart-2026', '29eac672-62e3-40e2-9b7b-55bcdbfbbdc9'),
    ('citadel', 'air', 'Ulthuan Grey', null, 'acrylic', '#C4C9C5', 'Paint Commons · current · warhammer-colour-chart-2026', '01cddf06-fffa-4ade-a81b-fc8ba8f58879'),
    ('citadel', 'air', 'Ushabti Bone', null, 'acrylic', '#BFAB88', 'Paint Commons · current · warhammer-colour-chart-2026', 'ec38f570-719a-4179-bfad-144bef7d8c03'),
    ('citadel', 'air', 'Valdor Gold', null, 'metallic', '#CE8D51', 'Paint Commons · current · miniature-paints', 'f233b01d-989c-4597-927a-ad8dc459d34e'),
    ('citadel', 'air', 'Vulkan Green', null, 'acrylic', '#223C2E', 'Paint Commons · current · miniature-paints', '88ce6f4a-82d9-4de1-84d9-5c41a6cfbbb3'),
    ('citadel', 'air', 'Warboss Green', null, 'acrylic', '#317E57', 'Paint Commons · current · miniature-paints', '729a0906-151b-4e7a-8a9c-44a91a628c49'),
    ('citadel', 'air', 'White Scar', null, 'acrylic', '#FFFFFF', 'Paint Commons · current · warhammer-colour-chart-2026', 'e877701a-8b5b-4be2-b795-5e123409ec3b'),
    ('citadel', 'air', 'Word Bearers Red', null, 'acrylic', '#620104', 'Paint Commons · current · miniature-paints', '31923ba7-e37a-404b-867f-58402f62a32d'),
    ('citadel', 'air', 'XV-88', null, 'acrylic', '#6C4811', 'Paint Commons · current · miniature-paints', '99fd2d3d-5dc2-49ae-b00b-1c932e444d45'),
    ('citadel', 'air', 'Zandri Dust', null, 'acrylic', '#9F8564', 'Paint Commons · current · warhammer-colour-chart-2026', '0cc66481-8766-4daa-998f-d47f78cdaec1'),
    ('citadel', 'base', 'Abaddon Black', null, 'acrylic', '#111111', 'Paint Commons · current · warhammer-colour-chart-2026', 'b95af7c8-6a4f-48fe-a60a-b17f5b5c4f6d'),
    ('citadel', 'base', 'Averland Sunset', null, 'acrylic', '#DE8F30', 'Paint Commons · current · warhammer-colour-chart-2026', '63d4589e-718c-48eb-81ee-bed03eb9cf9f')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('citadel', 'base', 'Balthasar Gold', null, 'metallic', '#C59B8A', 'Paint Commons · current · warhammer-colour-chart-2026', '7396c6e6-4869-47ec-861b-a2761043e444'),
    ('citadel', 'base', 'Barak-Nar Burgundy', null, 'acrylic', '#3E2230', 'Paint Commons · current · warhammer-colour-chart-2026', 'eee90bea-9e6c-4f37-bc31-717c56b537af'),
    ('citadel', 'base', 'Bugman''s Glow', null, 'acrylic', '#935E58', 'Paint Commons · current · warhammer-colour-chart-2026', '35b54d03-31eb-43c4-b5a1-231fb072bd24'),
    ('citadel', 'base', 'Caledor Sky', null, 'acrylic', '#13598D', 'Paint Commons · current · warhammer-colour-chart-2026', 'd5278ff6-bbf1-4431-a50e-7a191259f178'),
    ('citadel', 'base', 'Caliban Green', null, 'acrylic', '#2E4241', 'Paint Commons · current · warhammer-colour-chart-2026', 'ccb6ae8e-c3e4-4a76-8139-8c45230413ed'),
    ('citadel', 'base', 'Castellan Green', null, 'acrylic', '#3A4235', 'Paint Commons · current · warhammer-colour-chart-2026', '6b21cf81-67d5-4b37-bad9-5b8c0900d9e7'),
    ('citadel', 'base', 'Catachan Flesh', null, 'acrylic', '#493831', 'Paint Commons · current · warhammer-colour-chart-2026', '43bd3c0e-6fcd-4035-a685-43021a8d83db'),
    ('citadel', 'base', 'Celestra Grey', null, 'acrylic', '#9CABB2', 'Paint Commons · current · warhammer-colour-chart-2026', '1c419a2c-8b1f-4523-aeb8-61e80a464a11'),
    ('citadel', 'base', 'Corax White', null, 'acrylic', '#C3C7CA', 'Paint Commons · current · warhammer-colour-chart-2026', 'db5a84e8-aaa1-4edb-a00d-8a4f74ca0a16'),
    ('citadel', 'base', 'Corvus Black', null, 'acrylic', '#13181E', 'Paint Commons · current · warhammer-colour-chart-2026', 'c9dc6c2f-de31-4afb-b93c-52e5e0d7bb0c'),
    ('citadel', 'base', 'Daemonette Hide', null, 'acrylic', '#585067', 'Paint Commons · current · warhammer-colour-chart-2026', 'd0365f78-c832-4484-b73c-36d16de2b431'),
    ('citadel', 'base', 'Death Guard Green', null, 'acrylic', '#757657', 'Paint Commons · current · warhammer-colour-chart-2026', '6be54d6b-2af5-4ad1-8cd3-05c91c688a71'),
    ('citadel', 'base', 'Death Korps Drab', null, 'acrylic', '#42453C', 'Paint Commons · current · warhammer-colour-chart-2026', '6d547dc0-c7ea-4f6a-a9ab-4fc78a9b440c'),
    ('citadel', 'base', 'Deathworld Forest', null, 'acrylic', '#54523B', 'Paint Commons · current · warhammer-colour-chart-2026', 'd34d276f-d1c5-43ff-aeb5-850b090792f9'),
    ('citadel', 'base', 'Dryad Bark', null, 'acrylic', '#362E2C', 'Paint Commons · current · warhammer-colour-chart-2026', 'e5dd3d7d-4727-472c-820c-d0122140ca78'),
    ('citadel', 'base', 'Gal Vorbak Red', null, 'acrylic', '#6A2A3A', 'Paint Commons · current · warhammer-colour-chart-2026', '7ce36d56-9bcf-4004-a074-e26e2faa34b0'),
    ('citadel', 'base', 'Grey Knights Steel', null, 'metallic', '#A8BBCB', 'Paint Commons · current · warhammer-colour-chart-2026', '2467ec0d-62de-4937-a318-97dbed5d1eab'),
    ('citadel', 'base', 'Grey Seer', null, 'acrylic', '#B8B9BB', 'Paint Commons · current · warhammer-colour-chart-2026', 'dcfcf8e7-964c-4b27-a4a2-4ade72f2bdd3'),
    ('citadel', 'base', 'Hobgrot Hide', null, 'acrylic', '#AE8E41', 'Paint Commons · current · warhammer-colour-chart-2026', '752820de-5bcc-420b-bfb1-489d63d3c2aa'),
    ('citadel', 'base', 'Incubi Darkness', null, 'acrylic', '#1F333C', 'Paint Commons · current · warhammer-colour-chart-2026', '4b98749d-5833-4821-a46b-0e8e296f18b4'),
    ('citadel', 'base', 'Ionrach Skin', null, 'acrylic', '#BCBAA3', 'Paint Commons · current · warhammer-colour-chart-2026', '06867ed9-e552-4b87-90ca-b45b94d1f32a'),
    ('citadel', 'base', 'Iron Hands Steel', null, 'metallic', '#ABA8A7', 'Paint Commons · current · warhammer-colour-chart-2026', '5b9d7cf8-9c0a-4802-aa37-91a5e77f2f09'),
    ('citadel', 'base', 'Iron Warriors', null, 'metallic', '#8F8A8A', 'Paint Commons · current · warhammer-colour-chart-2026', '67f1dec0-3916-4f5e-a2da-0606848defbb'),
    ('citadel', 'base', 'Jokaero Orange', null, 'acrylic', '#C36A3E', 'Paint Commons · current · warhammer-colour-chart-2026', 'ba217e4d-55f1-4cd4-8085-b537ed84a61c'),
    ('citadel', 'base', 'Kantor Blue', null, 'acrylic', '#2A3D5B', 'Paint Commons · current · warhammer-colour-chart-2026', '41522ab4-f784-4275-993e-307f8a59cc1f'),
    ('citadel', 'base', 'Khorne Red', null, 'acrylic', '#68262A', 'Paint Commons · current · warhammer-colour-chart-2026', 'b39157d5-9ef9-4331-b3e0-a58d32f493c3'),
    ('citadel', 'base', 'Leadbelcher', null, 'metallic', '#A6A2A1', 'Paint Commons · current · warhammer-colour-chart-2026', '7c832b70-964f-44f0-b0e3-54b1f2000b73'),
    ('citadel', 'base', 'Lupercal Green', null, 'acrylic', '#1A4647', 'Paint Commons · current · warhammer-colour-chart-2026', 'bb93f241-3c92-43fc-a137-4b18e5f12bce'),
    ('citadel', 'base', 'Macragge Blue', null, 'acrylic', '#2D437C', 'Paint Commons · current · warhammer-colour-chart-2026', '79fd9a1e-6ce2-4098-b63b-bf4be691d222'),
    ('citadel', 'base', 'Mechanicus Standard Grey', null, 'acrylic', '#4C565F', 'Paint Commons · current · warhammer-colour-chart-2026', '4f379138-eedd-42e6-9f63-7bc8732e0755'),
    ('citadel', 'base', 'Mephiston Red', null, 'acrylic', '#831B1C', 'Paint Commons · current · warhammer-colour-chart-2026', '591ad93f-ec95-4b87-a44c-0163092724cb'),
    ('citadel', 'base', 'Morghast Bone', null, 'acrylic', '#B29A6C', 'Paint Commons · current · warhammer-colour-chart-2026', 'b87ce990-c6c3-4114-8924-e0bc898e11af'),
    ('citadel', 'base', 'Mournfang Brown', null, 'acrylic', '#532E1E', 'Paint Commons · current · warhammer-colour-chart-2026', '03fb56c4-5025-41bc-ac77-dd1ad090b6ae'),
    ('citadel', 'base', 'Naggaroth Night', null, 'acrylic', '#2C2340', 'Paint Commons · current · warhammer-colour-chart-2026', 'b7a148ae-f8ac-4c37-9a96-8ef736716d44'),
    ('citadel', 'base', 'Night Lords Blue', null, 'acrylic', '#282F41', 'Paint Commons · current · warhammer-colour-chart-2026', 'e091f345-48f6-4f55-bb4a-1dbe2608618a'),
    ('citadel', 'base', 'Nocturne Green', null, 'acrylic', '#013A31', 'Paint Commons · current · warhammer-colour-chart-2026', '258f2871-63f8-4abb-8eaf-bbb4074dc36b'),
    ('citadel', 'base', 'Orruk Flesh', null, 'acrylic', '#8F9A58', 'Paint Commons · current · warhammer-colour-chart-2026', '71494bbf-01e8-4e6d-a9f5-bae5d21ee093'),
    ('citadel', 'base', 'Phoenician Purple', null, 'acrylic', '#4F486A', 'Paint Commons · current · warhammer-colour-chart-2026', '47090306-de25-4c6f-bcbf-b01e07a3944c'),
    ('citadel', 'base', 'Rakarth Flesh', null, 'acrylic', '#A3928A', 'Paint Commons · current · warhammer-colour-chart-2026', '57098a6f-b73e-472d-9312-02a8a9228b31'),
    ('citadel', 'base', 'Ratskin Flesh', null, 'acrylic', '#C77859', 'Paint Commons · current · warhammer-colour-chart-2026', 'e3df0241-922b-4f4f-8045-c02a14451077'),
    ('citadel', 'base', 'Retributor Armour', null, 'metallic', '#E4B887', 'Paint Commons · current · warhammer-colour-chart-2026', 'a9ce8ff0-7efd-437c-b615-ba937e213ef1'),
    ('citadel', 'base', 'Rhinox Hide', null, 'acrylic', '#362C2A', 'Paint Commons · current · warhammer-colour-chart-2026', '80eba9f9-534b-40cc-9f66-1a23a4b432e3'),
    ('citadel', 'base', 'Runelord Brass', null, 'metallic', '#BDA390', 'Paint Commons · current · warhammer-colour-chart-2026', '9756a284-31d2-400c-8b12-12ede6ee21c5'),
    ('citadel', 'base', 'Screamer Pink', null, 'acrylic', '#652536', 'Paint Commons · current · warhammer-colour-chart-2026', 'bcd0bc05-cd2a-4813-a485-f8fb715c376a'),
    ('citadel', 'base', 'Screaming Bell', null, 'metallic', '#DDA084', 'Paint Commons · current · warhammer-colour-chart-2026', '5dce8cfc-6236-47fd-afc2-37f524fbcabc'),
    ('citadel', 'base', 'Steel Legion Drab', null, 'acrylic', '#684F3B', 'Paint Commons · current · warhammer-colour-chart-2026', '7b2c393d-60e2-4def-b287-9a7770fca6ba'),
    ('citadel', 'base', 'Stegadon Scale Green', null, 'acrylic', '#274150', 'Paint Commons · current · warhammer-colour-chart-2026', 'fab6c69d-37a5-4b77-ac39-d64d28eab618'),
    ('citadel', 'base', 'The Fang', null, 'acrylic', '#465572', 'Paint Commons · current · warhammer-colour-chart-2026', '69619cd8-7a9a-4104-afed-3492d96face5'),
    ('citadel', 'base', 'Thondia Brown', null, 'acrylic', '#473835', 'Paint Commons · current · warhammer-colour-chart-2026', '991744aa-dac4-4889-b9eb-27bb9c4bc068'),
    ('citadel', 'base', 'Thousand Sons Blue', null, 'acrylic', '#006786', 'Paint Commons · current · warhammer-colour-chart-2026', '6d8565b5-7571-48cf-8396-eef889e3ced1'),
    ('citadel', 'base', 'Waaagh! Flesh', null, 'acrylic', '#3F5548', 'Paint Commons · current · warhammer-colour-chart-2026', 'cef7f87c-6723-46eb-acc6-2a0da9b1cce0'),
    ('citadel', 'base', 'Warplock Bronze', null, 'metallic', '#8D7A72', 'Paint Commons · current · warhammer-colour-chart-2026', '453d168c-9deb-4c35-a9a6-3a523536e33e'),
    ('citadel', 'base', 'Wraithbone', null, 'acrylic', '#D0C7B6', 'Paint Commons · current · warhammer-colour-chart-2026', 'cd97f542-671a-4ccc-8dcb-d14514333574'),
    ('citadel', 'base', 'XV-88', null, 'acrylic', '#8B6443', 'Paint Commons · current · warhammer-colour-chart-2026', '68305da2-7ad1-433d-a6dc-40dc20abedce'),
    ('citadel', 'base', 'Zandri Dust', null, 'acrylic', '#9F8564', 'Paint Commons · current · warhammer-colour-chart-2026', '685b6c75-7203-430c-b14f-698b5cd71f83'),
    ('citadel', 'contrast', 'Aeldari Emerald', null, 'speedpaint', '#00B9AB', 'Paint Commons · current · warhammer-colour-chart-2026', 'e7e24ac3-819b-4930-85f6-8283ce4724e0'),
    ('citadel', 'contrast', 'Aethermatic Blue', null, 'speedpaint', '#A8D2D1', 'Paint Commons · current · arcturus-miniature-paints', '268404a8-a25f-451c-8b3d-4b004b3dd855'),
    ('citadel', 'contrast', 'Aggaros Dunes', null, 'speedpaint', '#DCB665', 'Paint Commons · current · arcturus-miniature-paints', 'a4ba5c0b-7718-4631-a83d-ae26f7cb1a2e'),
    ('citadel', 'contrast', 'Akhelian Green', null, 'speedpaint', '#01899F', 'Paint Commons · current · arcturus-miniature-paints', 'c92de2df-0976-413f-8723-1226bf2f5bbd'),
    ('citadel', 'contrast', 'Apothecary White', null, 'speedpaint', '#CED0CB', 'Paint Commons · current · warhammer-colour-chart-2026', '50293034-056a-4501-b58f-8777a13546fd'),
    ('citadel', 'contrast', 'Asurmen Blue', null, 'speedpaint', '#006AA4', 'Paint Commons · current · warhammer-colour-chart-2026', '64c0b830-39e7-406b-8f82-a0de3c607ab3'),
    ('citadel', 'contrast', 'Baal Red', null, 'speedpaint', '#CD2D37', 'Paint Commons · current · warhammer-colour-chart-2026', '2d2eda20-37fa-4a22-8fee-3c06c0de1ec5'),
    ('citadel', 'contrast', 'Bad Moon Yellow', null, 'acrylic', '#F5D623', 'Paint Commons · current · warhammer-colour-chart-2026', '41752819-c390-4e76-baac-20dd8d6f0d30'),
    ('citadel', 'contrast', 'Basilicanum Grey', null, 'speedpaint', '#8F8677', 'Paint Commons · current · arcturus-miniature-paints', 'a5c1bbf0-e66d-40fe-9da9-0d0ae208cf65'),
    ('citadel', 'contrast', 'Black Legion', null, 'speedpaint', '#2B292C', 'Paint Commons · current · warhammer-colour-chart-2026', '53e59ab6-1dcd-4f0f-82f9-ccf527dc9974'),
    ('citadel', 'contrast', 'Black Templar', null, 'speedpaint', '#5A6868', 'Paint Commons · current · arcturus-miniature-paints', 'a851a537-e0a1-40ed-b639-c4d19ef00c3a'),
    ('citadel', 'contrast', 'Blood Angels Red', null, 'speedpaint', '#D7422E', 'Paint Commons · current · arcturus-miniature-paints', '51d71be7-3d82-4ae6-9803-29910a311bb8'),
    ('citadel', 'contrast', 'Briar Queen Chill', null, 'speedpaint', '#9CC1B9', 'Paint Commons · current · warhammer-colour-chart-2026', '0f5f68d6-713d-471c-908e-0647294c7479'),
    ('citadel', 'contrast', 'Celestium Blue', null, 'speedpaint', '#2A3E8B', 'Paint Commons · current · warhammer-colour-chart-2026', '03acfae6-66ed-4cfa-8004-f33d10be7afd'),
    ('citadel', 'contrast', 'Creed Camo', null, 'speedpaint', '#B7CE9A', 'Paint Commons · current · arcturus-miniature-paints', '83675e0d-51cf-4a76-bd7a-9f8e71fcc701'),
    ('citadel', 'contrast', 'Cygor Brown', null, 'speedpaint', '#6F472E', 'Paint Commons · current · arcturus-miniature-paints', 'bd24a3b2-3541-4451-b16e-20f345f2a8c5'),
    ('citadel', 'contrast', 'Dark Angels Green', null, 'speedpaint', '#266145', 'Paint Commons · current · arcturus-miniature-paints', '3834ca1d-213d-4b21-9d30-0f3fc3640d8a'),
    ('citadel', 'contrast', 'Darkoath Flesh', null, 'speedpaint', '#DBAD8C', 'Paint Commons · current · arcturus-miniature-paints', '8a9f7027-5219-4d59-ad46-85637f6d1cc3'),
    ('citadel', 'contrast', 'Doomfire Magenta', null, 'speedpaint', '#E61072', 'Paint Commons · current · warhammer-colour-chart-2026', 'c1934772-fa82-4401-b7e7-e4ea6c723684'),
    ('citadel', 'contrast', 'Dreadful Visage', null, 'speedpaint', '#CFCBCC', 'Paint Commons · current · warhammer-colour-chart-2026', 'c8b2aad1-84ad-4043-9518-a7ee7de38e8b'),
    ('citadel', 'contrast', 'Flesh Tearers Red', null, 'speedpaint', '#931B24', 'Paint Commons · current · arcturus-miniature-paints', '48700520-39b5-4ff6-b847-2495a8cffa6d'),
    ('citadel', 'contrast', 'Frostheart', null, 'speedpaint', '#0087B9', 'Paint Commons · current · warhammer-colour-chart-2026', '6cb66e58-49f2-49e1-bad3-5024ff8ea5e6'),
    ('citadel', 'contrast', 'Fyreslayer Flesh', null, 'speedpaint', '#E1BB9E', 'Paint Commons · current · arcturus-miniature-paints', '21f85083-2fb5-4b4d-9ba0-8ba2eca5280e'),
    ('citadel', 'contrast', 'Garaghak''s Sewer', null, 'speedpaint', '#573921', 'Paint Commons · current · warhammer-colour-chart-2026', 'ca8d5953-189c-46d9-ba35-f4d711111d57'),
    ('citadel', 'contrast', 'Gore-Grunta Fur', null, 'speedpaint', '#C36D30', 'Paint Commons · current · arcturus-miniature-paints', '0cb41798-2835-499d-b437-d32887899041')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('citadel', 'contrast', 'Gryph-Charger Grey', null, 'speedpaint', '#A1B1A7', 'Paint Commons · current · arcturus-miniature-paints', '9e1cab34-ca54-4338-8151-7e12563c07be'),
    ('citadel', 'contrast', 'Gryph-Hound Orange', null, 'speedpaint', '#E06230', 'Paint Commons · current · arcturus-miniature-paints', 'c8524bfe-fdb7-4b3c-9ed6-e6b62011d1e0'),
    ('citadel', 'contrast', 'Guilliman Flesh', null, 'speedpaint', '#E1B693', 'Paint Commons · current · arcturus-miniature-paints', '3c1bffd7-4e73-4063-af17-37837868889a'),
    ('citadel', 'contrast', 'Gutrippa Flesh', null, 'speedpaint', '#C7CE81', 'Paint Commons · current · warhammer-colour-chart-2026', 'a6b75d97-ce2a-4289-a91f-6628b39800b5'),
    ('citadel', 'contrast', 'Hexwraith Flame', null, 'speedpaint', '#9BD19F', 'Paint Commons · current · warhammer-colour-chart-2026', '8f1cb0b1-f74b-464c-b81b-e7f78a5f8c28'),
    ('citadel', 'contrast', 'Imperial Fist', null, 'speedpaint', '#FFE401', 'Paint Commons · current · warhammer-colour-chart-2026', '540f0095-6519-456b-b60a-9c2581077024'),
    ('citadel', 'contrast', 'Ironjawz Yellow', null, 'speedpaint', '#E3C322', 'Paint Commons · current · warhammer-colour-chart-2026', '95df0eb5-1abc-43ca-b8c6-0080d474d58f'),
    ('citadel', 'contrast', 'Iyanden Yellow', null, 'speedpaint', '#EEC43C', 'Paint Commons · current · arcturus-miniature-paints', '80371480-71fb-46c9-a649-dabb36804708'),
    ('citadel', 'contrast', 'Karandras Green', null, 'speedpaint', '#24B34A', 'Paint Commons · current · warhammer-colour-chart-2026', 'af4128cd-3780-4d21-80de-da46616650c2'),
    ('citadel', 'contrast', 'Kroxigor Scales', null, 'speedpaint', '#00AAA7', 'Paint Commons · current · warhammer-colour-chart-2026', '64c0db08-87c7-4048-a0da-51e68b1ab3e7'),
    ('citadel', 'contrast', 'Leviadon Blue', null, 'speedpaint', '#3C5A76', 'Paint Commons · current · arcturus-miniature-paints', 'd1b09df4-6feb-4f63-aa76-c87af0fe38a5'),
    ('citadel', 'contrast', 'Leviathan Purple', null, 'speedpaint', '#3C1F57', 'Paint Commons · current · warhammer-colour-chart-2026', '22f9b5de-b804-4dee-9ea9-43a61030d232'),
    ('citadel', 'contrast', 'Luxion Purple', null, 'speedpaint', '#603E92', 'Paint Commons · current · warhammer-colour-chart-2026', '1f509070-e7df-4fc1-ad78-5fadacc1e155'),
    ('citadel', 'contrast', 'Magmadroth Flame', null, 'speedpaint', '#EB512D', 'Paint Commons · current · warhammer-colour-chart-2026', '34782d80-8ed3-48d1-879c-a516a0b6051d'),
    ('citadel', 'contrast', 'Magos Purple', null, 'speedpaint', '#B47499', 'Paint Commons · current · arcturus-miniature-paints', 'b945bd92-bef5-4b9a-8cf6-cd9a1061bc44'),
    ('citadel', 'contrast', 'Mantis Warriors Green', null, 'speedpaint', '#A2A425', 'Paint Commons · current · warhammer-colour-chart-2026', '290ce66c-75ee-44d2-8db1-fbbeeaaded60'),
    ('citadel', 'contrast', 'Militarum Green', null, 'speedpaint', '#938F4F', 'Paint Commons · current · arcturus-miniature-paints', '7a08f717-0edb-4a2d-b022-97ac21b2f7e1'),
    ('citadel', 'contrast', 'Nazdreg Yellow', null, 'speedpaint', '#EAB243', 'Paint Commons · current · arcturus-miniature-paints', '507b1c01-4db8-47bf-b5ce-30d6e0ac38c6'),
    ('citadel', 'contrast', 'Nighthaunt Gloom', null, 'speedpaint', '#56808C', 'Paint Commons · current · warhammer-colour-chart-2026', 'cc955b13-decd-4fc5-94e6-7a8240786707'),
    ('citadel', 'contrast', 'Ork Flesh', null, 'speedpaint', '#258A46', 'Paint Commons · current · arcturus-miniature-paints', '822cb6b9-a800-4c6f-9cae-1177b9b13843'),
    ('citadel', 'contrast', 'Plaguebearer Flesh', null, 'speedpaint', '#D9CF87', 'Paint Commons · current · arcturus-miniature-paints', 'ef393299-ce36-4513-8ecb-650e28f3268d'),
    ('citadel', 'contrast', 'Pylar Glacier', null, 'speedpaint', '#C6D4D4', 'Paint Commons · current · warhammer-colour-chart-2026', '2ee9b639-6fdd-4403-ba9e-8d48d18c5abb'),
    ('citadel', 'contrast', 'Ratling Grime', null, 'speedpaint', '#867559', 'Paint Commons · current · warhammer-colour-chart-2026', 'b4ba2b33-a09c-4428-8d04-c847aef31b14'),
    ('citadel', 'contrast', 'Shyish Purple', null, 'speedpaint', '#544059', 'Paint Commons · current · arcturus-miniature-paints', '2056b9e4-0221-41c9-904a-b54a705c6eb9'),
    ('citadel', 'contrast', 'Sigvald Burgundy', null, 'speedpaint', '#6E2753', 'Paint Commons · current · warhammer-colour-chart-2026', '019e23d4-97ad-4e03-9d78-f86ebffa96b9'),
    ('citadel', 'contrast', 'Skeleton Horde', null, 'speedpaint', '#C0A576', 'Paint Commons · current · warhammer-colour-chart-2026', '6913202d-f182-4ca5-ac5d-71cd1195914a'),
    ('citadel', 'contrast', 'Snakebite Leather', null, 'speedpaint', '#BA812A', 'Paint Commons · current · arcturus-miniature-paints', '661bc8c4-9963-407b-a088-d309e07b3bd2'),
    ('citadel', 'contrast', 'Space Wolves Grey', null, 'speedpaint', '#899CA0', 'Paint Commons · current · arcturus-miniature-paints', '4cf0ea28-112e-4092-a1a4-4038146c8ac6'),
    ('citadel', 'contrast', 'Stormfiend', null, 'speedpaint', '#1B6A8B', 'Paint Commons · current · warhammer-colour-chart-2026', '4112b9d3-7bfa-4c21-9889-237c21d8b072'),
    ('citadel', 'contrast', 'Striking Scorpion Green', null, 'speedpaint', '#70BF52', 'Paint Commons · current · warhammer-colour-chart-2026', 'd049fd04-9370-422e-b971-c5273a5f9a0b'),
    ('citadel', 'contrast', 'Talassar Blue', null, 'speedpaint', '#0386B4', 'Paint Commons · current · arcturus-miniature-paints', '8566a6b5-8edc-40ba-9da3-2aaf5f336401'),
    ('citadel', 'contrast', 'Terradon Turquoise', null, 'speedpaint', '#008B86', 'Paint Commons · current · arcturus-miniature-paints', '47bcba52-38fc-478a-bb4a-7793d5f59b54'),
    ('citadel', 'contrast', 'Ultramarines Blue', null, 'speedpaint', '#365277', 'Paint Commons · current · arcturus-miniature-paints', 'cb02ac5f-1b7d-48c3-ad4d-9aed76aa86ce'),
    ('citadel', 'contrast', 'Volupus Pink', null, 'speedpaint', '#C34877', 'Paint Commons · current · arcturus-miniature-paints', 'c8b8fe7e-70c8-4d36-a589-58b2490be79a'),
    ('citadel', 'contrast', 'Warp Lightning', null, 'speedpaint', '#00934C', 'Paint Commons · current · arcturus-miniature-paints', 'c936b6a3-d581-4b9a-9cbc-422f29bb4530'),
    ('citadel', 'contrast', 'Wyldwood', null, 'speedpaint', '#5A4436', 'Paint Commons · current · arcturus-miniature-paints', 'a74b6fc7-d370-4ed9-a075-365b2d407f7a'),
    ('citadel', 'dry', 'Astorath Red', null, 'acrylic', '#AC312A', 'Paint Commons · current · warhammer-colour-chart-2026', 'd91fc437-eb11-4ddb-ab16-e49bfe226ec9'),
    ('citadel', 'dry', 'Changeling Pink', null, 'acrylic', '#F3ABCA', 'Paint Commons · current · miniature-paints', '5558216a-a9e4-4933-afd3-c0dec028f982'),
    ('citadel', 'dry', 'Chronus Blue', null, 'acrylic', '#4B90CF', 'Paint Commons · current · miniature-paints', '4a1a48dd-d6ff-4d30-b5ca-2de77cfbc91f'),
    ('citadel', 'dry', 'Dawnstone', null, 'acrylic', '#6F746D', 'Paint Commons · current · warhammer-colour-chart-2026', '3f5cae87-8cea-4fca-bee6-813d486b522a'),
    ('citadel', 'dry', 'Eldar Flesh', null, 'acrylic', '#EBBE83', 'Paint Commons · current · warhammer-colour-chart-2026', '56fc6128-e2e2-441f-baea-69d8d60eb64b'),
    ('citadel', 'dry', 'Etherium Blue', null, 'acrylic', '#A2B8CF', 'Paint Commons · current · warhammer-colour-chart-2026', '6afdfa9f-c0c1-4ee2-b328-a36ce90c9d03'),
    ('citadel', 'dry', 'Golden Griffon', null, 'metallic', '#C4B28E', 'Paint Commons · current · warhammer-colour-chart-2026', 'b0b4db93-ce67-40b2-93a3-d6d0b3e18afb'),
    ('citadel', 'dry', 'Golgfag Brown', null, 'acrylic', '#935232', 'Paint Commons · current · warhammer-colour-chart-2026', '7cc08687-ed19-4b96-8f90-9bb7e2d3a339'),
    ('citadel', 'dry', 'Hellion Green', null, 'acrylic', '#7FC1A5', 'Paint Commons · current · miniature-paints', '5d8c590a-a60b-4ed3-be26-403a1e2e5f0a'),
    ('citadel', 'dry', 'Hexos Palesun', null, 'acrylic', '#FFF35F', 'Paint Commons · current · warhammer-colour-chart-2026', '9abf2bf2-9827-47ec-8da8-87870093a11e'),
    ('citadel', 'dry', 'Hoeth Blue', null, 'acrylic', '#4E7DB1', 'Paint Commons · current · warhammer-colour-chart-2026', 'dd2edb0e-c349-4bdf-9b46-76c658e38c2e'),
    ('citadel', 'dry', 'Imrik Blue', null, 'acrylic', '#1090C1', 'Paint Commons · current · warhammer-colour-chart-2026', 'a66c9dcc-e2d0-4868-893a-21eb61d0af56'),
    ('citadel', 'dry', 'Kindleflame', null, 'acrylic', '#F69C82', 'Paint Commons · current · miniature-paints', '42d71387-c0af-4b36-b708-5e9e8c5d2c68'),
    ('citadel', 'dry', 'Longbeard Grey', null, 'acrylic', '#DFDECA', 'Paint Commons · current · warhammer-colour-chart-2026', '1b9df78a-c72b-4dc0-9b2d-cc8a0425128d'),
    ('citadel', 'dry', 'Lucius Lilac', null, 'acrylic', '#B69FCD', 'Paint Commons · current · warhammer-colour-chart-2026', '375b46f6-2c45-444c-be1d-9a8febd20298'),
    ('citadel', 'dry', 'Necron Compound', null, 'metallic', '#C2C9CC', 'Paint Commons · current · warhammer-colour-chart-2026', '7de36e02-2b64-487d-831f-0f72732ad4bb'),
    ('citadel', 'dry', 'Niblet Green', null, 'acrylic', '#488E36', 'Paint Commons · current · warhammer-colour-chart-2026', '0a614674-9a68-494e-b652-71d7b50b4465'),
    ('citadel', 'dry', 'Nurgling Green', null, 'acrylic', '#849B63', 'Paint Commons · current · warhammer-colour-chart-2026', '58d5cde4-ed0f-4fbd-94c8-1b507dde8155'),
    ('citadel', 'dry', 'Praxeti White', null, 'acrylic', '#FFFFFF', 'Paint Commons · current · miniature-paints', 'f5114c96-d9e0-4e1f-8b19-fbcfd71bed99'),
    ('citadel', 'dry', 'Ryza Rust', null, 'acrylic', '#F36E2D', 'Paint Commons · current · warhammer-colour-chart-2026', 'd996282c-baba-4d98-a982-04d2efaed969'),
    ('citadel', 'dry', 'Sigmarite', null, 'metallic', '#D6AC57', 'Paint Commons · current · miniature-paints', '6356a098-efce-4f52-93c1-6cde4f916cbd'),
    ('citadel', 'dry', 'Skink Blue', null, 'acrylic', '#59BFCD', 'Paint Commons · current · warhammer-colour-chart-2026', '5886159a-e56b-4fa8-a300-5fac80a4b3bd'),
    ('citadel', 'dry', 'Slaanesh Grey', null, 'acrylic', '#8B8893', 'Paint Commons · current · miniature-paints', '8b7ece60-03eb-4ed7-a742-1686759154d5'),
    ('citadel', 'dry', 'Stormfang', null, 'acrylic', '#6084A8', 'Paint Commons · current · warhammer-colour-chart-2026', 'aeb89b2f-6c34-4e2e-9b40-e5e98d45dace'),
    ('citadel', 'dry', 'Sylvaneth Bark', null, 'acrylic', '#524B3B', 'Paint Commons · current · warhammer-colour-chart-2026', 'a02c84cf-c163-4c6d-9b81-8c333ddc48e6'),
    ('citadel', 'dry', 'Terminatus Stone', null, 'acrylic', '#CABAA1', 'Paint Commons · current · warhammer-colour-chart-2026', 'b4a68918-397c-4828-8962-afa8bf72cf13'),
    ('citadel', 'dry', 'Thunderhawk Blue', null, 'acrylic', '#396A70', 'Paint Commons · current · miniature-paints', '4ef09df4-d707-434a-9c04-3c4ec60c3029'),
    ('citadel', 'dry', 'Tyrant Skull', null, 'acrylic', '#CDC586', 'Paint Commons · current · warhammer-colour-chart-2026', '95cfcbb6-3609-4fa0-93d2-74d29dd1682c'),
    ('citadel', 'dry', 'Underhive Ash', null, 'acrylic', '#BFBD80', 'Paint Commons · current · warhammer-colour-chart-2026', '70f2e136-1b51-472f-b4c8-494d3042f8a5'),
    ('citadel', 'dry', 'Verminlord Hide', null, 'acrylic', '#7E3331', 'Paint Commons · current · miniature-paints', '1d3528ad-94b5-4092-9ff1-2bab57af7bb2'),
    ('citadel', 'dry', 'Wrack White', null, 'acrylic', '#D7D3D2', 'Paint Commons · current · warhammer-colour-chart-2026', '10c1fcf2-ac57-4305-96e9-e953b2078d96'),
    ('citadel', 'glaze', 'Bloodletter', null, 'wash', '#F37355', 'Paint Commons · current · miniature-paints', '6ad9a5b6-b5b0-4183-a9e0-1d498c9c6cf8'),
    ('citadel', 'glaze', 'Guilliman Blue', null, 'wash', '#2F9AD6', 'Paint Commons · current · miniature-paints', '9788c0f7-4a8d-45e0-a2f1-e327e1789240'),
    ('citadel', 'glaze', 'Lamenters Yellow', null, 'wash', '#FFF56B', 'Paint Commons · current · miniature-paints', '477aa58d-7b63-4d26-8905-a1de0c86af09'),
    ('citadel', 'glaze', 'Waywatcher Green', null, 'wash', '#6DC066', 'Paint Commons · current · miniature-paints', '7cd887a7-7293-4803-a02c-b0592465dbc2'),
    ('citadel', 'layer', 'Administratum Grey', null, 'acrylic', '#93979A', 'Paint Commons · current · warhammer-colour-chart-2026', '129dfd96-70a2-42b6-bb83-a665b13ee09b'),
    ('citadel', 'layer', 'Ahriman Blue', null, 'acrylic', '#007886', 'Paint Commons · current · warhammer-colour-chart-2026', 'de471342-983b-46cf-9941-0d3e7b393c07'),
    ('citadel', 'layer', 'Alaitoc Blue', null, 'acrylic', '#2E679E', 'Paint Commons · current · warhammer-colour-chart-2026', '315dc490-0ea8-4275-854f-c5898c210421'),
    ('citadel', 'layer', 'Altdorf Guard Blue', null, 'acrylic', '#1B5086', 'Paint Commons · current · warhammer-colour-chart-2026', '6ea373fe-e9c5-4d86-9c2a-a2b8a20fefb5'),
    ('citadel', 'layer', 'Auric Armour Gold', null, 'metallic', '#E3BA86', 'Paint Commons · current · warhammer-colour-chart-2026', '8155c3c9-2f83-498a-944d-f958cbdb59f6'),
    ('citadel', 'layer', 'Baharroth Blue', null, 'acrylic', '#00B6B9', 'Paint Commons · current · warhammer-colour-chart-2026', '3638956a-9d4e-4c5b-98d8-41cf8b73fbfe'),
    ('citadel', 'layer', 'Balor Brown', null, 'acrylic', '#9E722B', 'Paint Commons · current · warhammer-colour-chart-2026', 'f195cff3-e286-4c2b-8214-48cc9b2440c8'),
    ('citadel', 'layer', 'Baneblade Brown', null, 'acrylic', '#756858', 'Paint Commons · current · warhammer-colour-chart-2026', '51390ba3-207a-400a-b80f-1f2e66472016'),
    ('citadel', 'layer', 'Bestigor Flesh', null, 'acrylic', '#F9A976', 'Paint Commons · current · warhammer-colour-chart-2026', 'f47498c7-5ec2-474a-8e6a-ad09a5ce3b97')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('citadel', 'layer', 'Bloodreaver Flesh', null, 'acrylic', '#4E2627', 'Paint Commons · current · warhammer-colour-chart-2026', 'b29153cf-c1b5-4205-9aad-73dded31def3'),
    ('citadel', 'layer', 'Blue Horror', null, 'acrylic', '#AACDE0', 'Paint Commons · current · warhammer-colour-chart-2026', 'a9f2832e-7bc7-4866-903a-cfbb8fd3c7fa'),
    ('citadel', 'layer', 'Brass Scorpion', null, 'metallic', '#BA8D6C', 'Paint Commons · current · warhammer-colour-chart-2026', '9711f997-2abd-43ab-bf2d-3776ec4a5af2'),
    ('citadel', 'layer', 'Cadian Fleshtone', null, 'acrylic', '#CA8F71', 'Paint Commons · current · warhammer-colour-chart-2026', 'fdfe38f4-343d-4487-beab-a7d2df050900'),
    ('citadel', 'layer', 'Calgar Blue', null, 'acrylic', '#4779AA', 'Paint Commons · current · warhammer-colour-chart-2026', '54ebbc1a-cad9-4d52-857a-a0f7ffb37745'),
    ('citadel', 'layer', 'Canoptek Alloy', null, 'metallic', '#C3B8B2', 'Paint Commons · current · warhammer-colour-chart-2026', '2a20db86-8408-4481-b381-4da6049e8e89'),
    ('citadel', 'layer', 'Castellax Bronze', null, 'metallic', '#846758', 'Paint Commons · current · warhammer-colour-chart-2026', '27a57a6f-7be2-4652-ab63-7410fa388e16'),
    ('citadel', 'layer', 'Dark Reaper', null, 'acrylic', '#35484F', 'Paint Commons · current · warhammer-colour-chart-2026', '0148bcae-ecfa-4d76-8321-5d6e9c62626d'),
    ('citadel', 'layer', 'Dawnstone', null, 'acrylic', '#717574', 'Paint Commons · current · warhammer-colour-chart-2026', 'e8a8517d-b1ee-495c-9f16-4ab7676a847c'),
    ('citadel', 'layer', 'Deathclaw Brown', null, 'acrylic', '#A86838', 'Paint Commons · current · warhammer-colour-chart-2026', '6aefef1d-526d-4ceb-ae97-0fe5d577a0ba'),
    ('citadel', 'layer', 'Dechala Lilac', null, 'acrylic', '#A492C6', 'Paint Commons · current · warhammer-colour-chart-2026', '7e179751-1c26-4077-a853-623f4207d56a'),
    ('citadel', 'layer', 'Deepkin Flesh', null, 'acrylic', '#CDD0C7', 'Paint Commons · current · warhammer-colour-chart-2026', 'f2b73610-f4fc-4461-8149-6a3ca1c9d17c'),
    ('citadel', 'layer', 'Doombull Brown', null, 'acrylic', '#5F2519', 'Paint Commons · current · warhammer-colour-chart-2026', '1747ff0a-b6f3-4ca8-b113-4a26443d30b0'),
    ('citadel', 'layer', 'Dorn Yellow', null, 'acrylic', '#F7DF7B', 'Paint Commons · current · warhammer-colour-chart-2026', 'aa949afe-798d-421a-9e1d-46b7f8a7c977'),
    ('citadel', 'layer', 'Elysian Green', null, 'acrylic', '#707138', 'Paint Commons · current · warhammer-colour-chart-2026', '237c2679-5eac-4e07-b49a-18db694c42a3'),
    ('citadel', 'layer', 'Emperor''s Children', null, 'acrylic', '#D76998', 'Paint Commons · current · warhammer-colour-chart-2026', '579cc826-8cda-4093-8abc-cddc0bf57357'),
    ('citadel', 'layer', 'Eshin Grey', null, 'acrylic', '#3A4149', 'Paint Commons · current · warhammer-colour-chart-2026', 'faee64f4-f801-4760-b077-b56d10445d11'),
    ('citadel', 'layer', 'Evil Sunz Scarlet', null, 'acrylic', '#C12529', 'Paint Commons · current · warhammer-colour-chart-2026', 'f4dc0ef1-f058-4116-b5b8-2b2f7e565ee9'),
    ('citadel', 'layer', 'Fenrisian Grey', null, 'acrylic', '#7CA4BE', 'Paint Commons · current · warhammer-colour-chart-2026', '2b124127-7d0d-4f0c-ba0d-526e2631b219'),
    ('citadel', 'layer', 'Fire Dragon Bright', null, 'acrylic', '#F88840', 'Paint Commons · current · warhammer-colour-chart-2026', 'faa53fa1-327e-4bb2-b9bd-81a31dcf1441'),
    ('citadel', 'layer', 'Flash Gitz Yellow', null, 'acrylic', '#FBB12E', 'Paint Commons · current · warhammer-colour-chart-2026', '4c07f1ab-e4ea-4378-977b-d5134e6d9f45'),
    ('citadel', 'layer', 'Flayed One Flesh', null, 'acrylic', '#D5BC93', 'Paint Commons · current · warhammer-colour-chart-2026', '002e07ba-4127-4188-a988-7f066d48d199'),
    ('citadel', 'layer', 'Fulgrim Pink', null, 'acrylic', '#EAB5D3', 'Paint Commons · current · warhammer-colour-chart-2026', '6d6248c2-b4c8-478b-a287-d32b0f9cbaaa'),
    ('citadel', 'layer', 'Fulgurite Copper', null, 'metallic', '#E2BA90', 'Paint Commons · current · warhammer-colour-chart-2026', 'f3fbce2d-c92b-4cb2-b945-7227000a8056'),
    ('citadel', 'layer', 'Gauss Blaster Green', null, 'acrylic', '#89D0C0', 'Paint Commons · current · warhammer-colour-chart-2026', '8c2b280e-9530-48f6-9947-6bfd9926b34c'),
    ('citadel', 'layer', 'Gehenna''s Gold', null, 'metallic', '#D69E76', 'Paint Commons · current · warhammer-colour-chart-2026', 'c3aea184-414c-41a4-b2e3-40f52bbb6a1f'),
    ('citadel', 'layer', 'Genestealer Purple', null, 'acrylic', '#8157A3', 'Paint Commons · current · warhammer-colour-chart-2026', '7284aa5e-6f14-43b6-aecf-6d0b0a7351bd'),
    ('citadel', 'layer', 'Gorthor Brown', null, 'acrylic', '#725B55', 'Paint Commons · current · warhammer-colour-chart-2026', '0ea7d6f3-45df-4710-99a7-a00bffd25b26'),
    ('citadel', 'layer', 'Hashut Copper', null, 'metallic', '#C39B7E', 'Paint Commons · current · warhammer-colour-chart-2026', '12220e5f-196b-4dc9-9cac-e3a1513af75c'),
    ('citadel', 'layer', 'Hoeth Blue', null, 'acrylic', '#4784BA', 'Paint Commons · current · warhammer-colour-chart-2026', 'b898a1a0-933d-4eba-99c5-82e51283e770'),
    ('citadel', 'layer', 'Ironbreaker', null, 'metallic', '#BCBBB7', 'Paint Commons · current · warhammer-colour-chart-2026', '0353c607-4e4a-4992-b5f1-7e55f02da64a'),
    ('citadel', 'layer', 'Kabalite Green', null, 'acrylic', '#086258', 'Paint Commons · current · warhammer-colour-chart-2026', '07136378-a8ff-4222-aa2c-957294002c0a'),
    ('citadel', 'layer', 'Kakophoni Purple', null, 'acrylic', '#A871A8', 'Paint Commons · current · warhammer-colour-chart-2026', 'e67377f6-79c4-49d2-bdb0-33d97e3b2e84'),
    ('citadel', 'layer', 'Karak Stone', null, 'acrylic', '#9A8C72', 'Paint Commons · current · warhammer-colour-chart-2026', 'f249937d-86bb-4326-9f8e-b89dee7144ea'),
    ('citadel', 'layer', 'Kislev Flesh', null, 'acrylic', '#E6A98C', 'Paint Commons · current · warhammer-colour-chart-2026', '954f3e5b-b0da-42c6-911f-df7f799e3557'),
    ('citadel', 'layer', 'Knight-Questor Flesh', null, 'acrylic', '#83574C', 'Paint Commons · current · warhammer-colour-chart-2026', '0ddff260-71e9-46c2-b22a-e9d2974b6e82'),
    ('citadel', 'layer', 'Krieg Khaki', null, 'acrylic', '#BFBD80', 'Paint Commons · current · warhammer-colour-chart-2026', '7b3b68cb-2106-4289-ad68-560dbaa3946a'),
    ('citadel', 'layer', 'Liberator Gold', null, 'metallic', '#DBC39F', 'Paint Commons · current · warhammer-colour-chart-2026', '5eaf5c14-abd6-4e59-ad12-9e67b1eb9ce8'),
    ('citadel', 'layer', 'Loren Forest', null, 'acrylic', '#556B54', 'Paint Commons · current · warhammer-colour-chart-2026', '0d003e1c-016f-4876-8b6a-f8e5abe39530'),
    ('citadel', 'layer', 'Lothern Blue', null, 'acrylic', '#37A2CE', 'Paint Commons · current · warhammer-colour-chart-2026', 'ca4f91c9-5b68-4e84-8f66-93debaa80ece'),
    ('citadel', 'layer', 'Lugganath Orange', null, 'acrylic', '#F78F6A', 'Paint Commons · current · warhammer-colour-chart-2026', '0a21ac98-cfdf-4b6e-b654-fb5d800f2522'),
    ('citadel', 'layer', 'Moot Green', null, 'acrylic', '#599938', 'Paint Commons · current · warhammer-colour-chart-2026', 'ccd0d9d3-b4d5-4dec-9174-1b67fd05b786'),
    ('citadel', 'layer', 'Nurgling Green', null, 'acrylic', '#879476', 'Paint Commons · current · warhammer-colour-chart-2026', '730018b9-0f4c-4f7b-a695-675940f62732'),
    ('citadel', 'layer', 'Ogryn Camo', null, 'acrylic', '#AAA472', 'Paint Commons · current · warhammer-colour-chart-2026', 'ef97bd44-cd50-47df-95d0-c0e342bfcffb'),
    ('citadel', 'layer', 'Pallid Wych Flesh', null, 'acrylic', '#DDD9D6', 'Paint Commons · current · warhammer-colour-chart-2026', '479ff86c-48dc-46f5-9fae-4c15a9fa8798'),
    ('citadel', 'layer', 'Phalanx Yellow', null, 'acrylic', '#FCD52F', 'Paint Commons · current · warhammer-colour-chart-2026', 'e33d61b2-da24-42ed-8e4c-fcefba39ca9a'),
    ('citadel', 'layer', 'Pink Horror', null, 'acrylic', '#C44B5A', 'Paint Commons · current · warhammer-colour-chart-2026', 'ab853200-b24c-478a-a374-65434443d668'),
    ('citadel', 'layer', 'Runefang Steel', null, 'metallic', '#D8D8DA', 'Paint Commons · current · warhammer-colour-chart-2026', 'c6e97a64-e326-4564-8033-92721a40616a'),
    ('citadel', 'layer', 'Russ Grey', null, 'acrylic', '#6485A8', 'Paint Commons · current · warhammer-colour-chart-2026', 'ba7ae050-730b-4372-bdb4-f2ce4b429e4b'),
    ('citadel', 'layer', 'Screaming Skull', null, 'acrylic', '#E2D2B8', 'Paint Commons · current · warhammer-colour-chart-2026', '61352c9c-0d55-4554-987f-90eddf0f8690'),
    ('citadel', 'layer', 'Skarsnik Green', null, 'acrylic', '#688D57', 'Paint Commons · current · warhammer-colour-chart-2026', '38298c2d-f8d5-4c37-9ae3-a6d4eb275eb0'),
    ('citadel', 'layer', 'Skavenblight Dinge', null, 'acrylic', '#3D4B4C', 'Paint Commons · current · warhammer-colour-chart-2026', 'dd44fca5-1ccd-4ed5-85ec-771ce23c5a20'),
    ('citadel', 'layer', 'Skrag Brown', null, 'acrylic', '#A15428', 'Paint Commons · current · warhammer-colour-chart-2026', '158b4bbb-9926-4f1d-9cc2-d57d9a28ec9b'),
    ('citadel', 'layer', 'Skullcrusher Brass', null, 'metallic', '#D8B07B', 'Paint Commons · current · warhammer-colour-chart-2026', '0feffb30-8cc9-4689-b3fc-2d9c0f61914d'),
    ('citadel', 'layer', 'Slaanesh Grey', null, 'acrylic', '#8F839B', 'Paint Commons · current · warhammer-colour-chart-2026', '0b89f3c7-72e0-4644-986b-cae044721602'),
    ('citadel', 'layer', 'Sons of Horus Green', null, 'acrylic', '#315E5B', 'Paint Commons · current · warhammer-colour-chart-2026', '8a4ed080-69eb-4ef3-bbb5-6bbabc13e1d6'),
    ('citadel', 'layer', 'Sotek Green', null, 'acrylic', '#006873', 'Paint Commons · current · warhammer-colour-chart-2026', 'f5e76b91-81ca-41ab-95e1-459478963ded'),
    ('citadel', 'layer', 'Squig Orange', null, 'acrylic', '#C55A50', 'Paint Commons · current · warhammer-colour-chart-2026', '6499108c-d069-4c94-a8f0-7744cddf1e2a'),
    ('citadel', 'layer', 'Stormhost Silver', null, 'metallic', '#E6E6EA', 'Paint Commons · current · warhammer-colour-chart-2026', '98f552a6-83f1-4c1b-b2a1-82ff6947b18c'),
    ('citadel', 'layer', 'Stormvermin Fur', null, 'acrylic', '#555650', 'Paint Commons · current · warhammer-colour-chart-2026', '94f173e9-fdb3-45dd-8dfb-23cc8683a943'),
    ('citadel', 'layer', 'Straken Green', null, 'acrylic', '#7C8B6E', 'Paint Commons · current · warhammer-colour-chart-2026', 'afe05686-adbf-42ba-b5a8-35d5106cc71a'),
    ('citadel', 'layer', 'Sybarite Green', null, 'acrylic', '#21A784', 'Paint Commons · current · warhammer-colour-chart-2026', 'd9ff1e21-cf2f-4884-9ac2-389c1458f4a8'),
    ('citadel', 'layer', 'Sycorax Bronze', null, 'metallic', '#CEB4A0', 'Paint Commons · current · warhammer-colour-chart-2026', 'b3af0863-7b37-4f18-9670-74027056a30a'),
    ('citadel', 'layer', 'Tallarn Sand', null, 'acrylic', '#BB9662', 'Paint Commons · current · warhammer-colour-chart-2026', '00f8b63e-ae77-4365-9863-c737fd8a1f33'),
    ('citadel', 'layer', 'Tau Light Ochre', null, 'acrylic', '#E69448', 'Paint Commons · current · warhammer-colour-chart-2026', '06b065a3-9620-4a32-bee7-f77de571e70b'),
    ('citadel', 'layer', 'Teclis Blue', null, 'acrylic', '#006EAD', 'Paint Commons · current · warhammer-colour-chart-2026', 'b32eb7fc-a5e2-45ff-af5f-6729481b5d85'),
    ('citadel', 'layer', 'Temple Guard Blue', null, 'acrylic', '#008E9C', 'Paint Commons · current · warhammer-colour-chart-2026', '7caee8ef-3dbf-41a9-bdf5-9f65cec3c349'),
    ('citadel', 'layer', 'Thunderhawk Blue', null, 'acrylic', '#405B6C', 'Paint Commons · current · warhammer-colour-chart-2026', 'c58a7555-7dfe-46ca-98b0-42174e5bad78'),
    ('citadel', 'layer', 'Troll Slayer Orange', null, 'acrylic', '#F46E39', 'Paint Commons · current · warhammer-colour-chart-2026', 'a92da0f9-a7ab-4578-9178-3385451d2902'),
    ('citadel', 'layer', 'Tuskgor Fur', null, 'acrylic', '#973C37', 'Paint Commons · current · warhammer-colour-chart-2026', 'f885c489-19e4-4a92-a6ad-e3104ced7f8d'),
    ('citadel', 'layer', 'Ulthuan Grey', null, 'acrylic', '#C4C9C5', 'Paint Commons · current · warhammer-colour-chart-2026', 'dfd8907f-4533-495f-971b-c1741d9a8e39'),
    ('citadel', 'layer', 'Ungor Flesh', null, 'acrylic', '#D49663', 'Paint Commons · current · warhammer-colour-chart-2026', '5a106179-50bc-4c7f-aded-00f552f1f5c4'),
    ('citadel', 'layer', 'Ushabti Bone', null, 'acrylic', '#BFAB88', 'Paint Commons · current · warhammer-colour-chart-2026', '5b20d635-4028-4e6d-80c2-e72f22e95f3e'),
    ('citadel', 'layer', 'Vulkan Green', null, 'acrylic', '#3F5549', 'Paint Commons · current · warhammer-colour-chart-2026', '6e86285a-d0ec-4d4c-bcff-81cdc9820d08'),
    ('citadel', 'layer', 'Warboss Green', null, 'acrylic', '#42713D', 'Paint Commons · current · warhammer-colour-chart-2026', '87bc7aee-626d-4b7a-9ead-dfb411991fa4'),
    ('citadel', 'layer', 'Warpfiend Grey', null, 'acrylic', '#6A6786', 'Paint Commons · current · warhammer-colour-chart-2026', '8a262aa7-54e7-4576-b803-c0e55dfa7632'),
    ('citadel', 'layer', 'Warpstone Glow', null, 'acrylic', '#006930', 'Paint Commons · current · warhammer-colour-chart-2026', '9b519855-4964-44db-be47-2bce7fe6e973'),
    ('citadel', 'layer', 'Wazdakka Red', null, 'acrylic', '#A4183D', 'Paint Commons · current · warhammer-colour-chart-2026', 'afbad80a-6cdb-4ad6-8e7e-36f66e08c2ad'),
    ('citadel', 'layer', 'White Scar', null, 'acrylic', '#FFFFFF', 'Paint Commons · current · warhammer-colour-chart-2026', '456a650e-d46b-4a95-9909-5c71bc3620ab'),
    ('citadel', 'layer', 'Wild Rider Red', null, 'acrylic', '#DB4E3A', 'Paint Commons · current · warhammer-colour-chart-2026', '1a3a6707-e044-4a3b-81a4-dbcd053b3f93')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('citadel', 'layer', 'Word Bearers Red', null, 'acrylic', '#602227', 'Paint Commons · current · warhammer-colour-chart-2026', '6edc7d2b-eb57-4cf3-b286-01e785b32807'),
    ('citadel', 'layer', 'Xereus Purple', null, 'acrylic', '#3B2053', 'Paint Commons · current · warhammer-colour-chart-2026', '4fe35f5b-566c-4241-9aec-e4039a491284'),
    ('citadel', 'layer', 'Yriel Yellow', null, 'acrylic', '#F8C02F', 'Paint Commons · current · warhammer-colour-chart-2026', 'dbeecec8-1816-4629-b5d2-937b9502f824'),
    ('citadel', 'layer', 'Zamesi Desert', null, 'acrylic', '#AE7929', 'Paint Commons · current · warhammer-colour-chart-2026', '7179d22a-580a-468e-8e4d-99d9fb3336fc'),
    ('citadel', 'shade', 'Agrax Earthshade', null, 'wash', '#734F38', 'Paint Commons · current · warhammer-colour-chart-2026', 'a058c8b1-db68-42ac-a5fe-82b540c6a145'),
    ('citadel', 'shade', 'Agrax Earthshade Gloss', null, 'wash', '#B4AA9E', 'Paint Commons · current · miniature-paints', '7df28a8e-0604-4009-a06b-7c1df149303e'),
    ('citadel', 'shade', 'Athonian Camoshade', null, 'wash', '#71632F', 'Paint Commons · current · warhammer-colour-chart-2026', '075235aa-778c-4277-9ce2-8d1850ecd60a'),
    ('citadel', 'shade', 'Berserker Bloodshade', null, 'wash', '#6A5753', 'Paint Commons · current · warhammer-colour-chart-2026', '48819490-ac72-4730-8c5d-2b8cad7716a0'),
    ('citadel', 'shade', 'Biel-Tan Green', null, 'wash', '#48984E', 'Paint Commons · current · warhammer-colour-chart-2026', 'ca87d0ad-5887-48c2-a38f-4071256adfb2'),
    ('citadel', 'shade', 'Carroburg Crimson', null, 'wash', '#884355', 'Paint Commons · current · warhammer-colour-chart-2026', '9ec00002-9e54-480c-9b81-b9023f045496'),
    ('citadel', 'shade', 'Casandora Yellow', null, 'wash', '#EBAA33', 'Paint Commons · current · warhammer-colour-chart-2026', '87631e48-7c5f-44f4-879a-db450f1bc807'),
    ('citadel', 'shade', 'Coelia Greenshade', null, 'wash', '#447878', 'Paint Commons · current · warhammer-colour-chart-2026', '589269ab-6d40-4766-835e-f055fdf108db'),
    ('citadel', 'shade', 'Cryptek Armourshade Gloss', null, 'wash', '#856A67', 'Paint Commons · current · miniature-paints', '1a3fad70-3c76-4563-93cb-28ef937dc4af'),
    ('citadel', 'shade', 'Drakenhof Nightshade', null, 'wash', '#41545B', 'Paint Commons · current · warhammer-colour-chart-2026', '5fbf105a-8a49-4f9b-a83f-180beeec784a'),
    ('citadel', 'shade', 'Druchii Violet', null, 'wash', '#7A4D8D', 'Paint Commons · current · warhammer-colour-chart-2026', '5f1624da-9dda-4e4f-9417-1564a6f079be'),
    ('citadel', 'shade', 'Fuegan Orange', null, 'wash', '#E48B5E', 'Paint Commons · current · arcturus-miniature-paints', 'dc844a84-0b53-4075-a299-052cb59db7fa'),
    ('citadel', 'shade', 'Kroak Green', null, 'wash', '#AFBE9A', 'Paint Commons · current · warhammer-colour-chart-2026', '8b435403-0a8d-4627-a146-b50c2d81fddc'),
    ('citadel', 'shade', 'Mortarion Grime', null, 'wash', '#BAA576', 'Paint Commons · current · warhammer-colour-chart-2026', '7f023567-3b3d-4d56-80ba-b19720f78a74'),
    ('citadel', 'shade', 'Nuln Oil', null, 'wash', '#5E554E', 'Paint Commons · current · warhammer-colour-chart-2026', '11402f4b-47e6-454f-9447-9b2d825bde2e'),
    ('citadel', 'shade', 'Nuln Oil Gloss', null, 'wash', '#B3AFAE', 'Paint Commons · current · miniature-paints', 'aa943853-bba5-459c-96a0-983ac3277754'),
    ('citadel', 'shade', 'Poxwalker', null, 'wash', '#4C7E69', 'Paint Commons · current · warhammer-colour-chart-2026', '16c4a5e1-b2d1-4ede-aea8-cfcc6f90ed0d'),
    ('citadel', 'shade', 'Reikland Fleshshade', null, 'wash', '#A66645', 'Paint Commons · current · warhammer-colour-chart-2026', '0f23fbeb-a6d6-4364-9ac5-07153ebbe68c'),
    ('citadel', 'shade', 'Reikland Fleshshade Gloss', null, 'wash', '#C2A896', 'Paint Commons · current · miniature-paints', '7e93b7f5-a9fe-41d0-bbb6-1392dfe8870c'),
    ('citadel', 'shade', 'Seraphim Sepia', null, 'wash', '#C58748', 'Paint Commons · current · warhammer-colour-chart-2026', 'e95f69a2-91ef-41a2-b51b-f8937796e748'),
    ('citadel', 'shade', 'Soulblight Grey', null, 'wash', '#8A8683', 'Paint Commons · current · warhammer-colour-chart-2026', '72259976-6007-46a5-ad78-119c7b8b5ef3'),
    ('citadel', 'shade', 'Targor Rageshade', null, 'wash', '#6B4D48', 'Paint Commons · current · warhammer-colour-chart-2026', '185483db-4631-4339-8a20-bb3e74cdb3c7'),
    ('citadel', 'shade', 'Tyran Blue', null, 'wash', '#436EB3', 'Paint Commons · current · warhammer-colour-chart-2026', 'f1fe8ff0-1888-4b99-9dfc-0059e80a0568'),
    ('citadel', 'spray', 'Chaos Black', null, 'acrylic', '#000000', 'Paint Commons · current · arcturus-miniature-paints', '1ad795ad-e383-42bf-9e18-c6a53c5f56a6'),
    ('citadel', 'spray', 'Corax White', null, 'acrylic', '#FFFFFF', 'Paint Commons · current · arcturus-miniature-paints', '37fbc6fe-b31b-4544-823c-373eba9dff63'),
    ('citadel', 'spray', 'Death Guard Green', null, 'acrylic', '#556229', 'Paint Commons · current · arcturus-miniature-paints', '53d3980c-5732-468d-9cc8-5cb37e0166f3'),
    ('citadel', 'spray', 'Grey Seer', null, 'acrylic', '#A2A5A7', 'Paint Commons · current · arcturus-miniature-paints', 'f2d45b38-6c66-4e8a-ba67-20269f432a77'),
    ('citadel', 'spray', 'Leadbelcher', null, 'acrylic', '#868686', 'Paint Commons · current · arcturus-miniature-paints', '164079fc-cc07-466a-87a4-4bc87f07a74d'),
    ('citadel', 'spray', 'Macragge Blue', null, 'acrylic', '#103E7C', 'Paint Commons · current · arcturus-miniature-paints', 'da0b1a31-7059-4d4b-8dcc-f97847bc140b'),
    ('citadel', 'spray', 'Mechanicus Standard Grey', null, 'acrylic', '#39484A', 'Paint Commons · current · arcturus-miniature-paints', '59aaa888-7b6f-409c-bf05-146c253fe46c'),
    ('citadel', 'spray', 'Mephiston Red', null, 'acrylic', '#960D0A', 'Paint Commons · current · arcturus-miniature-paints', '7b0cbb10-9e9f-48b3-87fa-f3acb4d21e71'),
    ('citadel', 'spray', 'Munitorum Varnish', null, 'acrylic', '#FAFAFA', 'Paint Commons · current · arcturus-miniature-paints', '1303fcc2-6359-456e-821c-e6715a8cb19f'),
    ('citadel', 'spray', 'Retributor Armour', null, 'acrylic', '#EDC06A', 'Paint Commons · current · arcturus-miniature-paints', 'e73d0f09-cbaf-4178-875a-c79cbd1fbc60'),
    ('citadel', 'spray', 'Wraithbone', null, 'acrylic', '#DBD1B2', 'Paint Commons · current · arcturus-miniature-paints', '616245dd-bf15-410a-aea4-ea29b68ef060'),
    ('citadel', 'spray', 'Zandri Dust', null, 'acrylic', '#988E56', 'Paint Commons · current · arcturus-miniature-paints', 'e6bc4bbf-6bf4-4ec8-b6ed-a0982f0a9143'),
    ('citadel', 'technical', '''Ardcoat', null, 'effect', '#FFFFFF', 'Paint Commons · current · warhammer-colour-chart-2026', '8e748d53-0bf5-451d-93fc-d941c44f1628'),
    ('citadel', 'technical', 'Agrellan Badland', null, 'effect', '#A8927B', 'Paint Commons · current · warhammer-colour-chart-2026', '037afda6-8792-4338-8f77-9425fb0e82fd'),
    ('citadel', 'technical', 'Agrellan Earth', null, 'effect', '#775C47', 'Paint Commons · current · warhammer-colour-chart-2026', '5a22149a-07dc-438f-a3bd-cea618df3098'),
    ('citadel', 'technical', 'Armageddon Dunes', null, 'effect', '#E8D36F', 'Paint Commons · current · miniature-paints', '9ab06331-ec7a-4002-a91f-6280d7b7a8da'),
    ('citadel', 'technical', 'Armageddon Dust', null, 'effect', '#93784D', 'Paint Commons · current · warhammer-colour-chart-2026', 'bc1311bb-6a1a-4aa9-91af-adf89bfa7f0f'),
    ('citadel', 'technical', 'Astrogranite', null, 'effect', '#45565B', 'Paint Commons · current · warhammer-colour-chart-2026', 'b9e23a3f-02d5-4c2e-9f71-a141b66ce8bf'),
    ('citadel', 'technical', 'Astrogranite Debris', null, 'effect', '#9D9D9D', 'Paint Commons · current · miniature-paints', 'f8bca9a5-3517-420f-b511-eb14aea46eb5'),
    ('citadel', 'technical', 'Blood for the Blood God', null, 'acrylic', '#8D1A1F', 'Paint Commons · current · warhammer-colour-chart-2026', 'd94f589e-4b72-4af7-adda-9338ae60f369'),
    ('citadel', 'technical', 'Contrast Medium', null, 'effect', '#FFFFFF', 'Paint Commons · current · warhammer-colour-chart-2026', '77904761-55f1-478e-9fee-40881ca43c8e'),
    ('citadel', 'technical', 'Lahmian Medium', null, 'effect', '#FFFFFF', 'Paint Commons · current · warhammer-colour-chart-2026', 'dcba7d00-81be-45ae-b6a8-fc48fcb8e760'),
    ('citadel', 'technical', 'Martian Ironcrust', null, 'effect', '#8E403C', 'Paint Commons · current · warhammer-colour-chart-2026', '21036948-dd79-4dd3-981a-fdf43e08c5ea'),
    ('citadel', 'technical', 'Martian Ironearth', null, 'effect', '#79382F', 'Paint Commons · current · warhammer-colour-chart-2026', '541661f6-f2e5-48ff-b2c4-a0a28965c3f3'),
    ('citadel', 'technical', 'Mordant Earth', null, 'acrylic', '#090905', 'Paint Commons · current · warhammer-colour-chart-2026', '84deefca-4ab1-4236-92ad-1b49999b5a12'),
    ('citadel', 'technical', 'Nihilakh Oxide', null, 'effect', '#529493', 'Paint Commons · current · warhammer-colour-chart-2026', 'ab14d41d-43ec-4d3e-b3cc-495d212b159e'),
    ('citadel', 'technical', 'Nurgle''s Rot', null, 'effect', '#878433', 'Paint Commons · current · warhammer-colour-chart-2026', '7ba7fc61-4fc6-49af-84f0-320a453e932a'),
    ('citadel', 'technical', 'Soulstone Blue', null, 'effect', '#1A5889', 'Paint Commons · current · warhammer-colour-chart-2026', 'c7b88d26-c501-430f-9d29-95f2efbec6e5'),
    ('citadel', 'technical', 'Spiritstone Red', null, 'effect', '#C62B20', 'Paint Commons · current · warhammer-colour-chart-2026', 'c3592659-d4f4-4e23-a459-1eae1acfe3eb'),
    ('citadel', 'technical', 'Stirland Battlemire', null, 'effect', '#70490D', 'Paint Commons · current · miniature-paints', 'f802cc7a-e937-4a11-be87-90810f970e48'),
    ('citadel', 'technical', 'Stirland Mud', null, 'effect', '#443A39', 'Paint Commons · current · warhammer-colour-chart-2026', '06669d3a-0859-4583-9b38-9c08b839a2af'),
    ('citadel', 'technical', 'Stormshield', null, 'effect', '#FFFFFF', 'Paint Commons · current · warhammer-colour-chart-2026', '10c54034-8f05-4497-98d7-76b4b351f0dc'),
    ('citadel', 'technical', 'Tesseract Glow', null, 'effect', '#9FCC3B', 'Paint Commons · current · warhammer-colour-chart-2026', 'b819b4d3-c835-4ca7-9932-27dc29d9d057'),
    ('citadel', 'technical', 'Typhus Corrosion', null, 'effect', '#3D3834', 'Paint Commons · current · warhammer-colour-chart-2026', '7bc7d271-d235-4bb6-976b-7d64d72a95bc'),
    ('citadel', 'technical', 'Valhallan Blizzard', null, 'effect', '#EAE6E5', 'Paint Commons · current · warhammer-colour-chart-2026', '8a6074aa-7c64-466c-ab9f-226141614f1e'),
    ('citadel', 'technical', 'Waystone Green', null, 'effect', '#00775B', 'Paint Commons · current · warhammer-colour-chart-2026', '4254a275-3087-4eff-a77f-1d41ea3c55ee'),
    ('citadel', 'tone-pro', 'Blackstone Void 1', '20-121', 'acrylic', '#010207', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '01fad75e-f2c7-4bd9-87cc-ab6f26435fd1'),
    ('citadel', 'tone-pro', 'Blackstone Void 2', '20-122', 'acrylic', '#4E5359', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '92c98f18-1e7e-424c-a600-a38fccea8238'),
    ('citadel', 'tone-pro', 'Blackstone Void 3', '20-123', 'acrylic', '#6F7074', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '1d15e8ab-d943-4239-8188-cda091f7b680'),
    ('citadel', 'tone-pro', 'Blackstone Void 4', '20-124', 'acrylic', '#9C9D9F', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'f448f69c-40a5-4faa-939b-f01fe00c1cb4'),
    ('citadel', 'tone-pro', 'Blackstone Void 5', '20-125', 'acrylic', '#FFFFFF', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'f1d87b24-78ad-4bcd-8406-078201a313a5'),
    ('citadel', 'tone-pro', 'Blending Medium', null, 'medium', null, 'Paint Commons · current', '300c15c7-a77b-4e42-a171-8545f2282b34'),
    ('citadel', 'tone-pro', 'Bloodtoof Red 1', '20-151', 'acrylic', '#561F18', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '262b846a-c17b-42cc-96e2-62eb8c29bb2f'),
    ('citadel', 'tone-pro', 'Bloodtoof Red 2', '20-152', 'acrylic', '#8F0222', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '3d6328d0-0b71-4446-9fce-4821bd3b7aa8'),
    ('citadel', 'tone-pro', 'Bloodtoof Red 3', '20-153', 'acrylic', '#A9152F', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'df5e23c6-dd2d-4187-96f3-7e658ca6d0ee'),
    ('citadel', 'tone-pro', 'Bloodtoof Red 4', '20-154', 'acrylic', '#CF1628', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '501358a5-f12a-4b2e-ac0b-1975f432f178'),
    ('citadel', 'tone-pro', 'Bloodtoof Red 5', '20-155', 'acrylic', '#EB3E44', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '2e5328a0-29db-4fb2-829b-978f331d9dee'),
    ('citadel', 'tone-pro', 'Blue Gorkshroom 1', '20-351', 'acrylic', '#002456', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '5684475c-4dd6-4319-a2e6-2c0b73712a92'),
    ('citadel', 'tone-pro', 'Blue Gorkshroom 2', '20-352', 'acrylic', '#004586', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'f64b2d5b-3c01-4211-af7a-5782d553b22c'),
    ('citadel', 'tone-pro', 'Blue Gorkshroom 3', '20-353', 'acrylic', '#0058A0', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '44cfd788-8c3a-42d6-aec4-70e634ca7f07'),
    ('citadel', 'tone-pro', 'Blue Gorkshroom 4', '20-354', 'acrylic', '#006EAD', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'bf642b09-1f62-4598-b163-fc3b4a715e1d'),
    ('citadel', 'tone-pro', 'Blue Gorkshroom 5', '20-355', 'acrylic', '#007CB0', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '6e5653f2-1b6f-448a-8fd3-7c43f90e240f'),
    ('citadel', 'tone-pro', 'Carmine Blades 1', '20-141', 'acrylic', '#3B2729', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '9bdb4704-5413-4b5d-baf2-5ccdf0063a4a')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('citadel', 'tone-pro', 'Carmine Blades 2', '20-142', 'acrylic', '#59363A', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'a409b7c6-43e6-4fbf-b369-6ed4de868356'),
    ('citadel', 'tone-pro', 'Carmine Blades 3', '20-143', 'acrylic', '#72051C', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'adfdadda-872a-4b75-a3ee-b89ab64f774c'),
    ('citadel', 'tone-pro', 'Carmine Blades 4', '20-144', 'acrylic', '#8E0425', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'd938ee77-411c-44fe-b384-7e064f5d916b'),
    ('citadel', 'tone-pro', 'Carmine Blades 5', '20-145', 'acrylic', '#C15052', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '1ea7f91e-197a-42ab-b4cc-01d155873aed'),
    ('citadel', 'tone-pro', 'Carthalos Skin 1', '20-071', 'acrylic', '#231814', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'ac820000-3262-4a18-babe-b58849491af6'),
    ('citadel', 'tone-pro', 'Carthalos Skin 2', '20-072', 'acrylic', '#2B140E', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'e60ab3a0-5889-4a4d-9ec2-9c3c47950021'),
    ('citadel', 'tone-pro', 'Carthalos Skin 3', '20-073', 'acrylic', '#4D2315', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '632430ff-a221-4049-90f5-088adebf0cab'),
    ('citadel', 'tone-pro', 'Carthalos Skin 4', '20-074', 'acrylic', '#5D3B39', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '5c10069e-1953-439d-bb9c-c746bbc1e01f'),
    ('citadel', 'tone-pro', 'Carthalos Skin 5', '20-075', 'acrylic', '#795549', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '13929036-fe18-4cda-a4ee-5cbc682df473'),
    ('citadel', 'tone-pro', 'Celestine Skin 1', '20-091', 'acrylic', '#C9826C', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '77cc49ae-8197-474b-912d-4a5ee028b158'),
    ('citadel', 'tone-pro', 'Celestine Skin 2', '20-092', 'acrylic', '#D28C73', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'ec4d9de1-dbe7-4f06-80b1-7412ed4c55b8'),
    ('citadel', 'tone-pro', 'Celestine Skin 3', '20-093', 'acrylic', '#D6967B', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'f93b82e4-1f5d-47a3-98cd-832b006bbf78'),
    ('citadel', 'tone-pro', 'Celestine Skin 4', '20-094', 'acrylic', '#E6A98D', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '02f3c186-ca6f-40d8-8b2d-c35f73051297'),
    ('citadel', 'tone-pro', 'Celestine Skin 5', '20-095', 'acrylic', '#DBB39A', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'babf5483-2417-4f84-ac12-45451880d66b'),
    ('citadel', 'tone-pro', 'Chotec Orange 1', '20-171', 'acrylic', '#8E1B14', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'ba170829-9b68-4682-80ce-08ec0aeec228'),
    ('citadel', 'tone-pro', 'Chotec Orange 2', '20-172', 'acrylic', '#B43433', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'c568a0cb-a693-4efd-a449-d3dae4165f46'),
    ('citadel', 'tone-pro', 'Chotec Orange 3', '20-173', 'acrylic', '#DB4E3A', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '2d922d74-86d0-43b9-8008-e33d9eddf975'),
    ('citadel', 'tone-pro', 'Chotec Orange 4', '20-174', 'acrylic', '#EE6539', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '7b2b69f1-089e-4694-a943-b641474d6405'),
    ('citadel', 'tone-pro', 'Chotec Orange 5', '20-175', 'acrylic', '#F1823B', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'c706f2ef-732c-461e-93be-fc47f399f46e'),
    ('citadel', 'tone-pro', 'Craventhrone Cloak 1', '20-311', 'acrylic', '#0B232D', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'e9d54a99-84e5-44f7-b5a9-7c630040905f'),
    ('citadel', 'tone-pro', 'Craventhrone Cloak 2', '20-312', 'acrylic', '#16373E', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '4d50d15b-44a6-4e2a-a713-d5f4aec96c80'),
    ('citadel', 'tone-pro', 'Craventhrone Cloak 3', '20-313', 'acrylic', '#1A4857', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '41f78fd8-b64f-4c3a-9e5e-429667619a27'),
    ('citadel', 'tone-pro', 'Craventhrone Cloak 4', '20-314', 'acrylic', '#46707C', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '81eed655-145c-495c-84e0-6a638f0ddf30'),
    ('citadel', 'tone-pro', 'Craventhrone Cloak 5', '20-315', 'acrylic', '#5D8A8D', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '3cb92d60-32aa-4a2f-894d-01b206eabdaf'),
    ('citadel', 'tone-pro', 'Dataslate Grey 1', '20-101', 'acrylic', '#2B2D28', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '3eb45f49-a6f9-44a7-b554-157588ad0c38'),
    ('citadel', 'tone-pro', 'Dataslate Grey 2', '20-102', 'acrylic', '#3D3D35', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '67115c20-b636-4697-8803-13c3e9234d5d'),
    ('citadel', 'tone-pro', 'Dataslate Grey 3', '20-103', 'acrylic', '#555650', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'eca07cca-6ed6-40b7-9961-99aa3c26cff0'),
    ('citadel', 'tone-pro', 'Dataslate Grey 4', '20-104', 'acrylic', '#737069', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'c0df1934-bb8a-487d-b435-b16552b91311'),
    ('citadel', 'tone-pro', 'Dataslate Grey 5', '20-105', 'acrylic', '#878A83', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '290ec169-8436-43bb-a0e1-5d30acff6d08'),
    ('citadel', 'tone-pro', 'Enrapturess Dusk 1', '20-381', 'acrylic', '#1E1534', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'd1bc71f9-5fc3-4504-99c7-f013917b8705'),
    ('citadel', 'tone-pro', 'Enrapturess Dusk 2', '20-382', 'acrylic', '#3F3649', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '2f50c38f-3de8-4031-a143-0bc316431dda'),
    ('citadel', 'tone-pro', 'Enrapturess Dusk 3', '20-383', 'acrylic', '#544D5D', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '3c353385-97d3-4b2e-9eeb-e95a88d989d2'),
    ('citadel', 'tone-pro', 'Enrapturess Dusk 4', '20-384', 'acrylic', '#6E6673', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '07ddf458-3cf8-4e2a-be74-cb296082e3c3'),
    ('citadel', 'tone-pro', 'Enrapturess Dusk 5', '20-385', 'acrylic', '#817986', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '1550201d-5bdb-464a-8854-fc03994dfc46'),
    ('citadel', 'tone-pro', 'Eye Of Terror 1', '20-411', 'acrylic', '#900232', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '88193cf1-dab9-4bca-8ada-2b819a117b4d'),
    ('citadel', 'tone-pro', 'Eye Of Terror 2', '20-412', 'acrylic', '#B90D49', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '796c69e1-58b9-4f3d-9da7-a93d45431e43'),
    ('citadel', 'tone-pro', 'Eye Of Terror 3', '20-413', 'acrylic', '#BD1261', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '4790ccbe-e94d-4977-b3e9-e7d280aa64d9'),
    ('citadel', 'tone-pro', 'Eye Of Terror 4', '20-414', 'acrylic', '#CD477C', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'adf660e7-763b-4602-8224-fdd83df6efc3'),
    ('citadel', 'tone-pro', 'Eye Of Terror 5', '20-415', 'acrylic', '#D76998', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '865a3b30-bf78-4323-a1af-a32536a2bdc7'),
    ('citadel', 'tone-pro', 'Gnarlwood 1', '20-021', 'acrylic', '#332928', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '6fb033ef-c8a0-4059-91b8-2e80e21e5273'),
    ('citadel', 'tone-pro', 'Gnarlwood 2', '20-022', 'acrylic', '#504237', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '42b8556e-54e5-4fbb-a746-455a173b6e16'),
    ('citadel', 'tone-pro', 'Gnarlwood 3', '20-023', 'acrylic', '#715D45', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'c52720c0-37dd-4b9c-8cfc-1e3461ceea9f'),
    ('citadel', 'tone-pro', 'Gnarlwood 4', '20-024', 'acrylic', '#756858', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '41641e0e-acac-4340-af8c-0d0319997f7d'),
    ('citadel', 'tone-pro', 'Gnarlwood 5', '20-025', 'acrylic', '#877A67', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '4b42b40a-979b-4495-98c3-61c6cbe7533d'),
    ('citadel', 'tone-pro', 'Green Morkshroom 1', '20-281', 'acrylic', '#183231', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '2da8aecb-f426-4223-ada7-2c743930ca6b'),
    ('citadel', 'tone-pro', 'Green Morkshroom 2', '20-282', 'acrylic', '#0B4D49', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'de350bee-5b1f-4d51-b3b8-7f73cab04f96'),
    ('citadel', 'tone-pro', 'Green Morkshroom 3', '20-283', 'acrylic', '#086258', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '8d288a1f-5183-4c79-91b0-28b0bd073c74'),
    ('citadel', 'tone-pro', 'Green Morkshroom 4', '20-284', 'acrylic', '#107A6C', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '4118d90b-0ff4-4c6c-ba4e-8ae476569632'),
    ('citadel', 'tone-pro', 'Green Morkshroom 5', '20-285', 'acrylic', '#21A784', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '2c83eb8f-8788-4d65-b860-8dd3b93de396'),
    ('citadel', 'tone-pro', 'Hawkshroud Yellow 1', '20-191', 'acrylic', '#F2922C', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '8ab2f72c-df22-4471-8ad6-20567f47252b'),
    ('citadel', 'tone-pro', 'Hawkshroud Yellow 2', '20-192', 'acrylic', '#F5A222', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '27a14c8c-2b3b-4486-bf60-aa9d3cfa497a'),
    ('citadel', 'tone-pro', 'Hawkshroud Yellow 3', '20-193', 'acrylic', '#FABB14', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '2060a48e-e4c5-4a76-ad87-bb388813e7b9'),
    ('citadel', 'tone-pro', 'Hawkshroud Yellow 4', '20-194', 'acrylic', '#FFD205', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '83d53137-ee65-415c-9405-8b59ec6cb795'),
    ('citadel', 'tone-pro', 'Hawkshroud Yellow 5', '20-195', 'acrylic', '#FCDD83', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'e21d9a81-442e-47fd-9087-e113d39f3ca9'),
    ('citadel', 'tone-pro', 'Hierotek Green 1', '20-271', 'acrylic', '#00311C', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '55205615-37eb-4e29-846c-822fe376462f'),
    ('citadel', 'tone-pro', 'Hierotek Green 2', '20-272', 'acrylic', '#035531', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '2a9dec30-9853-4462-9f9f-07a01b09f834'),
    ('citadel', 'tone-pro', 'Hierotek Green 3', '20-273', 'acrylic', '#006930', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '5b121a89-a2f0-4fe7-a49f-ac398a35c08c'),
    ('citadel', 'tone-pro', 'Hierotek Green 4', '20-274', 'acrylic', '#01884E', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'd54d0ef8-c67e-442b-b28f-bc4166b78671'),
    ('citadel', 'tone-pro', 'Hierotek Green 5', '20-275', 'acrylic', '#27B382', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '8de11537-f4fc-4c6b-aaa6-f2c0a0593343'),
    ('citadel', 'tone-pro', 'Hive Fleet Purple 1', '20-391', 'acrylic', '#1F1B3E', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'ef1f41db-6661-4480-83fd-2a96e1df22b8'),
    ('citadel', 'tone-pro', 'Hive Fleet Purple 2', '20-392', 'acrylic', '#3B2053', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '346f2ac8-aa2b-4dee-93ab-6c2f5df44ce5'),
    ('citadel', 'tone-pro', 'Hive Fleet Purple 3', '20-393', 'acrylic', '#675593', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '413d2ed7-0880-429c-9b61-9f2131eedad7'),
    ('citadel', 'tone-pro', 'Hive Fleet Purple 4', '20-394', 'acrylic', '#856AAF', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '1b5a02e2-d849-42dd-aead-0c1984838a0f'),
    ('citadel', 'tone-pro', 'Hive Fleet Purple 5', '20-395', 'acrylic', '#8F82AD', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '24a13f17-cf48-4764-81d8-7f42a18187b4'),
    ('citadel', 'tone-pro', 'Kasrkin Green 1', '20-261', 'acrylic', '#011B1C', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'e035bec0-80b8-486a-a332-433799f35227'),
    ('citadel', 'tone-pro', 'Kasrkin Green 2', '20-262', 'acrylic', '#234431', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '89610dcd-e876-4ab7-ab5e-e126f8c93040'),
    ('citadel', 'tone-pro', 'Kasrkin Green 3', '20-263', 'acrylic', '#42713D', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '72653dfe-cc8a-450b-951c-503a5953737a'),
    ('citadel', 'tone-pro', 'Kasrkin Green 4', '20-264', 'acrylic', '#688D57', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'e96395d1-0792-4be8-9c37-b5030c816414'),
    ('citadel', 'tone-pro', 'Kasrkin Green 5', '20-265', 'acrylic', '#87A87B', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'e393f4c1-d74e-4a26-904c-f617bde022de'),
    ('citadel', 'tone-pro', 'Khemri Sands 1', '20-031', 'acrylic', '#6A4C18', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '96f6df62-ba1d-425b-ac7c-ec6071792f92'),
    ('citadel', 'tone-pro', 'Khemri Sands 2', '20-032', 'acrylic', '#895D16', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '31f9fdff-11b3-4f7d-8a4a-7a90bdde5478'),
    ('citadel', 'tone-pro', 'Khemri Sands 3', '20-033', 'acrylic', '#AE7929', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '929e20b6-4383-4d46-81bb-034d822a719e'),
    ('citadel', 'tone-pro', 'Khemri Sands 4', '20-034', 'acrylic', '#CA8415', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '03393568-b4be-41fc-9f65-bd3ba21a2914'),
    ('citadel', 'tone-pro', 'Khemri Sands 5', '20-035', 'acrylic', '#D89916', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '686ad0aa-9236-4210-ba36-743f23628391'),
    ('citadel', 'tone-pro', 'Kruleboyz Green 1', '20-221', 'acrylic', '#4D7C38', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '1db33f83-d2a6-40f7-8c5e-e170410e6028'),
    ('citadel', 'tone-pro', 'Kruleboyz Green 2', '20-222', 'acrylic', '#617E3E', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'eb6fb3cf-47cb-4a38-bc91-a9fcf7d1c8fa'),
    ('citadel', 'tone-pro', 'Kruleboyz Green 3', '20-223', 'acrylic', '#7B8143', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '11f50b8a-e4c9-40e8-ba20-917c18be7c54'),
    ('citadel', 'tone-pro', 'Kruleboyz Green 4', '20-224', 'acrylic', '#93975C', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '22f0ac0b-dda5-4ac4-83fc-1ac86f87ef0f'),
    ('citadel', 'tone-pro', 'Kruleboyz Green 5', '20-225', 'acrylic', '#AEAE6E', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '2dc29b2c-f9d2-46b2-b204-27182a445998'),
    ('citadel', 'tone-pro', 'Lustria Green 1', '20-251', 'acrylic', '#014617', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'dbf44d2f-de3e-45ee-87d3-e8ed35db5d7f')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('citadel', 'tone-pro', 'Lustria Green 2', '20-252', 'acrylic', '#06682B', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '14c7201d-96c6-4400-8d37-0e3f7dbbb147'),
    ('citadel', 'tone-pro', 'Lustria Green 3', '20-253', 'acrylic', '#037834', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '56176ef0-7674-4436-96aa-590f5701740b'),
    ('citadel', 'tone-pro', 'Lustria Green 4', '20-254', 'acrylic', '#42AB46', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'b7d7a6fe-b6a7-4499-8b22-a99f13fdc57c'),
    ('citadel', 'tone-pro', 'Lustria Green 5', '20-255', 'acrylic', '#55B144', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'd891fdad-9b6c-44fd-ae8c-740015a79e7f'),
    ('citadel', 'tone-pro', 'Magnus The Red 1', '20-401', 'acrylic', '#39212F', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '583c1950-a742-4cbc-bdbe-fe7d4f12fe63'),
    ('citadel', 'tone-pro', 'Magnus The Red 2', '20-402', 'acrylic', '#49143E', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'ec9cd473-9a16-45f9-8d0b-e9578190e3a2'),
    ('citadel', 'tone-pro', 'Magnus The Red 3', '20-403', 'acrylic', '#720A3F', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '25b80ff1-2374-4c7e-a6e1-801cba617fdd'),
    ('citadel', 'tone-pro', 'Magnus The Red 4', '20-404', 'acrylic', '#952259', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '4f443843-fe4d-478b-959e-691dd3dd0458'),
    ('citadel', 'tone-pro', 'Magnus The Red 5', '20-405', 'acrylic', '#A64676', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '84934958-3d53-4a37-a93d-fcf275d78302'),
    ('citadel', 'tone-pro', 'Megaboss Yellow 1', '20-201', 'acrylic', '#F4AC1A', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '66a503e1-ebd8-4494-9222-539f96d95560'),
    ('citadel', 'tone-pro', 'Megaboss Yellow 2', '20-202', 'acrylic', '#F4CD2A', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '5717a0e8-1c52-4573-912f-04e43ef60567'),
    ('citadel', 'tone-pro', 'Megaboss Yellow 3', '20-203', 'acrylic', '#FFE351', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'bc1046ae-8b68-4c6d-9dda-e7e1f42c5c46'),
    ('citadel', 'tone-pro', 'Megaboss Yellow 4', '20-204', 'acrylic', '#F6E768', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'db43c30d-5d64-4134-836e-71c627f8603a'),
    ('citadel', 'tone-pro', 'Megaboss Yellow 5', '20-205', 'acrylic', '#FFF07B', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'dd8509f3-d5ea-4ef6-89d0-778ed08eedfd'),
    ('citadel', 'tone-pro', 'Necrolith Bone 1', '20-051', 'acrylic', '#867563', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'c5ef1205-5b2e-45e3-bd6b-b86dd8aaac8d'),
    ('citadel', 'tone-pro', 'Necrolith Bone 2', '20-052', 'acrylic', '#AD916C', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '57ef0672-1ca0-4f37-99a8-f702c67118dc'),
    ('citadel', 'tone-pro', 'Necrolith Bone 3', '20-053', 'acrylic', '#B89F80', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'cb793d97-5bbb-4606-b13d-6e3fa492fe38'),
    ('citadel', 'tone-pro', 'Necrolith Bone 4', '20-054', 'acrylic', '#BFAB88', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '7386c361-8837-4ce1-a917-f10af214f3e2'),
    ('citadel', 'tone-pro', 'Necrolith Bone 5', '20-055', 'acrylic', '#BBB79E', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'a2a1e4bf-3352-473a-838b-0c3a05de9f30'),
    ('citadel', 'tone-pro', 'Plague Toad Venom 1', '20-211', 'acrylic', '#4D8732', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '829fb411-06a3-4f11-ad19-412fc77ac33d'),
    ('citadel', 'tone-pro', 'Plague Toad Venom 2', '20-212', 'acrylic', '#599938', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '75ab2332-e642-4028-9dc6-0b6d10558754'),
    ('citadel', 'tone-pro', 'Plague Toad Venom 3', '20-213', 'acrylic', '#84BF3F', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '80e81097-61a9-4c89-9876-187140fd8343'),
    ('citadel', 'tone-pro', 'Plague Toad Venom 4', '20-214', 'acrylic', '#9CC636', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'ce8d8aa8-e911-4296-9f64-74efb0689a93'),
    ('citadel', 'tone-pro', 'Plague Toad Venom 5', '20-215', 'acrylic', '#CAD425', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '2e469c76-a5fc-4e64-821b-d21ba499191f'),
    ('citadel', 'tone-pro', 'Scinari Blue 1', '20-341', 'acrylic', '#014888', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '8e1d9c70-d974-4f8c-a900-cd0112a3dde5'),
    ('citadel', 'tone-pro', 'Scinari Blue 2', '20-342', 'acrylic', '#005993', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '97cb0ef3-c5f3-451d-8dd0-35d64d0697f9'),
    ('citadel', 'tone-pro', 'Scinari Blue 3', '20-343', 'acrylic', '#006D98', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'f89852fc-44e0-45c3-ab8b-ebb033290173'),
    ('citadel', 'tone-pro', 'Scinari Blue 4', '20-344', 'acrylic', '#0088B8', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'f6990ee6-0f75-402c-9259-eba1b8f7fcfb'),
    ('citadel', 'tone-pro', 'Scinari Blue 5', '20-345', 'acrylic', '#0099B8', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'c87ed962-a33d-49c8-817c-483dab7d64e1'),
    ('citadel', 'tone-pro', 'Seraphon Blue 1', '20-301', 'acrylic', '#012E34', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'f3fe20f4-9e4c-4c3e-91b8-0d9cbf58005b'),
    ('citadel', 'tone-pro', 'Seraphon Blue 2', '20-302', 'acrylic', '#004650', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '4c0e06c9-c38b-4c55-9ae0-262348caf279'),
    ('citadel', 'tone-pro', 'Seraphon Blue 3', '20-303', 'acrylic', '#006873', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'fbd463a1-3c8b-4b5e-9b3a-c5246a4515ea'),
    ('citadel', 'tone-pro', 'Seraphon Blue 4', '20-304', 'acrylic', '#018C91', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '8eb8e406-eaea-498c-8321-d1f2cfb22dd1'),
    ('citadel', 'tone-pro', 'Seraphon Blue 5', '20-305', 'acrylic', '#00B6B9', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'c79a2757-77e4-4783-ba09-f4bfe4581177'),
    ('citadel', 'tone-pro', 'Shading Medium', null, 'medium', null, 'Paint Commons · current', '1fbfeaab-d038-42df-9c2c-05931711446a'),
    ('citadel', 'tone-pro', 'Shalaxi Violet 1', '20-371', 'acrylic', '#150341', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'a53a3853-5d79-4f05-be52-0a4cb800cc02'),
    ('citadel', 'tone-pro', 'Shalaxi Violet 2', '20-372', 'acrylic', '#273069', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'c500d9d6-e6ee-4deb-8dcc-d4b60c6d2edb'),
    ('citadel', 'tone-pro', 'Shalaxi Violet 3', '20-373', 'acrylic', '#355097', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '0f26b68c-e1d8-453c-9d23-15cdff142782'),
    ('citadel', 'tone-pro', 'Shalaxi Violet 4', '20-374', 'acrylic', '#6673B7', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'a97a7a5f-a615-4b38-bc77-eafc225c4c3e'),
    ('citadel', 'tone-pro', 'Shalaxi Violet 5', '20-375', 'acrylic', '#808CC6', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'ea7ccb6e-1007-4fac-8d19-6610b984d385'),
    ('citadel', 'tone-pro', 'Stormwolf Blue 1', '20-331', 'acrylic', '#263F55', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '6d410eec-91b5-43ee-8031-31bb3151daf9'),
    ('citadel', 'tone-pro', 'Stormwolf Blue 2', '20-332', 'acrylic', '#425566', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '68720965-ec8c-4354-b2e4-1b78fb4826b6'),
    ('citadel', 'tone-pro', 'Stormwolf Blue 3', '20-333', 'acrylic', '#56697A', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'ff113212-89c4-4dee-8dbd-f096dd753520'),
    ('citadel', 'tone-pro', 'Stormwolf Blue 4', '20-334', 'acrylic', '#7195A3', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'ba5c4e14-5827-4caf-91c7-5eed72d68ce5'),
    ('citadel', 'tone-pro', 'Stormwolf Blue 5', '20-335', 'acrylic', '#8AAFB8', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '5fc75b2b-c31e-41ad-800a-0c39654b9b89'),
    ('citadel', 'tone-pro', 'Ta''unar Ochre 1', '20-181', 'acrylic', '#B7572F', 'Paint Commons · current · warhammer-tone-pro-chart-2026', 'd4a799fe-39fa-4753-a77e-082d8ec4b7ac'),
    ('citadel', 'tone-pro', 'Ta''unar Ochre 2', '20-182', 'acrylic', '#CF7249', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '8096dad0-6faf-478d-99ac-093efb233255'),
    ('citadel', 'tone-pro', 'Ta''unar Ochre 3', '20-183', 'acrylic', '#E2834B', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '0af38982-68e8-4cb8-b14b-0804f5d173a0'),
    ('citadel', 'tone-pro', 'Ta''unar Ochre 4', '20-184', 'acrylic', '#E59C71', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '0a96525c-08dd-4968-a662-7a458a09e427'),
    ('citadel', 'tone-pro', 'Ta''unar Ochre 5', '20-185', 'acrylic', '#E6B072', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '964ed240-056b-4bfe-88a6-f81accede47a'),
    ('citadel', 'tone-pro', 'Ultramar Blue 1', '20-361', 'acrylic', '#011A42', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '1cd1db8e-8d34-4ffe-8da2-8cea61a4a8ef'),
    ('citadel', 'tone-pro', 'Ultramar Blue 2', '20-362', 'acrylic', '#163261', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '442b9e02-c624-4227-944c-bb593e3b5212'),
    ('citadel', 'tone-pro', 'Ultramar Blue 3', '20-363', 'acrylic', '#1B5086', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '8e96c2d5-2e73-40f3-8648-9875ef929d6f'),
    ('citadel', 'tone-pro', 'Ultramar Blue 4', '20-364', 'acrylic', '#476CA0', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '44c612fc-1453-4477-9d4e-6dca67f4e106'),
    ('citadel', 'tone-pro', 'Ultramar Blue 5', '20-365', 'acrylic', '#729ECD', 'Paint Commons · current · warhammer-tone-pro-chart-2026', '5ea3219c-408e-4a92-9142-c4b6675ce426'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Abyssal Black', null, 'acrylic', '#21201D', 'Paint Commons · current · arcturus-miniature-paints', '61d9fad9-966d-4010-b65b-7defe14f5380'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Angelic Yellow', null, 'acrylic', '#F9DF1C', 'Paint Commons · current · arcturus-miniature-paints', '4fd73f8a-baac-4326-9c4a-01eb3c775f30'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Beholder Purple', null, 'acrylic', '#A893B3', 'Paint Commons · current · arcturus-miniature-paints', 'e5c5f4dd-6ac5-4b52-9d3c-dcc8412fab35'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Bugbear Brown', null, 'acrylic', '#7B561E', 'Paint Commons · current · arcturus-miniature-paints', 'f6339945-88f1-4b4b-9b70-4e28d4b810f5'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Cambion Crimson', null, 'acrylic', '#9C1A1D', 'Paint Commons · current · arcturus-miniature-paints', '664ea54b-9d5a-4df6-bf38-ebd539fc5473'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Dragonfire Red', null, 'acrylic', '#CF2529', 'Paint Commons · current · arcturus-miniature-paints', '340a01f0-0efd-42dd-8a6a-796df9995628'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Dungeon Stone', null, 'acrylic', '#666D74', 'Paint Commons · current · arcturus-miniature-paints', 'b06d339b-2a83-4ec7-8865-a3ba2acb0ebf'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Dwarven Bronze', null, 'acrylic', '#CD601F', 'Paint Commons · current · arcturus-miniature-paints', '67dd27f8-2066-4c93-8c80-e508e3ada57d'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Eternal Blue', null, 'acrylic', '#5A7F93', 'Paint Commons · current · arcturus-miniature-paints', '7a40e6d0-fd2c-48e9-964f-8a283a32dafe'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Fair Skin', null, 'acrylic', '#EACDAD', 'Paint Commons · current · arcturus-miniature-paints', 'e21adfa6-1245-49dd-b975-2f75f5e6f0b3'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Feywild Emerald', null, 'acrylic', '#006E40', 'Paint Commons · current · arcturus-miniature-paints', 'dc072447-a2b6-43ff-836b-24be5303351e'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Firenewt Orange', null, 'acrylic', '#F6AA0D', 'Paint Commons · current · arcturus-miniature-paints', '25f937e9-ac99-49a6-b6b1-08d24dceefe8'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Flumph Pink', null, 'acrylic', '#E69D63', 'Paint Commons · current · arcturus-miniature-paints', '1157b4ef-394d-49c0-a038-103759a4ebb7'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Gelatinous Blue', null, 'acrylic', '#C7CFE3', 'Paint Commons · current · arcturus-miniature-paints', '8e3ae043-0240-4044-bb3c-473318d6561e'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Ghostly Blue', null, 'acrylic', '#3A9DD5', 'Paint Commons · current · arcturus-miniature-paints', 'e9e699f9-82c6-4a84-bec7-3089c75c8cc2'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Goblin Skin', 'WP1720', 'acrylic', '#E0B26A', 'Paint Commons · current · arcturus-miniature-paints', 'ebf2b8d4-869e-4b6c-a7a1-184d5ff21fbb'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Green Flame', null, 'acrylic', '#81AC36', 'Paint Commons · current · arcturus-miniature-paints', 'a0461d34-07bc-49f0-860a-e1ab5aab77b9'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Grung Green', 'WP1731', 'acrylic', '#9DC29E', 'Paint Commons · current · arcturus-miniature-paints', '2d004f6b-316d-40ce-85ca-fe021d034bea'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Ki-Rin Gold', null, 'acrylic', '#AF8102', 'Paint Commons · current · arcturus-miniature-paints', 'ac5e0749-09b9-4081-85a9-042bce99026c'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Kobold Red', null, 'acrylic', '#6D1F0C', 'Paint Commons · current · arcturus-miniature-paints', '033954c1-f4a9-40f9-8245-d27f65661d3a'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Kraken Blue', null, 'acrylic', '#055E8F', 'Paint Commons · current · arcturus-miniature-paints', 'aab07168-3d53-45bf-9b4b-c2289c308023'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Lawfull White', null, 'acrylic', '#FEFFFF', 'Paint Commons · current · arcturus-miniature-paints', '041d1e2a-051c-4b7f-93ce-d9a6180fad9f'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Lich Skin', null, 'acrylic', '#83827B', 'Paint Commons · current · arcturus-miniature-paints', '2f9e4b9b-ab79-4f5d-a273-838596be31be'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Merfolk Turquoise', null, 'acrylic', '#019096', 'Paint Commons · current · arcturus-miniature-paints', 'f31b795b-8df7-4425-bc2c-3df5ba9d91f2'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Minotaur Hide', null, 'acrylic', '#A34521', 'Paint Commons · current · arcturus-miniature-paints', 'fa0fac60-21a7-43f9-903d-c75110bed922')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Mithral Silver', null, 'acrylic', '#808182', 'Paint Commons · current · arcturus-miniature-paints', '6301e8c4-d006-48d6-b313-ee9011dcb8a8'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Otyugh Brown', null, 'acrylic', '#DEB57D', 'Paint Commons · current · arcturus-miniature-paints', '2c433143-cf91-4e58-a89e-ea329f694555'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Owlbear Brown', null, 'acrylic', '#5F3D27', 'Paint Commons · current · arcturus-miniature-paints', 'a9607ed0-9ee6-422e-911a-d9b27e282007'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Pixiedust Pink', null, 'acrylic', '#D27F84', 'Paint Commons · current · arcturus-miniature-paints', 'c56ad3d5-10d1-4554-8532-308ee7a5199c'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Purple Worm', 'WP1712', 'acrylic', '#826D8D', 'Paint Commons · current · arcturus-miniature-paints', 'b0a4e25a-a87d-4e4e-9c87-d8d6d5b610f3'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Rosy Skin', null, 'acrylic', '#F7BF96', 'Paint Commons · current · arcturus-miniature-paints', '3d57cd36-4f02-45f3-b36e-5622ec471563'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Ruddy Skin', null, 'acrylic', '#BB7962', 'Paint Commons · current · arcturus-miniature-paints', 'dff096b0-75a6-4303-82ef-89478e2c57e7'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Rust Monster', null, 'acrylic', '#E5581E', 'Paint Commons · current · arcturus-miniature-paints', 'fcbf072e-518c-4c47-8b60-1d88ee6dc8ca'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Silver Dragon', null, 'acrylic', '#B2B2B3', 'Paint Commons · current · arcturus-miniature-paints', 'babd941e-9305-4450-937b-66296d87aac5'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Treant Green', null, 'acrylic', '#409B4B', 'Paint Commons · current · arcturus-miniature-paints', '721b6486-3e6b-41ef-ad21-e30cf20d5d12'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Troll Skin', null, 'acrylic', '#06381F', 'Paint Commons · current · arcturus-miniature-paints', 'a0903b23-702e-449a-b6af-ddfa1b255d24'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Underdark Indigo', null, 'acrylic', '#205286', 'Paint Commons · current · arcturus-miniature-paints', 'c804240f-5648-4ea3-85f9-e864d48e84d7'),
    ('the-army-painter', 'd-d-nolzur-s-marvelous-pigments', 'Zombie Flesh', null, 'acrylic', '#B0C194', 'Paint Commons · current · arcturus-miniature-paints', 'e2b1451d-7848-4afb-963a-7651173b488a'),
    ('the-army-painter', 'infinity', 'Aegis Blue', null, 'acrylic', '#374671', 'Paint Commons · current · army-painter-licensed-chart-2026', '58611a0f-661e-4efd-8545-243e6a8827e3'),
    ('the-army-painter', 'infinity', 'Afterburner Brown', null, 'acrylic', '#503633', 'Paint Commons · current · army-painter-licensed-chart-2026', 'a852364a-cb85-4c52-aaa1-38678f7ec84c'),
    ('the-army-painter', 'infinity', 'Aquamarine Seas', null, 'acrylic', '#28B3BA', 'Paint Commons · current · army-painter-licensed-chart-2026', '734f711a-1b03-4964-bb96-9f9ffeb942b5'),
    ('the-army-painter', 'infinity', 'Goldspark', null, 'metallic', '#FFE386', 'Paint Commons · current · army-painter-licensed-chart-2026', '75a26f66-fceb-400d-a564-9f3b1416695e'),
    ('the-army-painter', 'infinity', 'Hyperdrive Fluid', null, 'acrylic', '#E39C2F', 'Paint Commons · current · army-painter-licensed-chart-2026', 'e5eb5289-c4b8-4008-bec6-ab60c28f4d2f'),
    ('the-army-painter', 'infinity', 'Starboard Blue', null, 'acrylic', '#87CDF2', 'Paint Commons · current · army-painter-licensed-chart-2026', '161eaca1-81b5-482f-b72f-8f6c032a2471'),
    ('the-army-painter', 'infinity', 'Starmada Navy', null, 'acrylic', '#182D55', 'Paint Commons · current · army-painter-licensed-chart-2026', 'a8111f44-d1a5-4715-ae51-8f1c68b1aac9'),
    ('the-army-painter', 'infinity', 'Synth Leather', null, 'acrylic', '#D6867C', 'Paint Commons · current · army-painter-licensed-chart-2026', '11af4ef5-47fd-4f88-8c82-dccde9b65181'),
    ('the-army-painter', 'masterclass-john-blanche', 'Ashroot', 'WP4106', 'acrylic', '#56453F', 'Paint Commons · current · army-painter-masterclass-swatches', 'c2383e6b-a155-4637-b0d9-1a8af74bde6e'),
    ('the-army-painter', 'masterclass-john-blanche', 'Banshee Brown', 'WP4005', 'acrylic', '#342B27', 'Paint Commons · current · army-painter-masterclass-swatches', '59d6a2d9-2c5c-4da8-bedb-449e2f10b7a5'),
    ('the-army-painter', 'masterclass-john-blanche', 'Blanched Berry', 'WP4014', 'acrylic', '#38242D', 'Paint Commons · current · army-painter-masterclass-swatches', '3c3a5abc-448b-46b0-a3f8-a4d3c4c45b40'),
    ('the-army-painter', 'masterclass-john-blanche', 'Blighted Green', 'WP4004', 'acrylic', '#1E2B2E', 'Paint Commons · current · army-painter-masterclass-swatches', '8a21115e-98e1-480c-90c9-313a342b5df2'),
    ('the-army-painter', 'masterclass-john-blanche', 'Blood Thorn', 'WP4117', 'acrylic', '#9E1E3E', 'Paint Commons · current · army-painter-masterclass-swatches', 'b72ea059-912d-4e39-8745-8e6556d82520'),
    ('the-army-painter', 'masterclass-john-blanche', 'Bloodmoon Red', 'WP4006', 'speedpaint', '#C6302F', 'Paint Commons · current · army-painter-masterclass-swatches', '85ae48b1-bfc0-40b2-907c-75768edf49c0'),
    ('the-army-painter', 'masterclass-john-blanche', 'Bramble Grove', 'WP4108', 'acrylic', '#617879', 'Paint Commons · current · army-painter-masterclass-swatches', 'be3860cc-d36d-4cbd-b4ef-8582766b851c'),
    ('the-army-painter', 'masterclass-john-blanche', 'Dewpath', 'WP4109', 'acrylic', '#4D8385', 'Paint Commons · current · army-painter-masterclass-swatches', '9d28c34d-0314-4a45-bcc8-a5460f3dd4f8'),
    ('the-army-painter', 'masterclass-john-blanche', 'Emberveil', 'WP4113', 'acrylic', '#C8341B', 'Paint Commons · current · army-painter-masterclass-swatches', 'de3a1baa-4401-4b19-8ec1-03c7ae2c506c'),
    ('the-army-painter', 'masterclass-john-blanche', 'Emperor Gold', 'WP4009', 'metallic', '#4D3B22', 'Paint Commons · current · army-painter-masterclass-swatches', 'fa60f9ee-b732-42b7-bf61-35be91e7c200'),
    ('the-army-painter', 'masterclass-john-blanche', 'Fiery Vermilion', 'WP4010', 'acrylic', '#B21B13', 'Paint Commons · current · army-painter-masterclass-swatches', '5816acec-27f9-407e-bc1e-fb96badca346'),
    ('the-army-painter', 'masterclass-john-blanche', 'Frostveil', 'WP4103', 'acrylic', '#1A5698', 'Paint Commons · current · army-painter-masterclass-swatches', 'e1b887f7-4df4-410e-b554-b6cd7341ce36'),
    ('the-army-painter', 'masterclass-john-blanche', 'Gladeshard', 'WP4120', 'acrylic', '#93B931', 'Paint Commons · current · army-painter-masterclass-swatches', 'd9206e23-280a-4763-b302-fb3f19f57bc0'),
    ('the-army-painter', 'masterclass-john-blanche', 'Grim Rust', 'WP4018', 'effect', '#3B230D', 'Paint Commons · current · army-painter-masterclass-swatches', '84095a09-606c-444c-85dd-e333a02af572'),
    ('the-army-painter', 'masterclass-john-blanche', 'Grimdark Shadow', 'WP4008', 'wash', '#3F4039', 'Paint Commons · current · army-painter-masterclass-swatches', 'd9789bc0-c43b-468e-8391-1c644115fd5c'),
    ('the-army-painter', 'masterclass-john-blanche', 'Grove Hollow Shade', 'WP4121', 'wash', '#394531', 'Paint Commons · current · army-painter-masterclass-swatches', '22f72daa-a8d0-4db5-94f8-d5752d52c2e4'),
    ('the-army-painter', 'masterclass-john-blanche', 'Hearthborn', 'WP4114', 'acrylic', '#EABB8B', 'Paint Commons · current · army-painter-masterclass-swatches', '8790a07e-fb68-4476-bc2f-d2a92b6f21f7'),
    ('the-army-painter', 'masterclass-john-blanche', 'Heavy Metal', 'WP4019', 'metallic', '#3C3C3B', 'Paint Commons · current · army-painter-masterclass-swatches', '7ae5f75e-e96e-456f-b95f-4ef827955d5e'),
    ('the-army-painter', 'masterclass-john-blanche', 'Iceborn', 'WP4104', 'acrylic', '#F3E0F4', 'Paint Commons · current · army-painter-masterclass-swatches', '0d86b134-04ff-476b-8ddc-7674ead0ba10'),
    ('the-army-painter', 'masterclass-john-blanche', 'Ironclad Grey', 'WP4002', 'acrylic', '#333438', 'Paint Commons · current · army-painter-masterclass-swatches', 'ba5b78ff-fd16-4dfd-a82c-1035b550ecff'),
    ('the-army-painter', 'masterclass-john-blanche', 'Ivory White', 'WP4001', 'acrylic', '#F6E3BE', 'Paint Commons · current · army-painter-masterclass-swatches', '3527f321-21bc-498e-92ab-8a0d305adbb6'),
    ('the-army-painter', 'masterclass-john-blanche', 'Midnight Olive', 'WP4012', 'acrylic', '#32352D', 'Paint Commons · current · army-painter-masterclass-swatches', '524306b4-c095-4713-9223-2c1adfebed32'),
    ('the-army-painter', 'masterclass-john-blanche', 'Moonbeam Yellow', 'WP4003', 'acrylic', '#F0B71D', 'Paint Commons · current · army-painter-masterclass-swatches', '9f486243-5e76-4c2b-9ed4-8de7b22ad173'),
    ('the-army-painter', 'masterclass-john-blanche', 'Moonpetal', 'WP4105', 'acrylic', '#AB5E76', 'Paint Commons · current · army-painter-masterclass-swatches', 'bbd0f80c-500b-4499-b916-c6498fe55a01'),
    ('the-army-painter', 'masterclass-john-blanche', 'Nightroot Shade', 'WP4112', 'wash', '#423A4D', 'Paint Commons · current · army-painter-masterclass-swatches', '6a8751a4-699a-40d0-8803-4cd422c34659'),
    ('the-army-painter', 'masterclass-john-blanche', 'Pine Hollow Shade', 'WP4111', 'wash', '#335554', 'Paint Commons · current · army-painter-masterclass-swatches', '6a240903-b1a6-4f93-8ab6-08d6eb79aacc'),
    ('the-army-painter', 'masterclass-john-blanche', 'Rootpath', 'WP4119', 'acrylic', '#605031', 'Paint Commons · current · army-painter-masterclass-swatches', 'fe0cc459-25c5-4297-95f1-10b56389f87b'),
    ('the-army-painter', 'masterclass-john-blanche', 'Ruddy Terra', 'WP4015', 'acrylic', '#82433B', 'Paint Commons · current · army-painter-masterclass-swatches', '25b5df79-17d0-464f-828d-fca9b893f5b4'),
    ('the-army-painter', 'masterclass-john-blanche', 'Shadow Thorn', 'WP4107', 'acrylic', '#1D425F', 'Paint Commons · current · army-painter-masterclass-swatches', '20288223-6aa0-433b-be49-30dad4477150'),
    ('the-army-painter', 'masterclass-john-blanche', 'Skyshard', 'WP4110', 'acrylic', '#DFEDEB', 'Paint Commons · current · army-painter-masterclass-swatches', '9bd0a215-ff6d-4aaa-ba91-acd6addd4fde'),
    ('the-army-painter', 'masterclass-john-blanche', 'Sunburst Ochre', 'WP4011', 'acrylic', '#714629', 'Paint Commons · current · army-painter-masterclass-swatches', '868aa0c1-29bc-4078-8b30-505ab52b40c8'),
    ('the-army-painter', 'masterclass-john-blanche', 'Sunpetal', 'WP4115', 'acrylic', '#F9DE33', 'Paint Commons · current · army-painter-masterclass-swatches', '1f3473cb-a6ce-4f51-92f3-45a8039f28ed'),
    ('the-army-painter', 'masterclass-john-blanche', 'Tainted Garden', 'WP4013', 'acrylic', '#3E3F2A', 'Paint Commons · current · army-painter-masterclass-swatches', 'f4c13239-ffd5-41be-9e34-79059fa02d76'),
    ('the-army-painter', 'masterclass-john-blanche', 'The Darkness', 'WP4000', 'acrylic', '#21242C', 'Paint Commons · current · army-painter-masterclass-swatches', 'd5588f6d-4d29-4284-892a-5d2013ad5b57'),
    ('the-army-painter', 'masterclass-john-blanche', 'Thicket Grove', 'WP4118', 'acrylic', '#6F6D40', 'Paint Commons · current · army-painter-masterclass-swatches', '239d44c0-14aa-42d6-8cd8-0edb43e773a3'),
    ('the-army-painter', 'masterclass-john-blanche', 'Turnbull Turquoise', 'WP4016', 'speedpaint', '#3A4B53', 'Paint Commons · current · army-painter-masterclass-swatches', '1263e5c4-4ed7-458d-a188-49527545cf9b'),
    ('the-army-painter', 'masterclass-john-blanche', 'Umberroot', 'WP4116', 'acrylic', '#56332A', 'Paint Commons · current · army-painter-masterclass-swatches', '475e2540-1896-4987-9b75-88037a3d7f6c'),
    ('the-army-painter', 'masterclass-john-blanche', 'Vineroot Shade', 'WP4122', 'wash', '#3D1E1B', 'Paint Commons · current · army-painter-masterclass-swatches', '66fee909-7d8a-4b59-b1a7-80b43180e7f2'),
    ('the-army-painter', 'masterclass-john-blanche', 'Voodoo Shade', 'WP4017', 'wash', '#51422B', 'Paint Commons · current · army-painter-masterclass-swatches', 'dc391b4f-dd2c-4fc2-ac56-bb26629ebe9b'),
    ('the-army-painter', 'masterclass-john-blanche', 'Warm Skin Shade', 'WP4007', 'wash', '#73563C', 'Paint Commons · current · army-painter-masterclass-swatches', 'ae33f208-0387-42c7-bba8-b04fc40445a0'),
    ('the-army-painter', 'speedpaint-original', 'Absolution Green', null, 'speedpaint', '#22311F', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd024b273-22bb-426c-b7af-b280fb2a736a'),
    ('the-army-painter', 'speedpaint-original', 'Blood Red', null, 'speedpaint', '#A8141F', 'Paint Commons · discontinued · arcturus-miniature-paints', '6885ccb5-c22c-49d2-992f-710f30530709'),
    ('the-army-painter', 'speedpaint-original', 'Camo Cloak', null, 'speedpaint', '#536639', 'Paint Commons · discontinued · arcturus-miniature-paints', 'db88fa32-3eca-4c4a-9b2c-162c19fc591e'),
    ('the-army-painter', 'speedpaint-original', 'Cloudburst Blue', null, 'speedpaint', '#364653', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a2182993-f690-42e8-9132-127a43bfd67d'),
    ('the-army-painter', 'speedpaint-original', 'Crusader Skin', null, 'speedpaint', '#D28D57', 'Paint Commons · discontinued · arcturus-miniature-paints', '6494fa8e-8ba6-4303-8419-dad14d4438ee'),
    ('the-army-painter', 'speedpaint-original', 'Dark Wood', null, 'speedpaint', '#3A2415', 'Paint Commons · discontinued · arcturus-miniature-paints', '87f17f3b-1b7e-407d-bc3b-efaaaa1312dc'),
    ('the-army-painter', 'speedpaint-original', 'Fire Giant Orange', null, 'speedpaint', '#BE3F20', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b3952187-4755-4525-abc5-48ede22f1c41'),
    ('the-army-painter', 'speedpaint-original', 'Gravelord Grey', null, 'speedpaint', '#29292B', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fcff2162-267c-4b83-a1a9-c7e5859eda9a'),
    ('the-army-painter', 'speedpaint-original', 'Grim Black', null, 'speedpaint', '#191915', 'Paint Commons · discontinued · arcturus-miniature-paints', '8115b8d1-ad11-433b-a247-9a1980fb2764'),
    ('the-army-painter', 'speedpaint-original', 'Hardened Leather', null, 'speedpaint', '#68461F', 'Paint Commons · discontinued · arcturus-miniature-paints', '864055e2-998b-4cd2-b54a-50e09c111c71'),
    ('the-army-painter', 'speedpaint-original', 'Highlord Blue', null, 'speedpaint', '#2A4974', 'Paint Commons · discontinued · arcturus-miniature-paints', '13403235-ce7c-45a0-9371-2b225b3a994f'),
    ('the-army-painter', 'speedpaint-original', 'Hive Dweller Purple', null, 'speedpaint', '#3E2561', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f68001fd-27e7-4d74-a4d9-800f89ab9372'),
    ('the-army-painter', 'speedpaint-original', 'Holy White', null, 'speedpaint', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ebd40af8-c92a-436f-931c-239ed3b1d4bc'),
    ('the-army-painter', 'speedpaint-original', 'Magic Blue', null, 'speedpaint', '#116DAC', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c1f45754-8f06-4faf-b37e-e155774a2440'),
    ('the-army-painter', 'speedpaint-original', 'Malignent Green', null, 'speedpaint', '#B2B886', 'Paint Commons · discontinued · arcturus-miniature-paints', 'bf3e4169-5486-4c65-9c08-df6eea97d702'),
    ('the-army-painter', 'speedpaint-original', 'Orc Skin', null, 'speedpaint', '#2D5B2F', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd39168a4-ca91-4a90-892e-9cab6f08797a'),
    ('the-army-painter', 'speedpaint-original', 'Pallid Bone', null, 'speedpaint', '#CBC295', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c0c3ba06-07b3-416a-82a7-acc9ddd41c89'),
    ('the-army-painter', 'speedpaint-original', 'Plasmatic Bolt', null, 'speedpaint', '#00816C', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c76387b9-66b0-406d-909b-cec534e801f6'),
    ('the-army-painter', 'speedpaint-original', 'Purple Alchemy', null, 'speedpaint', '#8D335C', 'Paint Commons · discontinued · arcturus-miniature-paints', '0b300a88-8087-483b-b6df-1b0682bdb770')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('the-army-painter', 'speedpaint-original', 'Runic Grey', null, 'speedpaint', '#566E7E', 'Paint Commons · discontinued · arcturus-miniature-paints', '58dee99e-aa2d-4af2-8934-d837157470d4'),
    ('the-army-painter', 'speedpaint-original', 'Sand Golem', null, 'speedpaint', '#BA9029', 'Paint Commons · discontinued · arcturus-miniature-paints', '79b5fb74-5411-42ff-9667-9a3213f750b6'),
    ('the-army-painter', 'speedpaint-original', 'Slaughter Red', null, 'speedpaint', '#7B191B', 'Paint Commons · discontinued · arcturus-miniature-paints', '28616199-be1d-41dc-b184-4ab04a6d036d'),
    ('the-army-painter', 'speedpaint-original', 'Speedpaint Medium', null, 'speedpaint', '#EFEFEF', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b405d4ad-57ca-4cd5-81fd-a93eeeee943b'),
    ('the-army-painter', 'speedpaint-original', 'Zealot Yellow', null, 'speedpaint', '#F1D12F', 'Paint Commons · discontinued · arcturus-miniature-paints', 'facebaad-1c4f-442b-b753-13d239462d7e'),
    ('the-army-painter', 'speedpaint-2-0', 'Absolution Green', 'WP2007', 'speedpaint', '#0C4720', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'ad8015e6-b75f-48c9-8210-4969704127de'),
    ('the-army-painter', 'speedpaint-2-0', 'Aged Hide', 'WP2036', 'speedpaint', '#DD6D4F', 'Paint Commons · current · army-painter-speedpaint-2-chart', '100a5d91-3d83-41be-bd65-ec80190af28e'),
    ('the-army-painter', 'speedpaint-2-0', 'Algae Green', 'WP2045', 'speedpaint', '#98AF52', 'Paint Commons · current · army-painter-speedpaint-2-chart', '9ca981e4-bb32-4df2-ae74-a44a1d7aad61'),
    ('the-army-painter', 'speedpaint-2-0', 'Ancient Honey', 'WP2060', 'speedpaint', '#F4C203', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'ea58b1a4-9d0e-4d5e-9042-f977224dbcc8'),
    ('the-army-painter', 'speedpaint-2-0', 'Ashen Stone', 'WP2025', 'speedpaint', '#B7C1C6', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'fab64c18-96ec-4569-addb-d00401e0a0a7'),
    ('the-army-painter', 'speedpaint-2-0', 'Aztec Gold', 'WP2075', 'speedpaint', '#D6DE46', 'Paint Commons · current · arcturus-miniature-paints', '0a382d3a-fb2c-43b4-a890-2dac4536085c'),
    ('the-army-painter', 'speedpaint-2-0', 'Battleship Grey', 'WP2024', 'speedpaint', '#BBCED7', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'c8d7c50c-29f5-48ca-a816-31cbee99dc8a'),
    ('the-army-painter', 'speedpaint-2-0', 'Beowulf Blue', 'WP2049', 'speedpaint', '#003F88', 'Paint Commons · current · army-painter-speedpaint-2-chart', '7968e141-af6e-4658-bcfe-017e3f3f85a5'),
    ('the-army-painter', 'speedpaint-2-0', 'Blinding Light', 'WP2076', 'speedpaint', '#FFFFFF', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'f067101f-aed4-4daf-b4eb-351fc16ece9d'),
    ('the-army-painter', 'speedpaint-2-0', 'Blood Red', 'WP2010', 'speedpaint', '#E92E09', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'a6464c53-e1a1-4527-a50a-2fe9139455ca'),
    ('the-army-painter', 'speedpaint-2-0', 'Bony Matter', 'WP2039', 'speedpaint', '#B79672', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'd2e70f43-d15d-4244-811d-0cd8573817f9'),
    ('the-army-painter', 'speedpaint-2-0', 'Brazen Copper', 'WP2073', 'speedpaint', '#B7695C', 'Paint Commons · current · arcturus-miniature-paints', '5325014f-9f9c-43fe-bc77-cc516b208143'),
    ('the-army-painter', 'speedpaint-2-0', 'Bright Red', 'WP2058', 'speedpaint', '#ED593B', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'f6f9bfaa-ca93-4b97-a3f8-dc941251e93c'),
    ('the-army-painter', 'speedpaint-2-0', 'Broadsword Silver', 'WP2030', 'speedpaint', '#777A7A', 'Paint Commons · current · arcturus-miniature-paints', '5eb7ddb2-5af3-42b5-8018-dea8fef7455b'),
    ('the-army-painter', 'speedpaint-2-0', 'Brownish Decay', 'WP2067', 'speedpaint', '#645520', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'dd9d38ea-4fd8-403b-83cb-0657bc49168c'),
    ('the-army-painter', 'speedpaint-2-0', 'Burnished Red', 'WP2083', 'speedpaint', '#653A2E', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'a6bf8a74-129e-4a41-903f-1166ee12cdd0'),
    ('the-army-painter', 'speedpaint-2-0', 'Burnt Moss', 'WP2026', 'speedpaint', '#495C50', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'a5a54880-b870-47df-8732-9e8aab0b734c'),
    ('the-army-painter', 'speedpaint-2-0', 'Camo Cloak', 'WP2008', 'speedpaint', '#557237', 'Paint Commons · current · army-painter-speedpaint-2-chart', '96467144-7043-427f-a1f2-953eef2361f4'),
    ('the-army-painter', 'speedpaint-2-0', 'Caribbean Ocean', 'WP2046', 'speedpaint', '#00ADBE', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'd74016fa-f9bf-41f9-a5c8-627430b0ea76'),
    ('the-army-painter', 'speedpaint-2-0', 'Carmine Dragon', 'WP2055', 'speedpaint', '#E82E5B', 'Paint Commons · current · army-painter-speedpaint-2-chart', '0331f7a7-9e83-4b67-95c5-0373d94a68af'),
    ('the-army-painter', 'speedpaint-2-0', 'Charming Chartreuse', 'WP2048', 'speedpaint', '#D6DD34', 'Paint Commons · current · army-painter-speedpaint-2-chart', '782b0a97-c37c-44b6-9857-313e5a0032f3'),
    ('the-army-painter', 'speedpaint-2-0', 'Cloudburst Blue', 'WP2022', 'speedpaint', '#38415A', 'Paint Commons · current · army-painter-speedpaint-2-chart', '246a49c5-04c5-4257-b94f-4f43d09d4e13'),
    ('the-army-painter', 'speedpaint-2-0', 'Crusader Skin', 'WP2004', 'speedpaint', '#F6AA7D', 'Paint Commons · current · army-painter-speedpaint-2-chart', '2fe3e541-d275-443e-86b8-3b6c8eb98c71'),
    ('the-army-painter', 'speedpaint-2-0', 'Dark Wood', 'WP2005', 'speedpaint', '#452B0B', 'Paint Commons · current · army-painter-speedpaint-2-chart', '13a9079c-dca5-4b26-8fc3-86b2b79510a0'),
    ('the-army-painter', 'speedpaint-2-0', 'Desolate Brown', 'WP2040', 'speedpaint', '#777237', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'a23e79fc-7a71-4531-9bcd-1f5f0e150431'),
    ('the-army-painter', 'speedpaint-2-0', 'Dusk Red', 'WP2054', 'speedpaint', '#703C3B', 'Paint Commons · current · army-painter-speedpaint-2-chart', '98135c73-0380-415d-82f1-344c8fd6f656'),
    ('the-army-painter', 'speedpaint-2-0', 'Enchanted Steel', 'WP2072', 'speedpaint', '#889DA5', 'Paint Commons · current · arcturus-miniature-paints', '6763d798-34b9-4b62-bc84-f7d4009e89ab'),
    ('the-army-painter', 'speedpaint-2-0', 'Familiar Pink', 'WP2033', 'speedpaint', '#E02A88', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'a4013c66-c43d-47f2-8522-16327264f9ff'),
    ('the-army-painter', 'speedpaint-2-0', 'Fire Drake', 'WP2062', 'speedpaint', '#CB6C3F', 'Paint Commons · current · army-painter-speedpaint-2-chart', '99b9ab3f-5d71-486e-a4d7-b3e72edc22a4'),
    ('the-army-painter', 'speedpaint-2-0', 'Fire Giant Orange', 'WP2017', 'speedpaint', '#F17A1A', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'fe294f0f-2e35-48ec-8112-313be2a34db0'),
    ('the-army-painter', 'speedpaint-2-0', 'Forest Sprite', 'WP2044', 'speedpaint', '#6AA343', 'Paint Commons · current · army-painter-speedpaint-2-chart', '04595e45-8c42-490a-a18d-48289d310b4f'),
    ('the-army-painter', 'speedpaint-2-0', 'Ghillie Dew', 'WP2042', 'speedpaint', '#8BBD0D', 'Paint Commons · current · army-painter-speedpaint-2-chart', '8c009483-c78d-40f5-be4c-f150c99d1253'),
    ('the-army-painter', 'speedpaint-2-0', 'Ghoul Green', 'WP2047', 'speedpaint', '#3BAE66', 'Paint Commons · current · army-painter-speedpaint-2-chart', '770952da-63a2-4bb3-84fe-006a25a55e76'),
    ('the-army-painter', 'speedpaint-2-0', 'Glittering Loot', 'WP2070', 'speedpaint', '#E5B100', 'Paint Commons · current · arcturus-miniature-paints', '354e567d-6bb4-4370-a71d-e6b4466c3e6a'),
    ('the-army-painter', 'speedpaint-2-0', 'Goddess Glow', 'WP2038', 'speedpaint', '#9C5651', 'Paint Commons · current · army-painter-speedpaint-2-chart', '05062fec-4d76-4291-add3-a836c6f20812'),
    ('the-army-painter', 'speedpaint-2-0', 'Golden Armour', 'WP2069', 'speedpaint', '#C57C00', 'Paint Commons · current · arcturus-miniature-paints', '3366371d-b982-4c81-8830-293d1aff1b69'),
    ('the-army-painter', 'speedpaint-2-0', 'Gravelord Grey', 'WP2002', 'speedpaint', '#43464A', 'Paint Commons · current · army-painter-speedpaint-2-chart', '7b7f7528-fee5-4a31-ae84-144350a128dd'),
    ('the-army-painter', 'speedpaint-2-0', 'Grim Black', 'WP2001', 'speedpaint', '#000000', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'bc138115-7d6e-4826-96f6-986cc88d76a8'),
    ('the-army-painter', 'speedpaint-2-0', 'Gunner Camo', 'WP2043', 'speedpaint', '#2C523E', 'Paint Commons · current · army-painter-speedpaint-2-chart', '34fbbc5d-33a8-448c-aeb6-ed6451a3e998'),
    ('the-army-painter', 'speedpaint-2-0', 'Hardened Leather', 'WP2023', 'speedpaint', '#945201', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'f328b601-ac8d-49c9-9c72-315e8db08aec'),
    ('the-army-painter', 'speedpaint-2-0', 'Highlord Blue', 'WP2015', 'speedpaint', '#005587', 'Paint Commons · current · army-painter-speedpaint-2-chart', '01242139-9229-402e-ad54-bf8114a9af5d'),
    ('the-army-painter', 'speedpaint-2-0', 'Hive Dweller Purple', 'WP2018', 'speedpaint', '#523373', 'Paint Commons · current · army-painter-speedpaint-2-chart', '50f62d8f-896d-4a30-8df9-1d0d731663f4'),
    ('the-army-painter', 'speedpaint-2-0', 'Hoard Bronze', 'WP2074', 'speedpaint', '#EBC86E', 'Paint Commons · current · arcturus-miniature-paints', 'e95af878-600d-4b24-be4b-5c5314fa8e11'),
    ('the-army-painter', 'speedpaint-2-0', 'Holy White', 'WP2003', 'speedpaint', '#ECECEC', 'Paint Commons · current · army-painter-speedpaint-2-chart', '578ef913-12ba-4d72-b328-f9c4c1986846'),
    ('the-army-painter', 'speedpaint-2-0', 'Hoplite Gold', 'WP2028', 'speedpaint', '#FECA03', 'Paint Commons · current · arcturus-miniature-paints', '954e7835-5257-414b-b07a-bca873fbd196'),
    ('the-army-painter', 'speedpaint-2-0', 'Howling Sand', 'WP2077', 'speedpaint', '#D1D6B8', 'Paint Commons · current · army-painter-speedpaint-2-chart', '41c53d02-2a94-4df6-aeaa-1543ba8b8cbd'),
    ('the-army-painter', 'speedpaint-2-0', 'Lizardfolk Cyan', 'WP2082', 'speedpaint', '#339DA3', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'c1b17ec5-11bc-40cd-9d6e-a935d14f4200'),
    ('the-army-painter', 'speedpaint-2-0', 'Maggot Skin', 'WP2079', 'speedpaint', '#CCCF60', 'Paint Commons · current · army-painter-speedpaint-2-chart', '741b6517-6fc5-4904-abb9-1e8707f7e7c9'),
    ('the-army-painter', 'speedpaint-2-0', 'Magic Blue', 'WP2014', 'speedpaint', '#007BB5', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'f9af8506-0959-4b25-8c18-88db5d9451ef'),
    ('the-army-painter', 'speedpaint-2-0', 'Maize Yellow', 'WP2059', 'speedpaint', '#FFDC00', 'Paint Commons · current · army-painter-speedpaint-2-chart', '7ed753fa-e2b3-4a9c-89e6-c5ac0312a8ff'),
    ('the-army-painter', 'speedpaint-2-0', 'Malignant Green', 'WP2011', 'speedpaint', '#CAD948', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'aa0349f2-8bdb-4053-a2ee-17aa01268188'),
    ('the-army-painter', 'speedpaint-2-0', 'Moody Mauve', 'WP2032', 'speedpaint', '#A24E81', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'b17e523c-545e-4f6d-b818-b7a55f4fb906'),
    ('the-army-painter', 'speedpaint-2-0', 'Moonlake Coral', 'WP2034', 'speedpaint', '#A93571', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'ac5fe5b5-ca4d-445c-9931-759343a87327'),
    ('the-army-painter', 'speedpaint-2-0', 'Mummified Grime', 'WP2078', 'speedpaint', '#645E42', 'Paint Commons · current · army-painter-speedpaint-2-chart', '38eaddee-571e-44bf-b05c-d5956455f816'),
    ('the-army-painter', 'speedpaint-2-0', 'Murder Scene', 'WP2057', 'speedpaint', '#6F2638', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'e77a418d-3fed-45e7-bd69-e9a5100abfd7'),
    ('the-army-painter', 'speedpaint-2-0', 'Noble Skin', 'WP2063', 'speedpaint', '#4C4837', 'Paint Commons · current · army-painter-speedpaint-2-chart', '4be53760-9434-4522-aff2-f9df5929a73c'),
    ('the-army-painter', 'speedpaint-2-0', 'Nuclear Sunrise', 'WP2061', 'speedpaint', '#EF6F1B', 'Paint Commons · current · army-painter-speedpaint-2-chart', '109d5962-8159-4064-bee1-ff6d44a8c96f'),
    ('the-army-painter', 'speedpaint-2-0', 'Occultist Cloak', 'WP2027', 'speedpaint', '#2E2F3B', 'Paint Commons · current · army-painter-speedpaint-2-chart', '0e586397-1ac6-4824-a6bf-f91f16d1bd4b'),
    ('the-army-painter', 'speedpaint-2-0', 'Ochre Clay', 'WP2066', 'speedpaint', '#B4A40B', 'Paint Commons · current · army-painter-speedpaint-2-chart', '07b468b4-7598-44db-909d-88d592f8b5d4'),
    ('the-army-painter', 'speedpaint-2-0', 'Orc Skin', 'WP2009', 'speedpaint', '#198220', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'c4de1867-f18b-4510-9031-ec11b19c835f'),
    ('the-army-painter', 'speedpaint-2-0', 'Pallid Bone', 'WP2006', 'speedpaint', '#E8D398', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'dcc85ffc-7b65-4d29-94f4-31c361b0492b'),
    ('the-army-painter', 'speedpaint-2-0', 'Pastel Indigo', 'WP2088', 'speedpaint', '#9FC1E4', 'Paint Commons · current · army-painter-speedpaint-2-chart', '282dc900-c000-479e-b58a-a180bf7eeca0'),
    ('the-army-painter', 'speedpaint-2-0', 'Pastel Lavender', 'WP2087', 'speedpaint', '#D9C4DE', 'Paint Commons · current · army-painter-speedpaint-2-chart', '2b0fea48-a9d1-4f22-91d8-8e46b6e392d8'),
    ('the-army-painter', 'speedpaint-2-0', 'Pastel Salmon', 'WP2085', 'speedpaint', '#FBC89B', 'Paint Commons · current · army-painter-speedpaint-2-chart', '11ea7947-4787-403a-8bc0-23d47ddd72a5'),
    ('the-army-painter', 'speedpaint-2-0', 'Pastel Seafoam', 'WP2089', 'speedpaint', '#B9DFD1', 'Paint Commons · current · army-painter-speedpaint-2-chart', '36d54bb7-3ea8-4cfe-a785-81aaee337597'),
    ('the-army-painter', 'speedpaint-2-0', 'Pastel Yellow', 'WP2084', 'speedpaint', '#FFEB7B', 'Paint Commons · current · army-painter-speedpaint-2-chart', '3ab9bdf1-1783-409c-9932-71146d0c6775'),
    ('the-army-painter', 'speedpaint-2-0', 'Peachy Flesh', 'WP2037', 'speedpaint', '#F7A86A', 'Paint Commons · current · army-painter-speedpaint-2-chart', '4dff2d1f-cc0b-4b1c-97ad-a6c92932dced'),
    ('the-army-painter', 'speedpaint-2-0', 'Periwinkle Purple', 'WP2035', 'speedpaint', '#56539E', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'd5d4ffc8-85f7-4e7d-885f-e6232b2e46be'),
    ('the-army-painter', 'speedpaint-2-0', 'Plasmatic Bolt', 'WP2019', 'speedpaint', '#49B9AF', 'Paint Commons · current · arcturus-miniature-paints', '56885761-19a1-458e-a251-4fc6376a0fb0'),
    ('the-army-painter', 'speedpaint-2-0', 'Polished Silver', 'WP2071', 'speedpaint', '#EFF0F0', 'Paint Commons · current · arcturus-miniature-paints', '86312879-dd51-4481-b232-0c04a6e98083'),
    ('the-army-painter', 'speedpaint-2-0', 'Poppy Red', 'WP2056', 'speedpaint', '#CF4439', 'Paint Commons · current · army-painter-speedpaint-2-chart', '516239fc-38f6-427d-9dff-38ed266b2bdc'),
    ('the-army-painter', 'speedpaint-2-0', 'Princess Pink', 'WP2086', 'speedpaint', '#EAA2B7', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'ccb92de8-a402-44b4-92ee-5f655286a216'),
    ('the-army-painter', 'speedpaint-2-0', 'Purple Alchemy', 'WP2021', 'speedpaint', '#AF3B6C', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'd6326562-2398-4397-8b74-87ebedf021e8'),
    ('the-army-painter', 'speedpaint-2-0', 'Purple Swarm', 'WP2031', 'speedpaint', '#63308A', 'Paint Commons · current · army-painter-speedpaint-2-chart', '864ada66-2eb7-4659-be72-d34b24cd9152'),
    ('the-army-painter', 'speedpaint-2-0', 'Raging Sea', 'WP2053', 'speedpaint', '#009AAA', 'Paint Commons · current · army-painter-speedpaint-2-chart', '7683ad95-b03b-4bfd-aa3d-5610a0fbc95f')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('the-army-painter', 'speedpaint-2-0', 'Rigor Mortis', 'WP2080', 'speedpaint', '#ADB270', 'Paint Commons · current · army-painter-speedpaint-2-chart', '31c4c8e3-5b9b-4d22-a91f-9503ceec6f11'),
    ('the-army-painter', 'speedpaint-2-0', 'Royal Robes', 'WP2050', 'speedpaint', '#3869AF', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'a3370b0c-b5eb-4fbd-b9e2-b6039cdc9b45'),
    ('the-army-painter', 'speedpaint-2-0', 'Ruddy Fur', 'WP2065', 'speedpaint', '#A1491E', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'cd9d206a-9944-43f6-ad2d-5ac56cb7dd24'),
    ('the-army-painter', 'speedpaint-2-0', 'Runic Grey', 'WP2016', 'speedpaint', '#537A8C', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'db65ffb9-7682-4c83-9a56-f2c1907d683b'),
    ('the-army-painter', 'speedpaint-2-0', 'Sand Golem', 'WP2020', 'speedpaint', '#CF9800', 'Paint Commons · current · army-painter-speedpaint-2-chart', '52844136-5bbe-4a49-98a9-f73949b44e66'),
    ('the-army-painter', 'speedpaint-2-0', 'Satchel Brown', 'WP2068', 'speedpaint', '#5C382A', 'Paint Commons · current · army-painter-speedpaint-2-chart', '2775170f-8f8e-47f5-a15c-448cd9c7fe7d'),
    ('the-army-painter', 'speedpaint-2-0', 'Shamrock Green', 'WP2041', 'speedpaint', '#5AAF24', 'Paint Commons · current · army-painter-speedpaint-2-chart', '6a0a9014-28db-46ae-962a-70247a824142'),
    ('the-army-painter', 'speedpaint-2-0', 'Slaughter Red', 'WP2012', 'speedpaint', '#9E1123', 'Paint Commons · current · army-painter-speedpaint-2-chart', '79ec51fd-6252-46c6-bef7-d0c06b2ac185'),
    ('the-army-painter', 'speedpaint-2-0', 'Speedpaint Medium', 'WP2000', 'medium', '#FFFFFF', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'ba5ff3c3-e453-4d98-8c88-f2e2fb51c198'),
    ('the-army-painter', 'speedpaint-2-0', 'Talos Bronze', 'WP2029', 'speedpaint', '#DE7A55', 'Paint Commons · current · arcturus-miniature-paints', 'c8bc73e9-1c2c-4925-a1cc-e4055b7d9cfd'),
    ('the-army-painter', 'speedpaint-2-0', 'Thunderbird Blue', 'WP2081', 'speedpaint', '#62BD9E', 'Paint Commons · current · army-painter-speedpaint-2-chart', '84e51706-ed01-4bd1-a7a4-553ec0855a7f'),
    ('the-army-painter', 'speedpaint-2-0', 'Tidal Wave', 'WP2052', 'speedpaint', '#007BBF', 'Paint Commons · current · army-painter-speedpaint-2-chart', '5b882470-f991-43b8-aa99-ec343191a316'),
    ('the-army-painter', 'speedpaint-2-0', 'Tyrian Navy', 'WP2051', 'speedpaint', '#243F4E', 'Paint Commons · current · army-painter-speedpaint-2-chart', '24961700-c5b8-40a0-ae8d-cb96ab92184a'),
    ('the-army-painter', 'speedpaint-2-0', 'Warrior Skin', 'WP2064', 'speedpaint', '#A67251', 'Paint Commons · current · army-painter-speedpaint-2-chart', '3298756c-87c3-4400-a12a-a2b745f22e7e'),
    ('the-army-painter', 'speedpaint-2-0', 'Zealot Yellow', 'WP2013', 'speedpaint', '#FEC800', 'Paint Commons · current · army-painter-speedpaint-2-chart', 'e83b5e26-7ecd-4c01-88ac-e88f26e535df'),
    ('the-army-painter', 'warpaints-original', 'Abomination Gore', 'WP1401', 'acrylic', '#A32F26', 'Paint Commons · discontinued · arcturus-miniature-paints', 'cafc3948-9795-4ba8-ab0d-dcb928273839'),
    ('the-army-painter', 'warpaints-original', 'Alien Purple', 'WP1128', 'acrylic', '#462D59', 'Paint Commons · discontinued · arcturus-miniature-paints', 'aea05248-01ef-4b16-990a-f5d97b1f841e'),
    ('the-army-painter', 'warpaints-original', 'Angel Green', 'WP1112', 'acrylic', '#0F3515', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b162ca4a-f02f-47c2-8044-4bd395d543d8'),
    ('the-army-painter', 'warpaints-original', 'Arid Earth', 'WP1402', 'acrylic', '#FDEDC7', 'Paint Commons · discontinued · arcturus-miniature-paints', '21f6179a-e62b-40bd-ad09-b1fd8a285819'),
    ('the-army-painter', 'warpaints-original', 'Army Green', 'WP1110', 'acrylic', '#747260', 'Paint Commons · discontinued · arcturus-miniature-paints', '2353b2c8-c090-4910-b054-dc68f08b29df'),
    ('the-army-painter', 'warpaints-original', 'Ash Grey', 'WP1117', 'acrylic', '#95959F', 'Paint Commons · discontinued · arcturus-miniature-paints', '175042dc-a7fb-4c5f-976f-ce732d8c26ef'),
    ('the-army-painter', 'warpaints-original', 'Babe Blonde', 'WP1403', 'acrylic', '#FBDC04', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a78c1f79-02d3-4441-8be9-b5c20a54b4d4'),
    ('the-army-painter', 'warpaints-original', 'Banshee Brown', 'WP1404', 'acrylic', '#BFA59B', 'Paint Commons · discontinued · arcturus-miniature-paints', '79888595-2a1e-4300-919d-1436b47b943b'),
    ('the-army-painter', 'warpaints-original', 'Barbarian Flesh', 'WP1126', 'acrylic', '#E38C7F', 'Paint Commons · discontinued · arcturus-miniature-paints', '8dc46c20-5e89-42f4-89dd-0676d6c235d7'),
    ('the-army-painter', 'warpaints-original', 'Bright Gold', 'WP1144', 'acrylic', '#BB8702', 'Paint Commons · discontinued · arcturus-miniature-paints', '4d8a0690-f18f-41fb-8232-42d5a609f5e4'),
    ('the-army-painter', 'warpaints-original', 'Castle Grey', 'WP1407', 'acrylic', '#8D887F', 'Paint Commons · discontinued · arcturus-miniature-paints', '66a8f415-bd50-44ee-978d-e674955c0a8c'),
    ('the-army-painter', 'warpaints-original', 'Centaur Skin', 'WP1408', 'acrylic', '#E3B1A5', 'Paint Commons · discontinued · arcturus-miniature-paints', '45dade0b-f8af-477f-912a-bf392559cee5'),
    ('the-army-painter', 'warpaints-original', 'Chaotic Red', 'WP1142', 'acrylic', '#6F1D06', 'Paint Commons · discontinued · arcturus-miniature-paints', '971f1846-31f1-4ad2-b84f-43f14c26ba16'),
    ('the-army-painter', 'warpaints-original', 'Combat Fatigues', 'WP1409', 'acrylic', '#868E59', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f327bea8-e5df-4256-b7af-89a5f3f7ba87'),
    ('the-army-painter', 'warpaints-original', 'Commando Green', 'WP1410', 'acrylic', '#847F37', 'Paint Commons · discontinued · arcturus-miniature-paints', '249db0fc-dc52-4343-bde9-e39f73762b2e'),
    ('the-army-painter', 'warpaints-original', 'Corpse Pale', 'WP1411', 'acrylic', '#EFD0AF', 'Paint Commons · discontinued · arcturus-miniature-paints', '96f5313b-e599-4ec5-8c68-2bc684b334c8'),
    ('the-army-painter', 'warpaints-original', 'Crusted Sore', 'WP1412', 'acrylic', '#843046', 'Paint Commons · discontinued · arcturus-miniature-paints', '8b95e6ab-2511-46fe-b141-f36188eb5d6d'),
    ('the-army-painter', 'warpaints-original', 'Crypt Wraith', 'WP1413', 'acrylic', '#5D5F4D', 'Paint Commons · discontinued · arcturus-miniature-paints', '7083a0e3-82a3-4062-8b1a-4a4739b6f98f'),
    ('the-army-painter', 'warpaints-original', 'Crystal Blue', 'WP1114', 'acrylic', '#2579BB', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fd54e5d5-84ca-4e49-a221-1a2129de2ecf'),
    ('the-army-painter', 'warpaints-original', 'Cultist Robe', 'WP1414', 'acrylic', '#787164', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e8cbfbc3-fa7c-4791-b796-43f7dcfcacca'),
    ('the-army-painter', 'warpaints-original', 'Daemonic Yellow', 'WP1107', 'acrylic', '#F8BF3E', 'Paint Commons · discontinued · arcturus-miniature-paints', '0c6c541f-5ef1-4f91-bebb-545616457d7b'),
    ('the-army-painter', 'warpaints-original', 'Dark Sky', 'WP1415', 'acrylic', '#314F5E', 'Paint Commons · discontinued · arcturus-miniature-paints', '6e136e10-23dd-4dda-a2d4-90f8ea80cb95'),
    ('the-army-painter', 'warpaints-original', 'Dark Stone', 'WP1425', 'acrylic', '#49383C', 'Paint Commons · discontinued · arcturus-miniature-paints', 'bc7be87c-7297-491f-a7e0-9065a46661d8'),
    ('the-army-painter', 'warpaints-original', 'Deep Blue', 'WP1116', 'acrylic', '#0E4E76', 'Paint Commons · discontinued · arcturus-miniature-paints', 'bcbbb897-6322-4f4e-85dd-cbcf3bf2cb2c'),
    ('the-army-painter', 'warpaints-original', 'Desert Yellow', 'WP1121', 'acrylic', '#D7955A', 'Paint Commons · discontinued · arcturus-miniature-paints', '9d80f1cc-bb53-42da-b312-49af406befac'),
    ('the-army-painter', 'warpaints-original', 'Dirt Spatter', 'WP1416', 'acrylic', '#603920', 'Paint Commons · discontinued · arcturus-miniature-paints', '63c53635-8eb5-4b9f-8b08-01384cacaac9'),
    ('the-army-painter', 'warpaints-original', 'Disgusting Slime', 'WP1477', 'acrylic', '#CBB503', 'Paint Commons · discontinued · arcturus-miniature-paints', '44867a95-3d61-4f03-9f3e-712477a8bb46'),
    ('the-army-painter', 'warpaints-original', 'Dragon Red', 'WP1105', 'acrylic', '#B91130', 'Paint Commons · discontinued · arcturus-miniature-paints', '8f8e23b6-8be4-4eb5-acb3-ed65846b5b5e'),
    ('the-army-painter', 'warpaints-original', 'Drake Tooth', 'WP1417', 'acrylic', '#D5D2BD', 'Paint Commons · discontinued · arcturus-miniature-paints', '88e52e01-536b-4074-97c0-d248613f4b2f'),
    ('the-army-painter', 'warpaints-original', 'Dry Rust', 'WP1479', 'acrylic', '#E74F35', 'Paint Commons · discontinued · arcturus-miniature-paints', '93236dd2-2d76-4ea7-94d7-36e795f1c0f0'),
    ('the-army-painter', 'warpaints-original', 'Dungeon Grey', 'WP1418', 'acrylic', '#676B70', 'Paint Commons · discontinued · arcturus-miniature-paints', '8f715c5e-7668-4bcb-9223-4e6449353664'),
    ('the-army-painter', 'warpaints-original', 'Electric Blue', 'WP1113', 'acrylic', '#5288B8', 'Paint Commons · discontinued · arcturus-miniature-paints', '64376c87-8240-400f-a2e9-c9e211041f96'),
    ('the-army-painter', 'warpaints-original', 'Elemental Bolt', 'WP1419', 'acrylic', '#158E76', 'Paint Commons · discontinued · arcturus-miniature-paints', '09662de8-cec8-4f5c-ae6b-4e4008968414'),
    ('the-army-painter', 'warpaints-original', 'Elf Green', 'WP1420', 'acrylic', '#4B5212', 'Paint Commons · discontinued · arcturus-miniature-paints', '9acce2f4-ad33-46fd-84c7-0e3d68feb42a'),
    ('the-army-painter', 'warpaints-original', 'Elven Flesh', 'WP1421', 'acrylic', '#F9BE94', 'Paint Commons · discontinued · arcturus-miniature-paints', '29cc78cc-020f-4cc2-b961-3e7c5c6722a4'),
    ('the-army-painter', 'warpaints-original', 'Field Grey', 'WP1481', 'acrylic', '#7D807B', 'Paint Commons · discontinued · arcturus-miniature-paints', 'cc74ced8-9899-4022-9d5c-0263e1b568e0'),
    ('the-army-painter', 'warpaints-original', 'Filthy Cape', 'WP1424', 'acrylic', '#7D785A', 'Paint Commons · discontinued · arcturus-miniature-paints', 'afd712ce-7605-4712-920a-ce040129a45f'),
    ('the-army-painter', 'warpaints-original', 'Fire Lizard', 'WP1426', 'acrylic', '#F07000', 'Paint Commons · discontinued · arcturus-miniature-paints', '3398f48c-35f2-4b83-8d72-a3957d7cf51e'),
    ('the-army-painter', 'warpaints-original', 'Fog Grey', 'WP1427', 'acrylic', '#7A97B1', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b344241f-43de-43be-baad-554b411f3445'),
    ('the-army-painter', 'warpaints-original', 'Fur Brown', 'WP1122', 'acrylic', '#A13A0F', 'Paint Commons · discontinued · arcturus-miniature-paints', '42898eb1-2929-4dc3-a14e-efd5f45d912c'),
    ('the-army-painter', 'warpaints-original', 'Glistening Blood', 'WP1476', 'acrylic', '#B3082D', 'Paint Commons · discontinued · arcturus-miniature-paints', 'bd82301a-4e51-4b69-a61f-e336e5057721'),
    ('the-army-painter', 'warpaints-original', 'Gloss Varnish', 'WP1473', 'acrylic', '#F7F7F7', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd91b2de1-4711-41d4-b1d6-7e4ff3525bd3'),
    ('the-army-painter', 'warpaints-original', 'Goblin Green', 'WP1109', 'acrylic', '#338E46', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a6365f79-82a1-4c65-a46f-c1c8afd5b56b'),
    ('the-army-painter', 'warpaints-original', 'Gorgon Hide', 'WP1428', 'acrylic', '#CFD7E7', 'Paint Commons · discontinued · arcturus-miniature-paints', '3266a378-9f46-4d94-91a3-1b85c887ff08'),
    ('the-army-painter', 'warpaints-original', 'Greedy Gold', 'WP1132', 'acrylic', '#CC7D00', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e1ce2797-e5c4-48c5-94b8-ce0558c469af'),
    ('the-army-painter', 'warpaints-original', 'Greenskin', 'WP1111', 'acrylic', '#04662B', 'Paint Commons · discontinued · arcturus-miniature-paints', '72e9fdec-0bd0-4180-b694-818975bdddb7'),
    ('the-army-painter', 'warpaints-original', 'Griffon Blue', 'WP1429', 'acrylic', '#20477A', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f8bab502-0fea-440f-b031-c6e139819adb'),
    ('the-army-painter', 'warpaints-original', 'Grimoire Purple', 'WP1444', 'acrylic', '#724860', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ea77296b-c77d-44b5-967d-36fd0b51ce17'),
    ('the-army-painter', 'warpaints-original', 'Gun Metal', 'WP1131', 'acrylic', '#7E7C7B', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd6bf7e29-c95e-4e33-b397-1d6065ed0e87'),
    ('the-army-painter', 'warpaints-original', 'Hardened Carapace', 'WP1430', 'acrylic', '#44453B', 'Paint Commons · discontinued · arcturus-miniature-paints', '823bc105-c476-4b3e-a365-60add131716f'),
    ('the-army-painter', 'warpaints-original', 'Hemp Rope', 'WP1431', 'acrylic', '#977C3A', 'Paint Commons · discontinued · arcturus-miniature-paints', '561579b0-cc7b-464f-8461-a9d49637929a'),
    ('the-army-painter', 'warpaints-original', 'Hydra Turqoise', 'WP1141', 'acrylic', '#1E939C', 'Paint Commons · discontinued · arcturus-miniature-paints', '6beba0ed-ac58-42aa-ade8-c19f52ce44f7'),
    ('the-army-painter', 'warpaints-original', 'Ice Storm', 'WP1432', 'acrylic', '#3BA0CB', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e8ae12df-d002-40aa-af03-048e4d3ae2af'),
    ('the-army-painter', 'warpaints-original', 'Jungle Green', 'WP1433', 'acrylic', '#8EA901', 'Paint Commons · discontinued · arcturus-miniature-paints', '21d31acb-6718-4232-bc9a-cb19b50206c3'),
    ('the-army-painter', 'warpaints-original', 'Kobold Skin', 'WP1434', 'acrylic', '#D89D8F', 'Paint Commons · discontinued · arcturus-miniature-paints', '498e2319-52e2-47d2-a972-baae113164bf'),
    ('the-army-painter', 'warpaints-original', 'Kraken Skin', 'WP1435', 'acrylic', '#71BF87', 'Paint Commons · discontinued · arcturus-miniature-paints', '491399f8-43c3-4140-b1c6-0156096a466b'),
    ('the-army-painter', 'warpaints-original', 'Lava Orange', 'WP1106', 'acrylic', '#E24606', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fc2118c8-28f4-4035-918f-81cd8b564e00'),
    ('the-army-painter', 'warpaints-original', 'Leather Brown', 'WP1123', 'acrylic', '#7C4F10', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f4227d61-c314-44f6-8f30-a702a5c2f587'),
    ('the-army-painter', 'warpaints-original', 'Mars Red', 'WP1436', 'acrylic', '#D33830', 'Paint Commons · discontinued · arcturus-miniature-paints', '8dcda50c-1879-4dfe-ba19-34c8d1a9d349'),
    ('the-army-painter', 'warpaints-original', 'Matt Black', 'WP1101', 'acrylic', '#000000', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f4ee8548-6568-4d21-a538-daab977a1596'),
    ('the-army-painter', 'warpaints-original', 'Matt White', 'WP1102', 'acrylic', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', '5231d966-c50e-45f9-919c-9a4d4e72e439'),
    ('the-army-painter', 'warpaints-original-metallic', 'Azure Magic', null, 'metallic', '#005D78', 'Paint Commons · current · miniature-paints', 'd1ec0b58-f600-4374-99dc-1413e19a2c77'),
    ('the-army-painter', 'warpaints-original-metallic', 'Elven Armour', null, 'metallic', '#003D81', 'Paint Commons · current · miniature-paints', '294688a7-513a-4291-8b14-fe64425b00f3'),
    ('the-army-painter', 'warpaints-original-metallic', 'Evil Chrome', null, 'metallic', '#BA7A57', 'Paint Commons · current · army-painter-fanatic-equivalent', 'e1376596-1ab4-4c5a-a151-e49e63f64c29'),
    ('the-army-painter', 'warpaints-original-metallic', 'Gemstone', null, 'wash', '#C4262C', 'Paint Commons · current · army-painter-fanatic-equivalent', '8ee9e2a9-b9ed-4732-8bc8-c3c71b76a079')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('the-army-painter', 'warpaints-original-metallic', 'Glitter Green', null, 'metallic', '#3AA857', 'Paint Commons · current · army-painter-fanatic-equivalent', '17b372e4-6bb4-4e79-83af-06882b25015f'),
    ('the-army-painter', 'warpaints-original-metallic', 'Night Scales', null, 'metallic', '#312C2F', 'Paint Commons · current · miniature-paints', '800f46ae-fb7b-474b-bb2c-5c27a9222b8c'),
    ('the-army-painter', 'warpaints-original-metallic', 'Royal Purple', null, 'metallic', '#701B55', 'Paint Commons · current · miniature-paints', 'f897e020-776f-4cb1-aac9-f39846aafdf0'),
    ('the-army-painter', 'warpaints-original-metallic', 'Tainted Gold', null, 'metallic', '#938B57', 'Paint Commons · current · army-painter-fanatic-equivalent', '8862df3a-83fd-44c2-9704-a0a639fbd225'),
    ('the-army-painter', 'warpaints-original-metallic', 'Zephyr Pink', null, 'ink', '#B4406F', 'Paint Commons · current · miniature-paints', '6d0ce294-4aeb-4958-bc3d-7aa17ceabf62'),
    ('the-army-painter', 'warpaints-original', 'Mid Brown', 'WP1469', 'acrylic', '#925A11', 'Paint Commons · discontinued · arcturus-miniature-paints', '27c9bc96-da99-4ccc-9e74-4fcaa8e69c67'),
    ('the-army-painter', 'warpaints-original', 'Monster Brown', 'WP1120', 'acrylic', '#9D6A5F', 'Paint Commons · discontinued · arcturus-miniature-paints', '2d5a050a-0f5f-4c08-9619-22a38a4ddc43'),
    ('the-army-painter', 'warpaints-original', 'Moon Dust', 'WP1438', 'acrylic', '#F0D45F', 'Paint Commons · discontinued · arcturus-miniature-paints', '7d0c8e19-52ba-44d0-9883-685480f0aab8'),
    ('the-army-painter', 'warpaints-original', 'Mouldy Clothes', 'WP1439', 'acrylic', '#3A7529', 'Paint Commons · discontinued · arcturus-miniature-paints', '2a0cece2-c492-43b2-9983-7bc5d214d879'),
    ('the-army-painter', 'warpaints-original', 'Mummy Robes', 'WP1440', 'acrylic', '#EFDED6', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a4d671af-421f-44f9-a5d4-98b604ac0c7f'),
    ('the-army-painter', 'warpaints-original', 'Mutant Hue', 'WP1441', 'acrylic', '#AC8A8D', 'Paint Commons · discontinued · arcturus-miniature-paints', '8589f0e4-eed7-4a25-a67e-4cb02201db9f'),
    ('the-army-painter', 'warpaints-original', 'Mythical Orange', 'WP1442', 'acrylic', '#E22E0D', 'Paint Commons · discontinued · arcturus-miniature-paints', '9f746f5b-e4a9-4e84-8ef3-e289d504dea2'),
    ('the-army-painter', 'warpaints-original', 'Necromancer Cloak', 'WP1443', 'acrylic', '#413C47', 'Paint Commons · discontinued · arcturus-miniature-paints', '21b4807b-fb5b-44ba-86cd-7fa417621027'),
    ('the-army-painter', 'warpaints-original', 'Necrotic Flesh', 'WP1108', 'acrylic', '#B6A789', 'Paint Commons · discontinued · arcturus-miniature-paints', '005d7fba-fc13-4838-9bcf-e1d955877434'),
    ('the-army-painter', 'warpaints-original', 'Oak Brown', 'WP1124', 'acrylic', '#48240A', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ad54afae-6eec-4cd1-af80-db4c1148aabc'),
    ('the-army-painter', 'warpaints-original', 'Oozing Purple', 'WP1445', 'acrylic', '#B29DB7', 'Paint Commons · discontinued · arcturus-miniature-paints', '58ad23f4-89e7-4366-ab60-9f24599afeb3'),
    ('the-army-painter', 'warpaints-original', 'Orc Blood', 'WP1422', 'acrylic', '#904B7A', 'Paint Commons · discontinued · arcturus-miniature-paints', '16c3f2fa-4f80-4293-b8b0-4e8e01dc19a6'),
    ('the-army-painter', 'warpaints-original', 'Phoenix Flames', 'WP1446', 'acrylic', '#F7A103', 'Paint Commons · discontinued · arcturus-miniature-paints', '6999769b-7e23-4b81-beb8-02c9775b3fb0'),
    ('the-army-painter', 'warpaints-original', 'Pixie Pink', 'WP1447', 'acrylic', '#D67B83', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fdc34036-d2ba-44a5-9d1d-c137d8b424cc'),
    ('the-army-painter', 'warpaints-original', 'Plate Mail Metal', 'WP1130', 'acrylic', '#949494', 'Paint Commons · discontinued · arcturus-miniature-paints', '6dac041e-24b1-4d0a-bf93-dcdafba07531'),
    ('the-army-painter', 'warpaints-original', 'Poisonous Cloud', 'WP1448', 'acrylic', '#CFDA2F', 'Paint Commons · discontinued · arcturus-miniature-paints', '4e357849-f145-476e-b032-2f3c09c92ec0'),
    ('the-army-painter', 'warpaints-original', 'Pure Red', 'WP1104', 'acrylic', '#CA1913', 'Paint Commons · discontinued · arcturus-miniature-paints', '3b5f5c8c-b98e-48fe-ad12-e51f0c7c8316'),
    ('the-army-painter', 'warpaints-original', 'Rough Iron', 'WP1468', 'acrylic', '#22130F', 'Paint Commons · discontinued · arcturus-miniature-paints', '6fb03482-324d-4b47-b8e1-979252567d7f'),
    ('the-army-painter', 'warpaints-original', 'Royal Cloak', 'WP1449', 'acrylic', '#1C9095', 'Paint Commons · discontinued · arcturus-miniature-paints', '09b2568c-db5d-4107-bf45-b339f6b03f00'),
    ('the-army-painter', 'warpaints-original', 'Scaly Hide', 'WP1450', 'acrylic', '#939F8C', 'Paint Commons · discontinued · arcturus-miniature-paints', '2323a0bf-6b5e-4b95-801f-19c78c8183e7'),
    ('the-army-painter', 'warpaints-original', 'Scar Tissue', 'WP1480', 'acrylic', '#CF8C73', 'Paint Commons · discontinued · arcturus-miniature-paints', 'edb7f2ba-7b68-4855-9c65-b6ffa0b8dc85'),
    ('the-army-painter', 'warpaints-original', 'Shining Silver', 'WP1129', 'acrylic', '#B1B1AF', 'Paint Commons · discontinued · arcturus-miniature-paints', '0922f4c8-ad10-4599-81a7-8d6ae0a77e65'),
    ('the-army-painter', 'warpaints-original', 'Skeleton Bone', 'WP1125', 'acrylic', '#C2AE9D', 'Paint Commons · discontinued · arcturus-miniature-paints', '1ddaaa3f-da96-4c30-9ab3-d88eac5e8a65'),
    ('the-army-painter', 'warpaints-original', 'Snake Scales', 'WP1453', 'acrylic', '#8EAE11', 'Paint Commons · discontinued · arcturus-miniature-paints', '6987b98d-08d3-4255-b0d8-1cc154d93ead'),
    ('the-army-painter', 'warpaints-original', 'Spaceship Exterior', 'WP1454', 'acrylic', '#D6D6D6', 'Paint Commons · discontinued · arcturus-miniature-paints', '0cb7047c-9692-4a48-b916-8dce221da526'),
    ('the-army-painter', 'warpaints-original', 'Stone Golem', 'WP1455', 'acrylic', '#C3C5BE', 'Paint Commons · discontinued · arcturus-miniature-paints', '37c34b90-9b02-4392-a15a-1820e8caca37'),
    ('the-army-painter', 'warpaints-original', 'Sulfide Ochre', 'WP1456', 'acrylic', '#C78600', 'Paint Commons · discontinued · arcturus-miniature-paints', '88eb7fca-44d6-4440-889b-2c8d12b4d878'),
    ('the-army-painter', 'warpaints-original', 'Tanned Flesh', 'WP1127', 'acrylic', '#BB6F51', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a30fb75f-5887-42c6-b8e8-d767a9afd7ee'),
    ('the-army-painter', 'warpaints-original', 'Toxic Boils', 'WP1457', 'acrylic', '#A66E7D', 'Paint Commons · discontinued · arcturus-miniature-paints', '70c2245f-8b93-49c4-8f8c-3706c5b7f4b0'),
    ('the-army-painter', 'warpaints-original', 'Toxic Mist', 'WP1437', 'acrylic', '#40BAC0', 'Paint Commons · discontinued · arcturus-miniature-paints', '89bc4264-8ef9-423a-b372-cfa4ab5fd8f9'),
    ('the-army-painter', 'warpaints-original', 'Troglodyte Blue', 'WP1458', 'acrylic', '#2588B9', 'Paint Commons · discontinued · arcturus-miniature-paints', '21ab6961-cb74-4416-acde-5971f94e638a'),
    ('the-army-painter', 'warpaints-original', 'Troll Claws', 'WP1459', 'acrylic', '#CB883E', 'Paint Commons · discontinued · arcturus-miniature-paints', '9cf2e878-d752-48ea-bc6a-4dc46f2bcb18'),
    ('the-army-painter', 'warpaints-original', 'True Copper', 'WP1467', 'acrylic', '#E07D2D', 'Paint Commons · discontinued · arcturus-miniature-paints', 'da77d31e-6711-496d-99a5-3570e76f4571'),
    ('the-army-painter', 'warpaints-original', 'Ultramarine Blue', 'WP1115', 'acrylic', '#3B57A5', 'Paint Commons · discontinued · arcturus-miniature-paints', '70b22dc5-c954-45a3-b1de-1a8571c65a57'),
    ('the-army-painter', 'warpaints-original', 'Uniform Grey', 'WP1118', 'acrylic', '#70737F', 'Paint Commons · discontinued · arcturus-miniature-paints', '84d447a1-29dc-4c49-85b6-c6df7a53c723'),
    ('the-army-painter', 'warpaints-original', 'Vampire Red', 'WP1460', 'acrylic', '#98172A', 'Paint Commons · discontinued · arcturus-miniature-paints', '50055659-41ee-452c-92aa-fe50ce4bb0f9'),
    ('the-army-painter', 'warpaints-original', 'Venom Wyrm', 'WP1461', 'acrylic', '#6A653E', 'Paint Commons · discontinued · arcturus-miniature-paints', 'bc6e1be2-3ef3-43f1-9a27-9b1155dbb847'),
    ('the-army-painter', 'warpaints-original', 'Viking Blue', 'WP1462', 'acrylic', '#1C5B98', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e777129a-3810-4896-8dd5-36289d7bb93c'),
    ('the-army-painter', 'warpaints-original', 'Voidshield Blue', 'WP1452', 'acrylic', '#5BBCD7', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e614a638-6161-48af-b481-1182803e558f'),
    ('the-army-painter', 'warpaints-original', 'Warlock Purple', 'WP1451', 'acrylic', '#C34D81', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e8a03c7d-697b-4a1e-83d9-a39d3cadced2'),
    ('the-army-painter', 'warpaints-original', 'Warpaints Mixing Medium', 'WP1475', 'acrylic', '#EFEFEF', 'Paint Commons · discontinued · arcturus-miniature-paints', '32d5b881-e426-45db-a513-7716f40bc6ae'),
    ('the-army-painter', 'warpaints-original', 'Wasteland Soil', 'WP1463', 'acrylic', '#844857', 'Paint Commons · discontinued · arcturus-miniature-paints', '37565421-472a-48b9-b501-7b1e959b5182'),
    ('the-army-painter', 'warpaints-original', 'Weapon Bronze', 'WP1133', 'acrylic', '#E47533', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd9201e4b-f560-4b0a-92cb-861eeb4bdee4'),
    ('the-army-painter', 'warpaints-original', 'Werewolf Fur', 'WP1464', 'acrylic', '#796352', 'Paint Commons · discontinued · arcturus-miniature-paints', '5463fd02-9a27-4d69-a44b-55dc2c9f8620'),
    ('the-army-painter', 'warpaints-original', 'Wet Mud', 'WP1478', 'acrylic', '#9E3E35', 'Paint Commons · discontinued · arcturus-miniature-paints', '63282466-d4fa-428a-80e7-edb0390acd9c'),
    ('the-army-painter', 'warpaints-original', 'Witch Brew', 'WP1465', 'acrylic', '#919634', 'Paint Commons · discontinued · arcturus-miniature-paints', '49cbd8e4-146d-4687-9db2-5e9c81af04ae'),
    ('the-army-painter', 'warpaints-original', 'Wizards Orb', 'WP1466', 'acrylic', '#0F7260', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a2c3d975-a81d-4866-a8a8-456be043168e'),
    ('the-army-painter', 'warpaints-original', 'Wolf Grey', 'WP1119', 'acrylic', '#5E7F9F', 'Paint Commons · discontinued · arcturus-miniature-paints', '5228b278-4a0c-4eeb-b497-a403a1622854'),
    ('the-army-painter', 'warpaints-air', 'Alien Purple', null, 'acrylic', '#3D2560', 'Paint Commons · current · arcturus-miniature-paints', '52251c1a-9a0e-4475-a742-7bd6e9865de1'),
    ('the-army-painter', 'warpaints-air', 'Angel Green', null, 'acrylic', '#20321D', 'Paint Commons · current · arcturus-miniature-paints', '74e522b9-b6ab-4681-b165-796388918ff2'),
    ('the-army-painter', 'warpaints-air', 'Archangel Red', null, 'acrylic', '#C52822', 'Paint Commons · current · arcturus-miniature-paints', '308f439f-0126-44a9-a9b1-97058d039ce9'),
    ('the-army-painter', 'warpaints-air', 'Army Green', null, 'acrylic', '#536638', 'Paint Commons · current · arcturus-miniature-paints', 'eac4d131-4b88-4e17-8681-671460370326'),
    ('the-army-painter', 'warpaints-air', 'Azure Magic', null, 'acrylic', '#153F51', 'Paint Commons · current · arcturus-miniature-paints', '00e535f9-ba9d-4085-99c3-69bc60f33d97'),
    ('the-army-painter', 'warpaints-air', 'Barbarian Flesh', null, 'acrylic', '#D28D57', 'Paint Commons · current · arcturus-miniature-paints', '2b7b780a-64b4-4d7a-9de2-6903cec25e22'),
    ('the-army-painter', 'warpaints-air', 'Barren Yellow', null, 'acrylic', '#845B25', 'Paint Commons · current · arcturus-miniature-paints', '8bc04626-0f4b-49fb-b3a1-d1c834122a20'),
    ('the-army-painter', 'warpaints-air', 'Bleached Bone', null, 'acrylic', '#DFD9B7', 'Paint Commons · current · arcturus-miniature-paints', '1b22f276-0265-45a6-8e2e-72973d2131e5'),
    ('the-army-painter', 'warpaints-air', 'Blue Flux', null, 'acrylic', '#008BBD', 'Paint Commons · current · arcturus-miniature-paints', '6335cf14-4c2f-49f2-a61c-92f28a8c71dc'),
    ('the-army-painter', 'warpaints-air', 'Bogey Green', null, 'acrylic', '#A1BD67', 'Paint Commons · current · arcturus-miniature-paints', '58835601-6bcc-4c7f-b46e-23a134a3858c'),
    ('the-army-painter', 'warpaints-air', 'Brethil Flesh', null, 'acrylic', '#C4915A', 'Paint Commons · current · arcturus-miniature-paints', 'cbdc36c6-799e-49b0-acd2-09b21dfc3e9d'),
    ('the-army-painter', 'warpaints-air', 'Bright Gold', null, 'acrylic', '#B48024', 'Paint Commons · current · arcturus-miniature-paints', '90fa20b3-f09e-4481-bade-5986df722004'),
    ('the-army-painter', 'warpaints-air', 'Broodmother Purple', null, 'acrylic', '#26233B', 'Paint Commons · current · arcturus-miniature-paints', '1390a1c7-23c7-4915-90ab-94f74db36c7e'),
    ('the-army-painter', 'warpaints-air', 'Bullwhack Brown', null, 'acrylic', '#8A6243', 'Paint Commons · current · arcturus-miniature-paints', 'e88c837c-160f-4322-ad7e-16b593b91743'),
    ('the-army-painter', 'warpaints-air', 'Cadre Grey', null, 'acrylic', '#8E9999', 'Paint Commons · current · arcturus-miniature-paints', '90ade0db-c71e-4af2-987f-553bb52b14bd'),
    ('the-army-painter', 'warpaints-air', 'Canopy Green', null, 'acrylic', '#ABBE55', 'Paint Commons · current · arcturus-miniature-paints', '70839563-5ac0-4ab0-a960-bfa3aa1a3d32'),
    ('the-army-painter', 'warpaints-air', 'Chaotic Red', null, 'acrylic', '#582013', 'Paint Commons · current · arcturus-miniature-paints', 'f500d81f-8f34-4225-83ad-e73647243ef4'),
    ('the-army-painter', 'warpaints-air', 'Charred Bone', null, 'acrylic', '#8C7757', 'Paint Commons · current · arcturus-miniature-paints', '53d5622b-2d27-430a-ab94-91e287b043c3'),
    ('the-army-painter', 'warpaints-air', 'Chimera Red', null, 'acrylic', '#621723', 'Paint Commons · current · arcturus-miniature-paints', 'f90797f4-ab8d-49e2-b83f-99058e090610'),
    ('the-army-painter', 'warpaints-air', 'Consul Blue', null, 'acrylic', '#526899', 'Paint Commons · current · arcturus-miniature-paints', 'f38d4bf2-2f58-42a0-9eb0-dc4f926d5388'),
    ('the-army-painter', 'warpaints-air', 'Cosmic Dust', null, 'acrylic', '#EEE47D', 'Paint Commons · current · arcturus-miniature-paints', '1e18f468-cd8f-46c0-afad-4466fa135758'),
    ('the-army-painter', 'warpaints-air', 'Coven Purple', null, 'acrylic', '#7B5A85', 'Paint Commons · current · arcturus-miniature-paints', 'c13ae6a0-4196-4ab4-b0bf-1c42f9a93d68'),
    ('the-army-painter', 'warpaints-air', 'Crow Hue', null, 'acrylic', '#424B47', 'Paint Commons · current · arcturus-miniature-paints', 'e3eded4d-2c66-4b6f-a5fd-c2494aab4b03'),
    ('the-army-painter', 'warpaints-air', 'Crystal Blue', null, 'acrylic', '#106DAC', 'Paint Commons · current · arcturus-miniature-paints', 'f28cf657-2617-475c-8952-aefd5c4780c4'),
    ('the-army-painter', 'warpaints-air', 'Cypress Brown', null, 'acrylic', '#544537', 'Paint Commons · current · arcturus-miniature-paints', '1371bdbf-4693-4b62-9d45-f1c749a19af6'),
    ('the-army-painter', 'warpaints-air', 'Daemonic Yellow', null, 'acrylic', '#F1D12F', 'Paint Commons · current · arcturus-miniature-paints', '4a37cf56-1dee-4c67-aaee-cd1777ac9033'),
    ('the-army-painter', 'warpaints-air', 'Dark Sky', null, 'acrylic', '#354653', 'Paint Commons · current · arcturus-miniature-paints', '35ed639f-f40d-41ac-bc30-a885b265e05d')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('the-army-painter', 'warpaints-air', 'Desert Yellow', null, 'acrylic', '#B99029', 'Paint Commons · current · arcturus-miniature-paints', '1b629aac-4d17-4c88-83cc-54450a502782'),
    ('the-army-painter', 'warpaints-air', 'Drab Green', null, 'acrylic', '#7F815C', 'Paint Commons · current · arcturus-miniature-paints', '1af19e4e-bd34-42d4-ac17-0dc5a2e9b821'),
    ('the-army-painter', 'warpaints-air', 'Dragon Red', null, 'acrylic', '#7C191B', 'Paint Commons · current · arcturus-miniature-paints', '12dddd26-1dc8-475e-ad5f-5225cba459a8'),
    ('the-army-painter', 'warpaints-air', 'Elemental Bolt', null, 'acrylic', '#00816C', 'Paint Commons · current · arcturus-miniature-paints', 'f6fb0f1a-4483-40f3-96c0-915e6de24b5c'),
    ('the-army-painter', 'warpaints-air', 'Elven Armor', null, 'acrylic', '#1B3061', 'Paint Commons · current · arcturus-miniature-paints', '42cee2fb-737c-4ebf-9080-f23fc030208c'),
    ('the-army-painter', 'warpaints-air', 'Elven Flesh', null, 'acrylic', '#E6AD86', 'Paint Commons · current · arcturus-miniature-paints', '089d472f-a5f4-4351-a775-5b87426455b7'),
    ('the-army-painter', 'warpaints-air', 'Encarmine Red', null, 'acrylic', '#721824', 'Paint Commons · current · arcturus-miniature-paints', 'a0be92b5-1cf8-4fc5-8860-64caec3a435e'),
    ('the-army-painter', 'warpaints-air', 'Evil Chrome', null, 'acrylic', '#644133', 'Paint Commons · current · arcturus-miniature-paints', 'aa19f89e-5895-4f65-ad66-f8f0b3c23669'),
    ('the-army-painter', 'warpaints-air', 'Exile Green', null, 'acrylic', '#4C685B', 'Paint Commons · current · arcturus-miniature-paints', '38c0bb4e-e651-4256-8106-ac1aaa2301cd'),
    ('the-army-painter', 'warpaints-air', 'Fairy Dust', null, 'acrylic', '#8C8C8C', 'Paint Commons · current · arcturus-miniature-paints', '18e96c58-8df7-4706-b160-23377f94dc4c'),
    ('the-army-painter', 'warpaints-air', 'Fairy Pink', null, 'acrylic', '#81375F', 'Paint Commons · current · arcturus-miniature-paints', 'e5221e86-6085-4dbf-b5a2-418282861804'),
    ('the-army-painter', 'warpaints-air', 'Feral Green', null, 'acrylic', '#5D8758', 'Paint Commons · current · arcturus-miniature-paints', '3e8ba1de-624e-4f24-aacb-9f7908974e67'),
    ('the-army-painter', 'warpaints-air', 'Fey Pink', null, 'acrylic', '#C384A6', 'Paint Commons · current · arcturus-miniature-paints', '5eca753e-d956-4395-ac11-9636fdbd2d53'),
    ('the-army-painter', 'warpaints-air', 'Feywild Glow', null, 'acrylic', '#F2CC9E', 'Paint Commons · current · arcturus-miniature-paints', '8245792a-f07b-4922-8a86-935b3f3a7f36'),
    ('the-army-painter', 'warpaints-air', 'Fur Brown', null, 'acrylic', '#84351D', 'Paint Commons · current · arcturus-miniature-paints', 'a20b9650-3af5-402f-8e69-bc3b45878cc0'),
    ('the-army-painter', 'warpaints-air', 'Gauss Green', null, 'acrylic', '#63A33C', 'Paint Commons · current · arcturus-miniature-paints', 'f7f5f5e1-8481-41db-baf2-f1d0b181ed34'),
    ('the-army-painter', 'warpaints-air', 'Gemstone', null, 'acrylic', '#69191F', 'Paint Commons · current · arcturus-miniature-paints', '1308168c-3da4-427b-a023-191d511324a0'),
    ('the-army-painter', 'warpaints-air', 'Glitter Green', null, 'acrylic', '#2E5A2F', 'Paint Commons · current · arcturus-miniature-paints', '560c803a-51a2-4f30-8309-88cabff3a7e0'),
    ('the-army-painter', 'warpaints-air', 'Gnome Cheeks', null, 'acrylic', '#978376', 'Paint Commons · current · arcturus-miniature-paints', 'e0c146b9-9f3f-4055-a6e3-7d812b076a6c'),
    ('the-army-painter', 'warpaints-air', 'Goblin Green', null, 'acrylic', '#528536', 'Paint Commons · current · arcturus-miniature-paints', '5e5d7fe8-e209-45c0-a3ec-702a88c1c6d9'),
    ('the-army-painter', 'warpaints-air', 'Greedy Gold', null, 'acrylic', '#A35819', 'Paint Commons · current · arcturus-miniature-paints', '94b3edce-1b2f-485c-aa06-6b87f1e6524a'),
    ('the-army-painter', 'warpaints-air', 'Greenskin', null, 'acrylic', '#2C5C2F', 'Paint Commons · current · arcturus-miniature-paints', '0cb13c4e-46b6-4222-b34e-bc335aabaeef'),
    ('the-army-painter', 'warpaints-air', 'Gremlin Green', null, 'acrylic', '#4A5A2B', 'Paint Commons · current · arcturus-miniature-paints', '36e19b28-e5d6-45a1-924c-d419f60baa19'),
    ('the-army-painter', 'warpaints-air', 'Gun Metal', null, 'acrylic', '#5F5D5C', 'Paint Commons · current · arcturus-miniature-paints', 'a31c53b3-5116-403a-8ded-bf07f59d604e'),
    ('the-army-painter', 'warpaints-air', 'Hazardous Smog', null, 'acrylic', '#60AB97', 'Paint Commons · current · arcturus-miniature-paints', 'a161689d-2d38-48e6-9188-6216672007b6'),
    ('the-army-painter', 'warpaints-air', 'Hobgoblin Hue', null, 'acrylic', '#F3DBC0', 'Paint Commons · current · arcturus-miniature-paints', 'c4efac14-2312-4eb7-bfd7-8c651ba2eb1f'),
    ('the-army-painter', 'warpaints-air', 'Hot Pink', null, 'acrylic', '#CB4485', 'Paint Commons · current · arcturus-miniature-paints', 'cb3534b6-e87b-4fe6-b9ad-a4ddf07c78c3'),
    ('the-army-painter', 'warpaints-air', 'Husk Brown', null, 'acrylic', '#562F22', 'Paint Commons · current · arcturus-miniature-paints', '65784b36-34da-4488-bafe-45cd90d3cce2'),
    ('the-army-painter', 'warpaints-air', 'Hydra Turquoise', null, 'acrylic', '#277581', 'Paint Commons · current · arcturus-miniature-paints', '01641886-ae05-4de5-95e7-efc5865bc075'),
    ('the-army-painter', 'warpaints-air', 'Imp Yellow', null, 'acrylic', '#E3BE6A', 'Paint Commons · current · arcturus-miniature-paints', '2515695f-725b-4979-a645-d79aaf8b04a2'),
    ('the-army-painter', 'warpaints-air', 'Incursion Orange', null, 'acrylic', '#D7752A', 'Paint Commons · current · arcturus-miniature-paints', '8ba505a0-b24f-48f8-b613-a71c753a2d9c'),
    ('the-army-painter', 'warpaints-air', 'Ionic Blue', null, 'acrylic', '#3992C5', 'Paint Commons · current · arcturus-miniature-paints', '7a80c415-2d57-4d45-90c7-e5c918008711'),
    ('the-army-painter', 'warpaints-air', 'Iron Wolf', null, 'acrylic', '#354B57', 'Paint Commons · current · arcturus-miniature-paints', 'bac200cd-1d5a-4959-a85a-61142c591f0b'),
    ('the-army-painter', 'warpaints-air', 'Jungle Green', null, 'acrylic', '#779F37', 'Paint Commons · current · arcturus-miniature-paints', '61697676-f143-43d5-9535-05b406347ac6'),
    ('the-army-painter', 'warpaints-air', 'Kobold Skin', null, 'acrylic', '#C79C79', 'Paint Commons · current · arcturus-miniature-paints', '36d1a86d-851a-4118-b408-69ce64858334'),
    ('the-army-painter', 'warpaints-air', 'Lava Orange', null, 'acrylic', '#BF3D20', 'Paint Commons · current · arcturus-miniature-paints', 'd648fbc5-3905-4e91-bbad-44751244f1e2'),
    ('the-army-painter', 'warpaints-air', 'Leather Brown', null, 'acrylic', '#67471E', 'Paint Commons · current · arcturus-miniature-paints', '4be8dd47-0160-46c7-89e8-85a7612e7f7a'),
    ('the-army-painter', 'warpaints-air', 'Leviathan Light', null, 'acrylic', '#B5D2BA', 'Paint Commons · current · arcturus-miniature-paints', 'b04d9d02-58fe-4867-8779-e4d01e2dac52'),
    ('the-army-painter', 'warpaints-air', 'Magnolia Brown', null, 'acrylic', '#2C2C24', 'Paint Commons · current · arcturus-miniature-paints', 'f34f12c0-9a4a-4a61-9c2d-4d47690b02cd'),
    ('the-army-painter', 'warpaints-air', 'Majestic Fortress', null, 'acrylic', '#006856', 'Paint Commons · current · arcturus-miniature-paints', 'ff4175db-51a7-4417-8c0b-71e092726d84'),
    ('the-army-painter', 'warpaints-air', 'Matt Black', null, 'acrylic', '#181915', 'Paint Commons · current · arcturus-miniature-paints', '06bd28b6-ee2d-445a-88ba-26e4a326f2d8'),
    ('the-army-painter', 'warpaints-air', 'Matt White', null, 'acrylic', '#FFFFFF', 'Paint Commons · current · arcturus-miniature-paints', 'ba593c92-cdb8-4347-ab48-df9a1b71609d'),
    ('the-army-painter', 'warpaints-air', 'Meteor Rock', null, 'acrylic', '#D7AF2B', 'Paint Commons · current · arcturus-miniature-paints', 'a74c6d2d-dff2-43e6-ba2f-15fc2fbfb722'),
    ('the-army-painter', 'warpaints-air', 'Militia Green', null, 'acrylic', '#273124', 'Paint Commons · current · arcturus-miniature-paints', '2df1198c-a36f-4d20-a189-487759be814c'),
    ('the-army-painter', 'warpaints-air', 'Molten Orange', null, 'acrylic', '#7D3222', 'Paint Commons · current · arcturus-miniature-paints', '41bd3701-3c66-410a-b7b0-5c26466e4a7f'),
    ('the-army-painter', 'warpaints-air', 'Moon Dust', null, 'acrylic', '#E4CB63', 'Paint Commons · current · arcturus-miniature-paints', 'dff84549-895d-4315-a994-7bb45ef3c149'),
    ('the-army-painter', 'warpaints-air', 'Necrotic Flesh', null, 'acrylic', '#B1B886', 'Paint Commons · current · arcturus-miniature-paints', 'fa5beab4-3294-47ef-b8b1-d6206bccaff1'),
    ('the-army-painter', 'warpaints-air', 'Neon Yellow', null, 'acrylic', '#FEDE40', 'Paint Commons · current · arcturus-miniature-paints', 'e29db0d2-1901-4aba-aac7-490c020fc12e'),
    ('the-army-painter', 'warpaints-air', 'Night Scales', null, 'acrylic', '#232023', 'Paint Commons · current · arcturus-miniature-paints', '0587dc7b-559e-4160-b003-05f580b61e9d'),
    ('the-army-painter', 'warpaints-air', 'Nomad Flesh', null, 'acrylic', '#B3614B', 'Paint Commons · current · arcturus-miniature-paints', '9903a058-33ed-4b91-99ba-25254bc7448e'),
    ('the-army-painter', 'warpaints-air', 'Oak Brown', null, 'acrylic', '#3A2415', 'Paint Commons · current · arcturus-miniature-paints', 'e7016167-2167-4132-bbe7-810948974e09'),
    ('the-army-painter', 'warpaints-air', 'Ocean Depths', null, 'acrylic', '#054C5B', 'Paint Commons · current · arcturus-miniature-paints', '6bbf32c0-2ac7-4858-8098-085cc45ecea5'),
    ('the-army-painter', 'warpaints-air', 'Omega Blue', null, 'acrylic', '#1F3863', 'Paint Commons · current · arcturus-miniature-paints', '9e20daf6-cf81-45d5-9a80-45e5d32642f0'),
    ('the-army-painter', 'warpaints-air', 'Orange Magma', null, 'acrylic', '#C52822', 'Paint Commons · current · arcturus-miniature-paints', '481f6cb1-36fb-45e2-a584-8f50d37bee19'),
    ('the-army-painter', 'warpaints-air', 'Pestilent Flesh', null, 'acrylic', '#70733B', 'Paint Commons · current · arcturus-miniature-paints', '67037036-f64d-421e-93ca-afdf95a4dd69'),
    ('the-army-painter', 'warpaints-air', 'Phantasmal Blue', null, 'acrylic', '#5CADB3', 'Paint Commons · current · arcturus-miniature-paints', '1c1a54c1-9ae1-4822-8a91-2ee6449c26e4'),
    ('the-army-painter', 'warpaints-air', 'Pixie Pink', null, 'acrylic', '#B94F8C', 'Paint Commons · current · arcturus-miniature-paints', '931de62c-7148-41b4-90a5-7f313eed6c8e'),
    ('the-army-painter', 'warpaints-air', 'Plate Mail Metal', null, 'acrylic', '#6A6B68', 'Paint Commons · current · arcturus-miniature-paints', '90f17c5c-f3e3-42f0-9306-2808c30b61b7'),
    ('the-army-painter', 'warpaints-air', 'Potion Green', null, 'acrylic', '#618A72', 'Paint Commons · current · arcturus-miniature-paints', '483b4d9d-ba3d-42f5-b19e-0d9b26b5067a'),
    ('the-army-painter', 'warpaints-air', 'Psychic Shock', null, 'acrylic', '#5DA490', 'Paint Commons · current · arcturus-miniature-paints', 'a08c3108-cf51-4729-86b0-5b7bb74ef65a'),
    ('the-army-painter', 'warpaints-air', 'Pure Red', null, 'acrylic', '#A8141F', 'Paint Commons · current · arcturus-miniature-paints', '31b88c8d-a437-4051-8b6c-a056e8494c08'),
    ('the-army-painter', 'warpaints-air', 'Raven Black', null, 'acrylic', '#2B3030', 'Paint Commons · current · arcturus-miniature-paints', '98ae9daf-a2e5-452e-afc6-5bdfaafd97d6'),
    ('the-army-painter', 'warpaints-air', 'Rawhide Brown', null, 'acrylic', '#4F3826', 'Paint Commons · current · arcturus-miniature-paints', 'd61ea9a7-6b6f-42b2-8661-5985dec6e349'),
    ('the-army-painter', 'warpaints-air', 'Rebel Red', null, 'acrylic', '#741434', 'Paint Commons · current · arcturus-miniature-paints', '259d0846-82ca-4a78-ac12-321c2beec018'),
    ('the-army-painter', 'warpaints-air', 'Regiment Grey', null, 'acrylic', '#424B4A', 'Paint Commons · current · arcturus-miniature-paints', '1667e394-65fc-48f9-9f6b-3032b7dad2ab'),
    ('the-army-painter', 'warpaints-air', 'Rough Iron', null, 'acrylic', '#20130E', 'Paint Commons · current · arcturus-miniature-paints', 'c10e4131-6fe1-4b71-bc31-ff4f945672d8'),
    ('the-army-painter', 'warpaints-air', 'Royal Purple', null, 'acrylic', '#43173B', 'Paint Commons · current · arcturus-miniature-paints', 'a770d8e1-9a59-42b7-8483-a47ae6af8d4e'),
    ('the-army-painter', 'warpaints-air', 'Ruinous Spell', null, 'acrylic', '#375242', 'Paint Commons · current · arcturus-miniature-paints', 'd721dfc9-8a60-4b9e-a3d2-9d90b0c86574'),
    ('the-army-painter', 'warpaints-air', 'Safety Orange', null, 'acrylic', '#DE8F58', 'Paint Commons · current · arcturus-miniature-paints', '99ea8083-a44d-44c1-8fa2-183fbeb3901f'),
    ('the-army-painter', 'warpaints-air', 'Sapphire Gem', null, 'acrylic', '#1C477E', 'Paint Commons · current · arcturus-miniature-paints', 'ac34354c-a267-47a1-adc0-b716a61b4627'),
    ('the-army-painter', 'warpaints-air', 'Savage Green', null, 'acrylic', '#164F2C', 'Paint Commons · current · arcturus-miniature-paints', '52772a82-6959-4aa6-b727-5942f47844be'),
    ('the-army-painter', 'warpaints-air', 'Shark White', null, 'acrylic', '#959F9C', 'Paint Commons · current · arcturus-miniature-paints', '4525dbf5-be4f-4e8e-b040-92be67ebfd9c'),
    ('the-army-painter', 'warpaints-air', 'Shining Silver', null, 'acrylic', '#A9A9A7', 'Paint Commons · current · arcturus-miniature-paints', 'f1e32cb6-dba0-4a28-a48e-6e59bd5cf948'),
    ('the-army-painter', 'warpaints-air', 'Skeleton Bone', null, 'acrylic', '#CBC294', 'Paint Commons · current · arcturus-miniature-paints', 'dc44ca91-5c52-47ca-b8dc-002d9f94d7ff'),
    ('the-army-painter', 'warpaints-air', 'Storm Wolf', null, 'acrylic', '#9DAED2', 'Paint Commons · current · arcturus-miniature-paints', 'c59ec278-8cf1-40ef-8b1a-e40a092b7ef9'),
    ('the-army-painter', 'warpaints-air', 'Tainted Gold', null, 'acrylic', '#46422C', 'Paint Commons · current · arcturus-miniature-paints', 'd0142b76-9dd5-45c3-a6a6-69c72327c415'),
    ('the-army-painter', 'warpaints-air', 'Talisman Purple', null, 'acrylic', '#CE859C', 'Paint Commons · current · arcturus-miniature-paints', '32c469d0-1442-4c05-aec6-5a4efe0dff4e'),
    ('the-army-painter', 'warpaints-air', 'Thunder Storm', null, 'acrylic', '#1E2931', 'Paint Commons · current · arcturus-miniature-paints', '7bdaf9b6-f6af-4831-815d-f8c26f3a5741'),
    ('the-army-painter', 'warpaints-air', 'Toxic Mist', null, 'acrylic', '#63B0B5', 'Paint Commons · current · arcturus-miniature-paints', 'bab4eea7-2e67-4cc1-a2c6-07d9b83efbf5'),
    ('the-army-painter', 'warpaints-air', 'Traitor Red', null, 'acrylic', '#34251F', 'Paint Commons · current · arcturus-miniature-paints', '6714441c-48c1-42e9-843f-6190b1c45233')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('the-army-painter', 'warpaints-air', 'True Copper', null, 'acrylic', '#BD5225', 'Paint Commons · current · arcturus-miniature-paints', 'a32be18f-d787-4597-9a1c-9839e1e7f98a'),
    ('the-army-painter', 'warpaints-air', 'Twilight Sky', null, 'acrylic', '#1B455F', 'Paint Commons · current · arcturus-miniature-paints', '728cd605-7aff-4e6e-9d30-bc9117b651fc'),
    ('the-army-painter', 'warpaints-air', 'Ultramarine Blue', null, 'acrylic', '#2A4A74', 'Paint Commons · current · arcturus-miniature-paints', 'a2b84a2d-a896-4340-9467-207282ade223'),
    ('the-army-painter', 'warpaints-air', 'Undergrowth Green', null, 'acrylic', '#507D35', 'Paint Commons · current · arcturus-miniature-paints', '3b06071e-e36c-4774-bf5f-b7835adbaa3f'),
    ('the-army-painter', 'warpaints-air', 'Unforgiven Green', null, 'acrylic', '#242923', 'Paint Commons · current · arcturus-miniature-paints', '4f39cc1e-acec-4856-a84e-990ec4e75b05'),
    ('the-army-painter', 'warpaints-air', 'Uniform Grey', null, 'acrylic', '#555C61', 'Paint Commons · current · arcturus-miniature-paints', 'fe867a32-ac33-48ad-a866-770afa1a6c55'),
    ('the-army-painter', 'warpaints-air', 'Violet Volt', null, 'acrylic', '#764287', 'Paint Commons · current · arcturus-miniature-paints', '92583d56-baf4-4613-87eb-867455fee6bd'),
    ('the-army-painter', 'warpaints-air', 'Viper Brown', null, 'acrylic', '#9B5F4C', 'Paint Commons · current · arcturus-miniature-paints', '0abc5725-9fc1-4435-a21d-aefefefce6ac'),
    ('the-army-painter', 'warpaints-air', 'Warlock Purple', null, 'acrylic', '#8C345C', 'Paint Commons · current · arcturus-miniature-paints', '1533ffa1-5f25-4ceb-806d-2150c2ea2d36'),
    ('the-army-painter', 'warpaints-air', 'Weapon Bronze', null, 'acrylic', '#AD5B33', 'Paint Commons · current · arcturus-miniature-paints', 'cba2b4ab-0938-4f3b-9269-638ca5ebb988'),
    ('the-army-painter', 'warpaints-air', 'Wildling Flesh', null, 'acrylic', '#DE937B', 'Paint Commons · current · arcturus-miniature-paints', 'd0527325-cd9c-432f-b04a-d44568f3a399'),
    ('the-army-painter', 'warpaints-air', 'Witchbane Plum', null, 'acrylic', '#601841', 'Paint Commons · current · arcturus-miniature-paints', '86ddde00-e4b0-4943-8df4-0e1574745031'),
    ('the-army-painter', 'warpaints-air', 'Wizards Orb', null, 'acrylic', '#2A6A5B', 'Paint Commons · current · arcturus-miniature-paints', '289faaf2-5cda-42f5-abbc-37a78c0f589a'),
    ('the-army-painter', 'warpaints-air', 'Wolf Grey', null, 'acrylic', '#576F7E', 'Paint Commons · current · arcturus-miniature-paints', 'c4030421-354d-48c1-bf47-e836fb7e2ff7'),
    ('the-army-painter', 'warpaints-air', 'Wyrmling Red', null, 'acrylic', '#B43646', 'Paint Commons · current · arcturus-miniature-paints', '406e868c-b288-4b5b-909d-fe953873438b'),
    ('the-army-painter', 'warpaints-air', 'Yellow Dune', null, 'acrylic', '#C2994D', 'Paint Commons · current · arcturus-miniature-paints', 'ed2e5d1f-6c18-4971-9151-48530c71364f'),
    ('the-army-painter', 'warpaints-air', 'Yeti White', null, 'acrylic', '#B7BABF', 'Paint Commons · current · arcturus-miniature-paints', '0859c8cb-2452-4e0f-8b52-32791d1ea7f3'),
    ('the-army-painter', 'warpaints-air', 'Zephyr Pink', null, 'acrylic', '#6B304D', 'Paint Commons · current · arcturus-miniature-paints', 'd5fc50ec-9f1c-4822-9198-b0bd56ac7e50'),
    ('the-army-painter', 'warpaints-air', 'Zombie Flesh', null, 'acrylic', '#AFB395', 'Paint Commons · current · arcturus-miniature-paints', 'a30e4835-e88c-4dbd-8f7b-10595b012547'),
    ('the-army-painter', 'warpaints-fanatic', 'Abyssal Blue', 'WP3032', 'acrylic', '#004F6B', 'Paint Commons · current · army-painter-fanatic-chart', '602a2098-a075-4682-9853-7c1a055bb5ce'),
    ('the-army-painter', 'warpaints-fanatic', 'Aegis Aqua', 'WP3036', 'acrylic', '#41AFD1', 'Paint Commons · current · army-painter-fanatic-chart', 'a0c8f621-870b-4d50-81f5-9328e2cef0be'),
    ('the-army-painter', 'warpaints-fanatic', 'Afterglow', 'WP3060', 'acrylic', '#E7EA89', 'Paint Commons · current · army-painter-fanatic-chart', '0c52c068-56e9-4e74-bb11-0167a5d83eb3'),
    ('the-army-painter', 'warpaints-fanatic', 'Agate Skin', 'WP3146', 'acrylic', '#D88779', 'Paint Commons · current · army-painter-fanatic-chart', '5f246d6b-91d8-47fb-9d4a-272c2f6639f4'),
    ('the-army-painter', 'warpaints-fanatic', 'Alien Purple', 'WP3128', 'acrylic', '#5F4796', 'Paint Commons · current · army-painter-fanatic-chart', '752e719a-7a73-4f16-9875-79c0b641b6ae'),
    ('the-army-painter', 'warpaints-fanatic', 'Alpha Blue', 'WP3022', 'acrylic', '#697BB9', 'Paint Commons · current · army-painter-fanatic-chart', 'ec4aad4e-f570-419d-9146-a39e69a6896d'),
    ('the-army-painter', 'warpaints-fanatic', 'Amber Skin', 'WP3160', 'acrylic', '#C7A482', 'Paint Commons · current · army-painter-fanatic-chart', 'b87db7fc-5af1-46ee-ab37-195160c9d988'),
    ('the-army-painter', 'warpaints-fanatic', 'Amulet Aqua', 'WP3048', 'acrylic', '#6BC1AF', 'Paint Commons · current · army-painter-fanatic-chart', '7016c5fa-2e53-408b-98c7-c0ef2a9605f7'),
    ('the-army-painter', 'warpaints-fanatic', 'Ancient Stone', 'WP3088', 'acrylic', '#D4CAA9', 'Paint Commons · current · army-painter-fanatic-chart', '51835354-0ab8-4b02-bacb-d6f2fe01190f'),
    ('the-army-painter', 'warpaints-fanatic', 'Angel Green', 'WP3049', 'acrylic', '#1F3E2B', 'Paint Commons · current · army-painter-fanatic-chart', 'b37f263e-956c-435b-94c5-2da8c6e29d2c'),
    ('the-army-painter', 'warpaints-fanatic', 'Angelic Red', 'WP3104', 'acrylic', '#D2212C', 'Paint Commons · current · army-painter-fanatic-chart', '78f5c1b6-1e5b-47f6-a9d4-fe11701af642'),
    ('the-army-painter', 'warpaints-fanatic', 'Aqua Alchemy', 'WP3047', 'acrylic', '#2EB39B', 'Paint Commons · current · army-painter-fanatic-chart', '1fbd7e14-bf26-4eb1-9aee-085481f98e47'),
    ('the-army-painter', 'warpaints-fanatic', 'Aquamarine', 'WP3040', 'acrylic', '#5CC1C7', 'Paint Commons · current · army-painter-fanatic-chart', '0a078b3b-f21a-4e07-946e-37dc3a392523'),
    ('the-army-painter', 'warpaints-fanatic', 'Arctic Gem', 'WP3029', 'acrylic', '#0190CE', 'Paint Commons · current · army-painter-fanatic-chart', '64668561-f930-4a75-85bf-4963b85588aa'),
    ('the-army-painter', 'warpaints-fanatic', 'Army Green', 'WP3068', 'acrylic', '#4E6038', 'Paint Commons · current · army-painter-fanatic-chart', 'e37d540a-b9be-43f9-a99a-f90e8c9625fb'),
    ('the-army-painter', 'warpaints-fanatic', 'Ash Grey', 'WP3004', 'acrylic', '#8F9294', 'Paint Commons · current · army-painter-fanatic-chart', 'a906b029-20f6-4fb8-af49-d7081119984c'),
    ('the-army-painter', 'warpaints-fanatic', 'Augur Blue', 'WP3024', 'acrylic', '#B6C3E3', 'Paint Commons · current · army-painter-fanatic-chart', '1a9f67d0-2848-499e-a7d4-490ce942f29b'),
    ('the-army-painter', 'warpaints-fanatic', 'Autumn Sage', 'WP3064', 'acrylic', '#78AC95', 'Paint Commons · current · army-painter-fanatic-chart', '8fba8446-07fe-4303-9d25-029f1123fd90'),
    ('the-army-painter', 'warpaints-fanatic', 'Barbarian Flesh', 'WP3147', 'acrylic', '#F49A7D', 'Paint Commons · current · army-painter-fanatic-chart', '4578a49e-e117-4715-b067-f5a36cd7c905'),
    ('the-army-painter', 'warpaints-fanatic', 'Baron Blue', 'WP3023', 'acrylic', '#8497CA', 'Paint Commons · current · army-painter-fanatic-chart', '724b9dd1-db0e-45b3-aed7-64df1f9d9294'),
    ('the-army-painter', 'warpaints-fanatic', 'Barren Dune', 'WP3084', 'acrylic', '#DEBC6C', 'Paint Commons · current · army-painter-fanatic-chart', '09c0e7b9-0614-4b34-8e56-baf8d2257521'),
    ('the-army-painter', 'warpaints-fanatic', 'Basilisk Red', 'WP3115', 'acrylic', '#712836', 'Paint Commons · current · army-painter-fanatic-chart', 'a5720331-3b41-465b-82a9-4e56b2cfa9ae'),
    ('the-army-painter', 'warpaints-fanatic', 'Blood Chalice', 'WP3119', 'acrylic', '#D63E43', 'Paint Commons · current · army-painter-fanatic-chart', '72f6db0d-2ff1-4ed6-9f46-bb9d29bbbd73'),
    ('the-army-painter', 'warpaints-fanatic', 'Bony Spikes', 'WP3089', 'acrylic', '#E9D9C1', 'Paint Commons · current · army-painter-fanatic-chart', 'd0c9f177-9d04-46cd-8ac7-9290b408106b'),
    ('the-army-painter', 'warpaints-fanatic', 'Bootstrap Brown', 'WP3074', 'acrylic', '#4C332C', 'Paint Commons · current · army-painter-fanatic-chart', '70ffde91-ea4e-4b4c-ba90-2596043ef115'),
    ('the-army-painter', 'warpaints-fanatic', 'Brainmatter Beige', 'WP3011', 'acrylic', '#E4E2D8', 'Paint Commons · current · army-painter-fanatic-chart', '0a48e4ad-6fa0-4fa4-bad7-b33046383612'),
    ('the-army-painter', 'warpaints-fanatic', 'Brigade Grey', 'WP3006', 'acrylic', '#D8D8DA', 'Paint Commons · current · army-painter-fanatic-chart', '835b322f-4715-4208-bfa4-37e8d0af6dbc'),
    ('the-army-painter', 'warpaints-fanatic', 'Brigadine Brown', 'WP3073', 'acrylic', '#2C241F', 'Paint Commons · current · army-painter-fanatic-chart', '245686a7-5979-44a0-9173-f9f3acda985f'),
    ('the-army-painter', 'warpaints-fanatic', 'Bright Sapphire', 'WP3030', 'acrylic', '#94CFF0', 'Paint Commons · current · army-painter-fanatic-chart', '02bf66aa-4b4d-433d-bfa7-f9f1b4c34f1a'),
    ('the-army-painter', 'warpaints-fanatic', 'Brush-On Primer', null, 'primer', '#727475', 'Paint Commons · current · arcturus-miniature-paints', '78d1ec83-c943-4c43-96a9-0729e4354079'),
    ('the-army-painter', 'warpaints-fanatic', 'Buffed Hide', 'WP3114', 'acrylic', '#B77867', 'Paint Commons · current · army-painter-fanatic-chart', '425d87cd-85f8-4ad5-b5d6-caff63375033'),
    ('the-army-painter', 'warpaints-fanatic', 'Burning Ore', 'WP3098', 'acrylic', '#ED5717', 'Paint Commons · current · army-painter-fanatic-chart', 'ac99a4c2-cc6d-47fc-9186-8105e1b5bdf1'),
    ('the-army-painter', 'warpaints-fanatic', 'Burnt Turf', 'WP3083', 'acrylic', '#C19C50', 'Paint Commons · current · army-painter-fanatic-chart', '2b122661-7029-4a63-9ab4-693990d55674'),
    ('the-army-painter', 'warpaints-fanatic', 'Camouflage Green', 'WP3069', 'acrylic', '#627247', 'Paint Commons · current · army-painter-fanatic-chart', '1da97a40-969a-491b-ad4b-07fae7f7dd71'),
    ('the-army-painter', 'warpaints-fanatic', 'Carnelian Skin', 'WP3151', 'acrylic', '#644245', 'Paint Commons · current · army-painter-fanatic-chart', 'd1a0663e-9da9-401b-a077-f33dc2f3932b'),
    ('the-army-painter', 'warpaints-fanatic', 'Command Khaki', 'WP3077', 'acrylic', '#B99889', 'Paint Commons · current · army-painter-fanatic-chart', '7dac56f6-627e-4c3d-934f-89b73ea50502'),
    ('the-army-painter', 'warpaints-fanatic', 'Company Grey', 'WP3005', 'acrylic', '#C5C6C9', 'Paint Commons · current · army-painter-fanatic-chart', 'fc48ae0f-31e9-43a7-ae9c-77166ba796f2'),
    ('the-army-painter', 'warpaints-fanatic', 'Crystal Blue', 'WP3028', 'acrylic', '#006CB4', 'Paint Commons · current · army-painter-fanatic-chart', 'ce654dfb-1a51-47b4-8707-0d99148d6995'),
    ('the-army-painter', 'warpaints-fanatic', 'Cultist Purple', 'WP3129', 'acrylic', '#6C5AA1', 'Paint Commons · current · army-painter-fanatic-chart', 'd48958d0-394f-4cf4-aab8-dd537c4854d5'),
    ('the-army-painter', 'warpaints-fanatic', 'Daemonic Yellow', 'WP3093', 'acrylic', '#FECB00', 'Paint Commons · current · army-painter-fanatic-chart', '11a2b7e7-e521-451a-887f-c9e9b7513f1e'),
    ('the-army-painter', 'warpaints-fanatic', 'Deep Azure', 'WP3037', 'acrylic', '#006A78', 'Paint Commons · current · army-painter-fanatic-chart', '36b53c7c-22ca-4a71-9e36-c941c7653b47'),
    ('the-army-painter', 'warpaints-fanatic', 'Deep Grey', 'WP3002', 'acrylic', '#535663', 'Paint Commons · current · army-painter-fanatic-chart', '329d58a5-8504-4924-a550-aa5c8e114e31'),
    ('the-army-painter', 'warpaints-fanatic', 'Deep Ocean Blue', 'WP3031', 'acrylic', '#223242', 'Paint Commons · current · army-painter-fanatic-chart', 'e90c6166-d42a-409c-88da-2e83c75cc804'),
    ('the-army-painter', 'warpaints-fanatic', 'Demigod Flames', 'WP3091', 'acrylic', '#D37933', 'Paint Commons · current · army-painter-fanatic-chart', '24579dc7-6cac-4bc8-b4d0-abf713bb596f'),
    ('the-army-painter', 'warpaints-fanatic', 'Desert Yellow', 'WP3081', 'acrylic', '#897440', 'Paint Commons · current · army-painter-fanatic-chart', 'd7b8e83e-be22-4728-920f-443fe54daa7e'),
    ('the-army-painter', 'warpaints-fanatic', 'Diabolic Plum', 'WP3133', 'acrylic', '#56286A', 'Paint Commons · current · army-painter-fanatic-chart', '570dcbc7-22f2-41bb-9579-1cb9e5546515'),
    ('the-army-painter', 'warpaints-fanatic', 'Diviner Light', 'WP3138', 'acrylic', '#D8A2C8', 'Paint Commons · current · army-painter-fanatic-chart', '4a3ba1d3-ec1b-4e54-adaa-abdce71d714b'),
    ('the-army-painter', 'warpaints-fanatic', 'Doomfire Drab', 'WP3126', 'acrylic', '#FBDCEA', 'Paint Commons · current · army-painter-fanatic-chart', '43a77de7-5c1e-4d68-a0d7-7ab4be320e32'),
    ('the-army-painter', 'warpaints-fanatic', 'Dorado Skin', 'WP3161', 'acrylic', '#EECA9F', 'Paint Commons · current · army-painter-fanatic-chart', 'f0aac593-6ebf-4c1a-8779-7e189be0783f'),
    ('the-army-painter', 'warpaints-fanatic', 'Dragon Red', 'WP3117', 'acrylic', '#BE2131', 'Paint Commons · current · army-painter-fanatic-chart', 'ea7eb187-5800-4abc-892f-48aa99147d75'),
    ('the-army-painter', 'warpaints-fanatic', 'Dryad Brown', 'WP3111', 'acrylic', '#643B2E', 'Paint Commons · current · army-painter-fanatic-chart', '63f7626f-5d8d-4a06-892d-59debff06fa5'),
    ('the-army-painter', 'warpaints-fanatic', 'Dusty Skull', 'WP3085', 'acrylic', '#91856E', 'Paint Commons · current · army-painter-fanatic-chart', '7335a38d-2182-4658-8517-47d80f4ea908'),
    ('the-army-painter', 'warpaints-fanatic-effects', 'Dark Rust', null, 'effect', null, 'Paint Commons · current', 'f453a8de-99ee-4c0d-b538-658becd1501d'),
    ('the-army-painter', 'warpaints-fanatic-effects', 'Data System Glow', null, 'effect', null, 'Paint Commons · current', 'f03e420d-0098-4144-95dc-4732c5e7b706'),
    ('the-army-painter', 'warpaints-fanatic-effects', 'Disgusting Slime', null, 'effect', '#CBB503', 'Paint Commons · current · miniature-paints', '1c54f361-d43d-4c22-bfba-965c4aef6368'),
    ('the-army-painter', 'warpaints-fanatic-effects', 'Dry Blood', null, 'effect', '#24000E', 'Paint Commons · current · arcturus-miniature-paints', '3489633d-df6b-44b7-9c46-7ffaf1c57eea'),
    ('the-army-painter', 'warpaints-fanatic-effects', 'Fresh Rust', null, 'effect', '#C25428', 'Paint Commons · current · arcturus-miniature-paints', 'a564b32f-381a-40e1-a8b2-843af63af83f'),
    ('the-army-painter', 'warpaints-fanatic-effects', 'Lens Flare Glow', null, 'effect', '#FFF464', 'Paint Commons · current · arcturus-miniature-paints', '9b4a0d6e-fdb3-4dca-b660-041a1f054eb5'),
    ('the-army-painter', 'warpaints-fanatic-effects', 'Oil Stains', null, 'effect', null, 'Paint Commons · current', '6c348cc1-c406-4e89-bb4f-64a0df17eddf'),
    ('the-army-painter', 'warpaints-fanatic-effects', 'Oozing Vomit', null, 'effect', '#7B5C1D', 'Paint Commons · current · arcturus-miniature-paints', 'e3207ead-c112-4878-9923-6e431d847a81'),
    ('the-army-painter', 'warpaints-fanatic-effects', 'Plasma Coil Glow', null, 'effect', '#5ECDF4', 'Paint Commons · current · arcturus-miniature-paints', 'aeab2ef1-0d0c-46d9-a4a5-8ec6c933786a')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('the-army-painter', 'warpaints-fanatic-effects', 'Power Node Glow', null, 'effect', '#F286B5', 'Paint Commons · current · arcturus-miniature-paints', '487d8b3c-b30d-4ad9-ab0b-fbaa31863f1d'),
    ('the-army-painter', 'warpaints-fanatic-effects', 'Radiation Glow', null, 'effect', '#FBB375', 'Paint Commons · current · arcturus-miniature-paints', '88c83eb0-6e2d-466d-a4ee-caf245c4cb19'),
    ('the-army-painter', 'warpaints-fanatic-effects', 'True Blood', null, 'effect', '#8D0422', 'Paint Commons · current · arcturus-miniature-paints', 'ac48d231-81f7-4c3b-8206-bdc6d7fe20a3'),
    ('the-army-painter', 'warpaints-fanatic-effects', 'Verdigris', null, 'effect', null, 'Paint Commons · current', '8a8fd586-aeb5-4e96-af46-04e47dfa4551'),
    ('the-army-painter', 'warpaints-fanatic-effects', 'Warpaints Retarder', null, 'effect', null, 'Paint Commons · current', 'ea519e99-1c8d-4ec2-9345-c9a14e0ddefe'),
    ('the-army-painter', 'warpaints-fanatic', 'Elder Flower', 'WP3141', 'acrylic', '#AB5578', 'Paint Commons · current · army-painter-fanatic-chart', '73dfdf79-f05c-432a-8bf6-139b4b4bbbe2'),
    ('the-army-painter', 'warpaints-fanatic', 'Electric Lime', 'WP3058', 'acrylic', '#BDD000', 'Paint Commons · current · army-painter-fanatic-chart', 'f056f6e0-2a93-4507-b2e3-884960426443'),
    ('the-army-painter', 'warpaints-fanatic', 'Emerald Forest', 'WP3055', 'acrylic', '#55AF30', 'Paint Commons · current · army-painter-fanatic-chart', '3aded643-77f2-4998-8c5f-e42954e591d5'),
    ('the-army-painter', 'warpaints-fanatic', 'Enchanted Pink', 'WP3137', 'acrylic', '#B867A4', 'Paint Commons · current · army-painter-fanatic-chart', '8521d03b-6921-40b4-a9b5-d7124fff8c4a'),
    ('the-army-painter', 'warpaints-fanatic', 'Eternal Hunt', 'WP3052', 'acrylic', '#179239', 'Paint Commons · current · army-painter-fanatic-chart', 'da6ea1bc-2ef7-416a-a921-b1ea3dce77fb'),
    ('the-army-painter', 'warpaints-fanatic', 'Evergreen Fog', 'WP3061', 'acrylic', '#3D665E', 'Paint Commons · current · army-painter-fanatic-chart', '431180de-c125-435f-9a3e-e67b0cf11e55'),
    ('the-army-painter', 'warpaints-fanatic', 'Ferocious Green', 'WP3054', 'acrylic', '#75BC69', 'Paint Commons · current · army-painter-fanatic-chart', '0b0d86de-1ef7-46ba-88cc-ae43d94cc735'),
    ('the-army-painter', 'warpaints-fanatic', 'Fiendish Yellow', 'WP3092', 'acrylic', '#E49D0E', 'Paint Commons · current · army-painter-fanatic-chart', '308fc886-259b-4ef6-8813-5004247c39d5'),
    ('the-army-painter', 'warpaints-fanatic', 'Figgy Pink', 'WP3143', 'acrylic', '#E6B3C8', 'Paint Commons · current · army-painter-fanatic-chart', 'e43ba93b-662b-4f8e-9310-39c5e7c1f004'),
    ('the-army-painter', 'warpaints-fanatic', 'Flickering Flame', 'WP3100', 'acrylic', '#F28629', 'Paint Commons · current · army-painter-fanatic-chart', 'e3692a41-eac7-428f-89ca-a3509c340177'),
    ('the-army-painter', 'warpaints-fanatic', 'Forbidden Fruit', 'WP3142', 'acrylic', '#D18DA8', 'Paint Commons · current · army-painter-fanatic-chart', '0f2de54e-4be4-40a3-b2f7-599a330f4d91'),
    ('the-army-painter', 'warpaints-fanatic', 'Forest Faun', 'WP3065', 'acrylic', '#A7C9AB', 'Paint Commons · current · army-painter-fanatic-chart', 'ec7bf6e6-eb43-48fd-bf3e-97ef4d9284c2'),
    ('the-army-painter', 'warpaints-fanatic', 'Frost Blue', 'WP3018', 'acrylic', '#A5C2DE', 'Paint Commons · current · army-painter-fanatic-chart', '5a067a91-9356-4baa-bfc7-c577db4a6f07'),
    ('the-army-painter', 'warpaints-fanatic', 'Fur Brown', 'WP3112', 'acrylic', '#7D4742', 'Paint Commons · current · army-painter-fanatic-chart', '37641f07-4fc3-4980-9187-ef798abc3cb0'),
    ('the-army-painter', 'warpaints-fanatic', 'Gargoyle Grey', 'WP3008', 'acrylic', '#B1AC9C', 'Paint Commons · current · army-painter-fanatic-chart', 'aa11ade2-571a-40a9-b832-4486085d7a92'),
    ('the-army-painter', 'warpaints-fanatic', 'Glowing Inferno', 'WP3101', 'acrylic', '#F59829', 'Paint Commons · current · army-painter-fanatic-chart', '6c9c4b8f-3795-40b4-b2a2-506d2d946073'),
    ('the-army-painter', 'warpaints-fanatic', 'Gothic Blue', 'WP3020', 'acrylic', '#2A3971', 'Paint Commons · current · army-painter-fanatic-chart', '620b5108-e217-4419-bac0-fe0394d16850'),
    ('the-army-painter', 'warpaints-fanatic', 'Great Hall Grey', 'WP3009', 'acrylic', '#C4BDAF', 'Paint Commons · current · army-painter-fanatic-chart', '7da64fc2-585d-4d9b-ab0a-7d9da2782d1e'),
    ('the-army-painter', 'warpaints-fanatic', 'Greenskin', 'WP3051', 'acrylic', '#066D2C', 'Paint Commons · current · army-painter-fanatic-chart', '68861306-8127-42cb-be48-6e6a2a1b3fff'),
    ('the-army-painter', 'warpaints-fanatic', 'Grey Castle', 'WP3007', 'acrylic', '#9B9A8F', 'Paint Commons · current · army-painter-fanatic-chart', '80711665-9ae0-42b7-96c0-57eb141ad25e'),
    ('the-army-painter', 'warpaints-fanatic', 'Grotesque Green', 'WP3072', 'acrylic', '#B8C89F', 'Paint Commons · current · army-painter-fanatic-chart', '55713d4d-7b40-427b-b50b-25a2ee5b1785'),
    ('the-army-painter', 'warpaints-fanatic', 'Guardian Green', 'WP3050', 'acrylic', '#216143', 'Paint Commons · current · army-painter-fanatic-chart', '078265c0-53b8-4315-9422-656ea42e7536'),
    ('the-army-painter', 'warpaints-fanatic', 'Hexed Violet', 'WP3130', 'acrylic', '#9482BA', 'Paint Commons · current · army-painter-fanatic-chart', '20d8b5b9-0c6f-4833-9c63-7806c761e7e6'),
    ('the-army-painter', 'warpaints-fanatic', 'Hydra Turquoise', 'WP3038', 'acrylic', '#008F94', 'Paint Commons · current · army-painter-fanatic-chart', '88ad56ad-f560-4b43-9f7a-d37d73b5ad21'),
    ('the-army-painter', 'warpaints-fanatic', 'Ice Yellow', 'WP3096', 'acrylic', '#FFEFAE', 'Paint Commons · current · army-painter-fanatic-chart', 'a763e9e4-3c47-4800-b137-9785db393335'),
    ('the-army-painter', 'warpaints-fanatic', 'Imperial Navy', 'WP3025', 'acrylic', '#003560', 'Paint Commons · current · army-painter-fanatic-chart', 'b47a530b-7f1e-42d8-ad68-7b0041683bb5'),
    ('the-army-painter', 'warpaints-fanatic', 'Impish Rouge', 'WP3122', 'acrylic', '#D94C95', 'Paint Commons · current · army-painter-fanatic-chart', 'f2254db5-a0aa-4265-872c-eaf9c8dab201'),
    ('the-army-painter', 'warpaints-fanatic', 'Inner Light', 'WP3102', 'acrylic', '#FDCA53', 'Paint Commons · current · army-painter-fanatic-chart', '17936159-3f53-497b-9572-1200cca8bf67'),
    ('the-army-painter', 'warpaints-fanatic', 'Jasper Skin', 'WP3154', 'acrylic', '#BE7772', 'Paint Commons · current · army-painter-fanatic-chart', 'a2ce1e09-552f-4c19-85fb-3e4cbb14eb59'),
    ('the-army-painter', 'warpaints-fanatic', 'Kraken Lavender', 'WP3132', 'acrylic', '#DCCFE6', 'Paint Commons · current · army-painter-fanatic-chart', 'b6dd58af-9700-427e-9e74-693216d41374'),
    ('the-army-painter', 'warpaints-fanatic', 'Lava Orange', 'WP3099', 'acrylic', '#F07500', 'Paint Commons · current · army-painter-fanatic-chart', 'fe66f22c-ac9e-4ba7-8961-16481551291b'),
    ('the-army-painter', 'warpaints-fanatic', 'Leafy Green', 'WP3056', 'acrylic', '#72B61C', 'Paint Commons · current · army-painter-fanatic-chart', '6842373f-a568-4396-9de8-3f0664903d13'),
    ('the-army-painter', 'warpaints-fanatic', 'Leather Brown', 'WP3075', 'acrylic', '#694433', 'Paint Commons · current · army-painter-fanatic-chart', 'e40da438-24f2-4d10-aff3-350025adb0cb'),
    ('the-army-painter', 'warpaints-fanatic', 'Legendary Red', 'WP3105', 'acrylic', '#EA3A30', 'Paint Commons · current · army-painter-fanatic-chart', '0231cb61-33fb-4d15-a9b4-f0d716a00778'),
    ('the-army-painter', 'warpaints-fanatic', 'Leopard Stone Skin', 'WP3156', 'acrylic', '#E9B9B3', 'Paint Commons · current · army-painter-fanatic-chart', '96f1583e-e42f-4859-b456-7d4af5b30fa8'),
    ('the-army-painter', 'warpaints-fanatic', 'Magecast Magenta', 'WP3134', 'acrylic', '#6F328A', 'Paint Commons · current · army-painter-fanatic-chart', '6fa36027-bf82-47d3-a604-498b76e6216f'),
    ('the-army-painter', 'warpaints-fanatic', 'Marine Mist', 'WP3042', 'acrylic', '#9ED5D3', 'Paint Commons · current · army-painter-fanatic-chart', '80406b66-5308-47db-afa8-ab18f9d41df8'),
    ('the-army-painter', 'warpaints-fanatic', 'Matt Black', 'WP3001', 'acrylic', '#000000', 'Paint Commons · current · army-painter-fanatic-chart', '952cc145-ff4a-4945-aa3f-c977193b6a6d'),
    ('the-army-painter', 'warpaints-fanatic', 'Matt White', 'WP3012', 'acrylic', '#FFFFFF', 'Paint Commons · current · miniature-paints', '3e81d73e-1fd6-4ec4-89f9-ede640e04a95'),
    ('the-army-painter', 'warpaints-fanatic', 'Medieval Forest', 'WP3062', 'acrylic', '#447B6B', 'Paint Commons · current · army-painter-fanatic-chart', '76596d0b-ce0c-490b-a1aa-fafb06cb48c4'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Bright Gold', null, 'metallic', '#FECA03', 'Paint Commons · current · army-painter-fanatic-chart', 'e95b9d2e-e8e2-4514-b716-93124004143b'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Cobalt Metal', null, 'metallic', '#2E4249', 'Paint Commons · current · arcturus-miniature-paints', 'db21ff68-c2bc-4f8b-8ca7-566367b03299'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Dark Emerald', null, 'metallic', '#3B4A25', 'Paint Commons · current · arcturus-miniature-paints', 'e59a2f28-5a42-4883-845d-fbc1ae3746be'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Death Metal', null, 'metallic', '#443E32', 'Paint Commons · current · army-painter-fanatic-chart', 'cdefeb38-06b2-4c4c-8c57-1d1a6287f1ee'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Evil Chrome', null, 'metallic', '#5B3B2F', 'Paint Commons · current · arcturus-miniature-paints', '30887ec9-e88a-48b4-aad8-b34582491606'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Gemstone Red', null, 'metallic', '#821D23', 'Paint Commons · current · arcturus-miniature-paints', 'f5b7eb83-b3df-4e45-a313-312d4acb7b8f'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Glittering Green', null, 'metallic', '#2E794A', 'Paint Commons · current · arcturus-miniature-paints', '96bcfdc9-4189-4a90-a065-b41a9bbbcfb2'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Greedy Gold', null, 'metallic', '#745218', 'Paint Commons · current · arcturus-miniature-paints', '91001679-2353-4dae-8703-250dbd75bfda'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Gun Metal', null, 'metallic', '#828483', 'Paint Commons · current · army-painter-fanatic-chart', '6da16d13-75d2-4daf-b572-76e7335c3d51'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Mithril', null, 'metallic', '#FFFFFF', 'Paint Commons · current · army-painter-fanatic-chart', 'f8026706-63bc-40d8-9fb9-95a3d103bfbf'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Plate Mail Metal', null, 'metallic', '#686A6E', 'Paint Commons · current · arcturus-miniature-paints', '06b7c4b7-b76b-4c58-a7de-5d1671ebf851'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Red Copper', null, 'metallic', '#4D2C30', 'Paint Commons · current · arcturus-miniature-paints', '3b08f6b2-b456-437a-b057-2c33bb2675bd'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Rough Iron', null, 'metallic', '#352D25', 'Paint Commons · current · arcturus-miniature-paints', '3af41b9c-2f03-4444-b88e-bd0cb0d41dc9'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Shining Silver', null, 'metallic', '#86888C', 'Paint Commons · current · arcturus-miniature-paints', '53d4eccc-a579-44de-917e-21d5258a3525'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Tainted Gold', null, 'metallic', '#575235', 'Paint Commons · current · arcturus-miniature-paints', '6d29d897-9958-4b7e-a2fd-ba3178841c75'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'True Brass', null, 'metallic', '#C7BAA4', 'Paint Commons · current · army-painter-fanatic-chart', '545344a5-f70a-4f1c-8c5d-66c89a0c32ed'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'True Copper', null, 'metallic', '#CE8252', 'Paint Commons · current · army-painter-fanatic-chart', 'fbf8dc32-50c4-44c4-a14a-e936174da1c1'),
    ('the-army-painter', 'warpaints-fanatic-metallic', 'Weapon Bronze', null, 'metallic', '#955610', 'Paint Commons · current · arcturus-miniature-paints', 'b19449a4-8a6d-4f8b-8947-307d7a848976'),
    ('the-army-painter', 'warpaints-fanatic', 'Mocca Skin', 'WP3159', 'acrylic', '#896B5A', 'Paint Commons · current · army-painter-fanatic-chart', '1569a452-91c9-4839-88c3-837687cefa3b'),
    ('the-army-painter', 'warpaints-fanatic', 'Moldy Wine', 'WP3140', 'acrylic', '#81344E', 'Paint Commons · current · army-painter-fanatic-chart', '141042a5-eeaf-4569-986f-2ccd664a49af'),
    ('the-army-painter', 'warpaints-fanatic', 'Molten Lava', 'WP3097', 'acrylic', '#EA4326', 'Paint Commons · current · army-painter-fanatic-chart', '3ecdcff4-d526-4e76-a32f-0110e86dccf5'),
    ('the-army-painter', 'warpaints-fanatic', 'Moonstone Skin', 'WP3145', 'acrylic', '#C87B71', 'Paint Commons · current · army-painter-fanatic-chart', '8c2b2cef-7c0e-4e8e-8228-02781c5aa9fb'),
    ('the-army-painter', 'warpaints-fanatic', 'Mossy Green', 'WP3066', 'acrylic', '#B7DCBE', 'Paint Commons · current · army-painter-fanatic-chart', '20b4be34-09fe-4803-9c01-a2d4c703fac2'),
    ('the-army-painter', 'warpaints-fanatic', 'Mulled Berry', 'WP3139', 'acrylic', '#663746', 'Paint Commons · current · army-painter-fanatic-chart', '430568a7-5831-41d5-92a9-1ff88c68fca4'),
    ('the-army-painter', 'warpaints-fanatic', 'Necrotic Flesh', 'WP3071', 'acrylic', '#A1AC82', 'Paint Commons · current · army-painter-fanatic-chart', '25d89969-2a27-4bd9-904b-97918baca4a0'),
    ('the-army-painter', 'warpaints-fanatic', 'Neptune Glow', 'WP3041', 'acrylic', '#80CBD1', 'Paint Commons · current · army-painter-fanatic-chart', 'bf21e568-07b6-499a-9536-df1fd0448a03'),
    ('the-army-painter', 'warpaints-fanatic', 'Night Sky', 'WP3013', 'acrylic', '#394858', 'Paint Commons · current · army-painter-fanatic-chart', 'ef520854-48e3-45be-a140-0613309a56b1'),
    ('the-army-painter', 'warpaints-fanatic', 'Oak Brown', 'WP3109', 'acrylic', '#3C2C29', 'Paint Commons · current · army-painter-fanatic-chart', '273d1134-bb33-4add-b334-667c4ad7d7cc'),
    ('the-army-painter', 'warpaints-fanatic', 'Obsidian Skin', 'WP3157', 'acrylic', '#4B4344', 'Paint Commons · current · army-painter-fanatic-chart', 'eccae386-f5cf-46aa-bfb9-e07944c5a47d'),
    ('the-army-painter', 'warpaints-fanatic', 'Olive Drab', 'WP3070', 'acrylic', '#728552', 'Paint Commons · current · army-painter-fanatic-chart', 'b5003571-667b-4225-b9e3-23b048b6c250'),
    ('the-army-painter', 'warpaints-fanatic', 'Onyx Skin', 'WP3158', 'acrylic', '#6C4F48', 'Paint Commons · current · army-painter-fanatic-chart', 'bf17d503-9d78-4198-af7e-1558964bd591'),
    ('the-army-painter', 'warpaints-fanatic', 'Opal Skin', 'WP3149', 'acrylic', '#FBD5C7', 'Paint Commons · current · army-painter-fanatic-chart', '88ed7210-21fe-4ab7-bc18-f88c8116423d'),
    ('the-army-painter', 'warpaints-fanatic', 'Pale Sand', 'WP3090', 'acrylic', '#F2ECD7', 'Paint Commons · current · army-painter-fanatic-chart', '12ce2aab-d368-42a5-9174-67a537e08021'),
    ('the-army-painter', 'warpaints-fanatic', 'Paratrooper Tan', 'WP3076', 'acrylic', '#9E7B6C', 'Paint Commons · current · army-painter-fanatic-chart', '3d07c1b1-fab7-40e6-863f-9e05f04fff2f'),
    ('the-army-painter', 'warpaints-fanatic', 'Patagon Pine', 'WP3063', 'acrylic', '#64937D', 'Paint Commons · current · army-painter-fanatic-chart', 'fcf7516b-7ef1-422f-9253-327afe9f2606')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('the-army-painter', 'warpaints-fanatic', 'Pearl Skin', 'WP3150', 'acrylic', '#FDE6DC', 'Paint Commons · current · army-painter-fanatic-chart', '54a0eb6e-802b-4f65-ae31-2e73bbb92011'),
    ('the-army-painter', 'warpaints-fanatic', 'Phalanx Blue', 'WP3034', 'acrylic', '#0086AD', 'Paint Commons · current · army-painter-fanatic-chart', 'f27f6318-664b-4a59-8c9f-48a505d436d0'),
    ('the-army-painter', 'warpaints-fanatic', 'Pharaoh Guard', 'WP3045', 'acrylic', '#00765C', 'Paint Commons · current · army-painter-fanatic-chart', 'bad87bd1-0d64-4597-a960-e6a187eeed8b'),
    ('the-army-painter', 'warpaints-fanatic', 'Pink Potion', 'WP3125', 'acrylic', '#F7BCD5', 'Paint Commons · current · army-painter-fanatic-chart', '712c670e-4ca2-4050-a3a9-f452c98a8a53'),
    ('the-army-painter', 'warpaints-fanatic', 'Pixie Pink', 'WP3123', 'acrylic', '#D96AA5', 'Paint Commons · current · army-painter-fanatic-chart', 'ceee289c-6a9a-43e7-b0e0-2be96ef51d35'),
    ('the-army-painter', 'warpaints-fanatic', 'Prairie Ochre', 'WP3080', 'acrylic', '#6F683E', 'Paint Commons · current · army-painter-fanatic-chart', 'da7c9bb0-cc0a-4b86-9c62-60b3926f7a7e'),
    ('the-army-painter', 'warpaints-fanatic', 'Pure Red', 'WP3118', 'acrylic', '#B90119', 'Paint Commons · current · army-painter-fanatic-chart', '9383ff2f-fe90-4944-a19d-25ee4b7dbc35'),
    ('the-army-painter', 'warpaints-fanatic', 'Quartz Skin', 'WP3162', 'acrylic', '#F1D4B5', 'Paint Commons · current · army-painter-fanatic-chart', '0808a091-47ff-4464-a576-ce8ec21a01ed'),
    ('the-army-painter', 'warpaints-fanatic', 'Raging Rose', 'WP3120', 'acrylic', '#E55D5A', 'Paint Commons · current · army-painter-fanatic-chart', '4692130e-3fb2-4593-9662-4777696a7db4'),
    ('the-army-painter', 'warpaints-fanatic', 'Raging Rouge', 'WP3108', 'acrylic', '#F28E7F', 'Paint Commons · current · army-painter-fanatic-chart', 'c0f58d90-8681-4db9-8859-26ed1bf57528'),
    ('the-army-painter', 'warpaints-fanatic', 'Rainforest', 'WP3057', 'acrylic', '#8BBD0D', 'Paint Commons · current · army-painter-fanatic-chart', 'f9a0483b-03a0-46c2-8745-94ef10cd38d3'),
    ('the-army-painter', 'warpaints-fanatic', 'Regal Blue', 'WP3026', 'acrylic', '#004A84', 'Paint Commons · current · army-painter-fanatic-chart', '5a89058a-c50b-40be-96cd-0eaeda0d9f34'),
    ('the-army-painter', 'warpaints-fanatic', 'Resplendent Red', 'WP3103', 'acrylic', '#992426', 'Paint Commons · current · army-painter-fanatic-chart', '7f966858-48a5-4f00-ac77-231cd5f6c542'),
    ('the-army-painter', 'warpaints-fanatic', 'Royal Blue', 'WP3027', 'acrylic', '#0057A5', 'Paint Commons · current · army-painter-fanatic-chart', 'f6083de5-2877-485a-be40-22510e10512c'),
    ('the-army-painter', 'warpaints-fanatic', 'Ruby Skin', 'WP3148', 'acrylic', '#F8BCA8', 'Paint Commons · current · army-painter-fanatic-chart', '43c44489-91ef-4ef4-a9d7-da42b93348e8'),
    ('the-army-painter', 'warpaints-fanatic', 'Ruddy Umber', 'WP3113', 'acrylic', '#9B5B4D', 'Paint Commons · current · army-painter-fanatic-chart', '6c1b8b03-2672-4197-ab66-b604cb0755dc'),
    ('the-army-painter', 'warpaints-fanatic', 'Runic Cobalt', 'WP3017', 'acrylic', '#7B97B3', 'Paint Commons · current · army-painter-fanatic-chart', 'c963cc1a-51a0-494c-8681-4592365e5069'),
    ('the-army-painter', 'warpaints-fanatic', 'Sacred Scarlet', 'WP3106', 'acrylic', '#EC563E', 'Paint Commons · current · army-painter-fanatic-chart', 'd3e13741-7a78-4ecf-89f1-fe4f0bc4bb9d'),
    ('the-army-painter', 'warpaints-fanatic', 'Scarab Green', 'WP3043', 'acrylic', '#1F3C42', 'Paint Commons · current · army-painter-fanatic-chart', '4386653d-f726-4b7a-85b7-9fd3e8d766c9'),
    ('the-army-painter', 'warpaints-fanatic', 'Shieldwall Blue', 'WP3035', 'acrylic', '#009FC7', 'Paint Commons · current · army-painter-fanatic-chart', '5a74e0d3-5326-4d16-b29c-6632a6b69318'),
    ('the-army-painter', 'warpaints-fanatic', 'Skeleton Bone', 'WP3087', 'acrylic', '#C6BA98', 'Paint Commons · current · army-painter-fanatic-chart', '19abd2a0-aed6-4c2f-91fd-01c70331f1bb'),
    ('the-army-painter', 'warpaints-fanatic', 'Space Dust', 'WP3095', 'acrylic', '#FFE481', 'Paint Commons · current · army-painter-fanatic-chart', 'b2283c3d-f298-4803-a9c2-6cc99916f3d0'),
    ('the-army-painter', 'warpaints-fanatic', 'Spellbound Fuchsia', 'WP3136', 'acrylic', '#B04492', 'Paint Commons · current · army-painter-fanatic-chart', '886f8a66-f9c7-4c88-8e68-6769c34f8d54'),
    ('the-army-painter', 'warpaints-fanatic', 'Stratos Blue', 'WP3015', 'acrylic', '#32628E', 'Paint Commons · current · army-painter-fanatic-chart', 'e9331cb1-50ff-41ad-8820-ada5e1644aa7'),
    ('the-army-painter', 'warpaints-fanatic', 'Talisman Teal', 'WP3046', 'acrylic', '#00A485', 'Paint Commons · current · army-painter-fanatic-chart', '4be1c34f-e467-46ea-be57-28a9f5827ace'),
    ('the-army-painter', 'warpaints-fanatic', 'Temple Gate Teal', 'WP3044', 'acrylic', '#005E4F', 'Paint Commons · current · army-painter-fanatic-chart', 'b7b24798-c1e1-4504-92b2-bfcc97635afc'),
    ('the-army-painter', 'warpaints-fanatic', 'Terrestrial Titan', 'WP3127', 'acrylic', '#363246', 'Paint Commons · current · army-painter-fanatic-chart', 'f3a75aed-77f7-44f9-9919-933be0aabe9e'),
    ('the-army-painter', 'warpaints-fanatic', 'Thunderous Blue', 'WP3014', 'acrylic', '#355577', 'Paint Commons · current · army-painter-fanatic-chart', '1f6e3804-0342-4ab9-b86d-bb27e16664d2'),
    ('the-army-painter', 'warpaints-fanatic', 'Tidal Blue', 'WP3033', 'acrylic', '#006A93', 'Paint Commons · current · army-painter-fanatic-chart', '31fbb4c8-7644-4c93-9eae-4ab6fa20c18e'),
    ('the-army-painter', 'warpaints-fanatic', 'Tiger''s Eye Skin', 'WP3152', 'acrylic', '#944E4E', 'Paint Commons · current · army-painter-fanatic-chart', 'bd5ebe51-1a94-46f2-b034-8622d0b9057c'),
    ('the-army-painter', 'warpaints-fanatic', 'Tomb King Tan', 'WP3086', 'acrylic', '#AB9C7E', 'Paint Commons · current · army-painter-fanatic-chart', '090e44fe-60bf-4629-bd7e-c6012a3abb77'),
    ('the-army-painter', 'warpaints-fanatic', 'Topaz Skin', 'WP3153', 'acrylic', '#B5564D', 'Paint Commons · current · army-painter-fanatic-chart', 'e1e3e7ca-39bd-4467-9235-11ff2b19e602'),
    ('the-army-painter', 'warpaints-fanatic', 'Tourmaline Skin', 'WP3155', 'acrylic', '#E39D8B', 'Paint Commons · current · army-painter-fanatic-chart', '4c9cee05-0fba-4810-b8fe-c4f222ed052e'),
    ('the-army-painter', 'warpaints-fanatic', 'Tree Ancient', 'WP3110', 'acrylic', '#513930', 'Paint Commons · current · army-painter-fanatic-chart', '034539bb-1908-499e-8fa1-8f098c4c2693'),
    ('the-army-painter', 'warpaints-fanatic', 'Triumphant Navy', 'WP3019', 'acrylic', '#1B2B52', 'Paint Commons · current · army-painter-fanatic-chart', 'b2c40a57-de49-41f4-ac0e-d50be8900b76'),
    ('the-army-painter', 'warpaints-fanatic', 'Tundra Taupe', 'WP3079', 'acrylic', '#52533B', 'Paint Commons · current · army-painter-fanatic-chart', 'c7c6683b-a563-4d2e-bc57-2621d2c1fcb2'),
    ('the-army-painter', 'warpaints-fanatic', 'Turquoise Siren', 'WP3039', 'acrylic', '#28ADB4', 'Paint Commons · current · army-painter-fanatic-chart', 'cb650d91-2fb7-4403-b3d1-dc5a42c72605'),
    ('the-army-painter', 'warpaints-fanatic', 'Ultramarine Blue', 'WP3021', 'acrylic', '#264587', 'Paint Commons · current · army-painter-fanatic-chart', 'cd2b1a81-9639-4813-9dfe-676bc22fde00'),
    ('the-army-painter', 'warpaints-fanatic', 'Uniform Grey', 'WP3003', 'acrylic', '#727880', 'Paint Commons · current · army-painter-fanatic-chart', '120750e6-a172-4f57-8280-0eebf231985d'),
    ('the-army-painter', 'warpaints-fanatic', 'Urban Buff', 'WP3078', 'acrylic', '#DEBCAB', 'Paint Commons · current · army-painter-fanatic-chart', 'f6b9b9bc-7b4e-4e92-a043-e386131df908'),
    ('the-army-painter', 'warpaints-fanatic', 'Violent Vermillion', 'WP3107', 'acrylic', '#EF735A', 'Paint Commons · current · army-painter-fanatic-chart', '6272921b-3a2e-4165-8370-08a3a3410e7d'),
    ('the-army-painter', 'warpaints-fanatic', 'Violet Coven', 'WP3131', 'acrylic', '#B19CC8', 'Paint Commons · current · army-painter-fanatic-chart', '8fd1e6bc-94f5-458f-b3df-63c83b051e2d'),
    ('the-army-painter', 'warpaints-fanatic', 'Vivid Volt', 'WP3059', 'acrylic', '#D2DB39', 'Paint Commons · current · army-painter-fanatic-chart', '60266ee8-8673-4a56-8e32-cfc412c8c1f0'),
    ('the-army-painter', 'warpaints-fanatic', 'Warlock Magenta', 'WP3135', 'acrylic', '#843F90', 'Paint Commons · current · army-painter-fanatic-chart', '84d2339d-4a8a-4972-b07f-8a3be5c9d3aa'),
    ('the-army-painter', 'warpaints-fanatic', 'Warpaints Stabilizer', 'WP3171', 'effect', null, 'Paint Commons · current', '8e56d2f8-2c53-4587-9603-6704c5eaa425'),
    ('the-army-painter', 'warpaints-fanatic', 'Warped Yellow', 'WP3094', 'acrylic', '#FFD434', 'Paint Commons · current · army-painter-fanatic-chart', '542fdd73-9cc9-491a-9cca-e329ae47e04c'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Blue Tone', null, 'wash', '#132B47', 'Paint Commons · current · arcturus-miniature-paints', 'd2cd93d2-5424-4da7-bb23-abbeffde41f4'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Dark Blue Tone', null, 'wash', '#17202E', 'Paint Commons · current · arcturus-miniature-paints', '129cc614-b402-4bb4-8771-b9efa5841f66'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Dark Red Tone', null, 'wash', '#2E131A', 'Paint Commons · current · arcturus-miniature-paints', 'ca6f3d45-1dea-4866-8fae-fcd33f8d114f'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Dark Skin Shade', null, 'wash', '#53403C', 'Paint Commons · current · army-painter-fanatic-chart', '1f395938-4329-4ae0-9f9c-b344cc064c4c'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Dark Tone', null, 'wash', '#1F1F1F', 'Paint Commons · current · arcturus-miniature-paints', '43bc2145-b398-4f0e-bf69-02870174efe6'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Green Tone', null, 'wash', '#1F3625', 'Paint Commons · current · arcturus-miniature-paints', 'cb05756c-3e70-4cad-ab7d-2b04c61ecc4e'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Light Tone', null, 'wash', '#B87700', 'Paint Commons · current · arcturus-miniature-paints', 'f91a1af7-621b-4b5a-916c-684af03a27a6'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Magenta Tone', null, 'wash', '#590135', 'Paint Commons · current · arcturus-miniature-paints', 'e4392345-eaee-4b04-9f72-df89a68ba067'),
    ('the-army-painter', 'warpaints-fanatic', 'Wash Medium', null, 'medium', '#B1B3B4', 'Paint Commons · current · arcturus-miniature-paints', 'ca5ba450-4cce-43a1-bc5f-3c667384a0d3'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Military Shade', null, 'wash', '#494C1B', 'Paint Commons · current · arcturus-miniature-paints', '1a6d185a-14a3-48b5-8863-8854edc31e84'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Orange Tone', null, 'wash', '#64300F', 'Paint Commons · current · arcturus-miniature-paints', '28492f64-3c42-42fd-b343-9cbd229f16dd'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Purple Tone', null, 'wash', '#50375D', 'Paint Commons · current · arcturus-miniature-paints', 'e8024df9-eefa-4a37-8704-bb57349a1736'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Red Tone', null, 'wash', '#531F28', 'Paint Commons · current · arcturus-miniature-paints', 'e5f56415-b754-4d19-a06f-35290abd48bd'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Rust Tone', null, 'wash', '#452A11', 'Paint Commons · current · arcturus-miniature-paints', '7f6f0b28-b247-4b2e-b3d3-813b07d91345'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Sepia Tone', null, 'wash', '#AA5E02', 'Paint Commons · current · arcturus-miniature-paints', '02a14c5c-33bd-45b1-b38b-7804af52805a'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Soft Tone', null, 'wash', '#563D2A', 'Paint Commons · current · arcturus-miniature-paints', 'ae0dcd3a-0c50-4beb-87f7-b7198970752e'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Strong Skin Shade', null, 'wash', '#442824', 'Paint Commons · current · arcturus-miniature-paints', '20f818a5-ad57-401b-9a23-6cd774e65428'),
    ('the-army-painter', 'warpaints-fanatic-wash', 'Strong Tone', null, 'wash', '#47331B', 'Paint Commons · current · arcturus-miniature-paints', 'b8e21ba0-0896-4624-8f9d-1edf9d9979ec'),
    ('the-army-painter', 'warpaints-fanatic', 'Wasteland Clay', 'WP3082', 'acrylic', '#A98C4E', 'Paint Commons · current · army-painter-fanatic-chart', '9ec4a894-3b1e-4c05-9992-2ff720104368'),
    ('the-army-painter', 'warpaints-fanatic', 'Weird Elixir', 'WP3124', 'acrylic', '#E395BE', 'Paint Commons · current · army-painter-fanatic-chart', 'af6cb063-8d50-488e-b890-15d995aa1cc7'),
    ('the-army-painter', 'warpaints-fanatic', 'Wicked Pink', 'WP3121', 'acrylic', '#CD0079', 'Paint Commons · current · army-painter-fanatic-chart', '44cc1094-8fa0-452f-a9de-efb6e940c311'),
    ('the-army-painter', 'warpaints-fanatic', 'Wild Green', 'WP3053', 'acrylic', '#3BAB41', 'Paint Commons · current · army-painter-fanatic-chart', '6e281e51-36b6-4ba6-8229-33ad16c256ca'),
    ('the-army-painter', 'warpaints-fanatic', 'Wilted Rose', 'WP3144', 'acrylic', '#EEC8DA', 'Paint Commons · current · army-painter-fanatic-chart', 'fd509dad-3a55-4274-bd12-25290413a4c9'),
    ('the-army-painter', 'warpaints-fanatic', 'Wolf Grey', 'WP3016', 'acrylic', '#577CA4', 'Paint Commons · current · army-painter-fanatic-chart', '36955ef9-4961-4793-882c-d730c2cd20a1'),
    ('the-army-painter', 'warpaints-fanatic', 'Woodland Camo', 'WP3067', 'acrylic', '#3F4C34', 'Paint Commons · current · army-painter-fanatic-chart', 'db6525d3-9c18-481a-a525-ba5b4c306ac0'),
    ('the-army-painter', 'warpaints-fanatic', 'Worn Stone', 'WP3010', 'acrylic', '#CBC8B8', 'Paint Commons · current · army-painter-fanatic-chart', '9ed03e85-73cd-40b6-8aa7-c90a4f8a9478'),
    ('the-army-painter', 'warpaints-fanatic', 'Wyvern Fury', 'WP3116', 'acrylic', '#9C2E3D', 'Paint Commons · current · army-painter-fanatic-chart', '3e255f4c-544a-4dd1-9d0a-f53b9909d414'),
    ('the-army-painter', 'warpaints-primer', 'Aegis Suit Satin Varnish', 'CP3027', 'primer', '#F4F7F7', 'Paint Commons · current · arcturus-miniature-paints', '1aecec88-4201-4283-ad0f-64bd36ed65b2'),
    ('the-army-painter', 'warpaints-primer', 'Alien Purple', 'CP3019', 'primer', '#492B79', 'Paint Commons · current · arcturus-miniature-paints', '70c11ca7-659b-41d8-8e86-212a8d68af98'),
    ('the-army-painter', 'warpaints-primer', 'Angel Green', 'CP3020', 'primer', '#273B2F', 'Paint Commons · current · arcturus-miniature-paints', '7c4b6cc9-cc31-4b2c-ba52-3bc94c3f6e92'),
    ('the-army-painter', 'warpaints-primer', 'Anti-Shine Matt Varnish', 'CP3003', 'primer', '#F0F0F0', 'Paint Commons · current · arcturus-miniature-paints', '9894b4d7-a5eb-43d6-bfe0-eeea8794f924'),
    ('the-army-painter', 'warpaints-primer', 'Army Green', 'CP3005', 'primer', '#66693A', 'Paint Commons · current · arcturus-miniature-paints', '68a52055-c601-451e-af28-3a7bfd8b2073'),
    ('the-army-painter', 'warpaints-primer', 'Barbarian Flesh', 'CP3007', 'primer', '#E59B66', 'Paint Commons · current · arcturus-miniature-paints', 'a008fa1d-2863-46dd-ae5f-94db86040fb2'),
    ('the-army-painter', 'warpaints-primer', 'Brush-On Primer', 'WP1472', 'primer', '#A0A3A2', 'Paint Commons · current · arcturus-miniature-paints', '8ddd99d1-9c12-4616-9306-f482861521cd')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('the-army-painter', 'warpaints-primer', 'Chaotic Red', 'CP3026', 'primer', '#6C2A31', 'Paint Commons · current · arcturus-miniature-paints', '46209695-1f4c-4bf8-a093-34492dd74774'),
    ('the-army-painter', 'warpaints-primer', 'Crystal Blue', 'CP3017', 'primer', '#2580BA', 'Paint Commons · current · arcturus-miniature-paints', 'a6ecedf6-0876-4940-875a-f60bdf9237d1'),
    ('the-army-painter', 'warpaints-primer', 'Daemonic Yellow', 'CP3015', 'primer', '#F7D201', 'Paint Commons · current · arcturus-miniature-paints', 'dfbd066e-57b3-444d-9120-cc8ac02bf0ea'),
    ('the-army-painter', 'warpaints-primer', 'Desert Yellow', 'CP3011', 'primer', '#C18C17', 'Paint Commons · current · arcturus-miniature-paints', 'adaf18b4-8915-4765-845c-a76f970f19f2'),
    ('the-army-painter', 'warpaints-primer', 'Dragon Red', 'CP3018', 'primer', '#952526', 'Paint Commons · current · arcturus-miniature-paints', 'd38289f5-c1c5-42a6-a30d-84ac020ede15'),
    ('the-army-painter', 'warpaints-primer', 'Fur Brown', 'CP3016', 'primer', '#993822', 'Paint Commons · current · arcturus-miniature-paints', 'a3700c31-7f19-47ab-bbc3-89f2cb055ca1'),
    ('the-army-painter', 'warpaints-primer', 'Goblin Green', 'CP3024', 'primer', '#1E8430', 'Paint Commons · current · arcturus-miniature-paints', '3a94e3b1-6c58-4b6c-ab50-69881f8aa0fc'),
    ('the-army-painter', 'warpaints-primer', 'Greenskin', 'CP3014', 'primer', '#1B613A', 'Paint Commons · current · arcturus-miniature-paints', '7dad59f8-3eb2-4e51-9ae5-18f1fafdc942'),
    ('the-army-painter', 'warpaints-primer', 'Gun Metal', 'CP3025', 'primer', '#858180', 'Paint Commons · current · arcturus-miniature-paints', '6d763372-1e1e-49b6-b94d-61065821d694'),
    ('the-army-painter', 'warpaints-primer', 'Leather Brown', 'CP3004', 'primer', '#713E29', 'Paint Commons · current · arcturus-miniature-paints', 'd9615262-6a21-4c2f-89e5-d6e19fc2bdf9'),
    ('the-army-painter', 'warpaints-primer', 'Matt Black', 'CP3001', 'primer', '#000000', 'Paint Commons · current · arcturus-miniature-paints', '71ccbcd3-c0f0-49c0-9171-449729408627'),
    ('the-army-painter', 'warpaints-primer', 'Matt White', 'CP3002', 'primer', '#FFFFFF', 'Paint Commons · current · arcturus-miniature-paints', '6cc7ed2b-51a9-4fcc-8595-433507ddd056'),
    ('the-army-painter', 'warpaints-primer', 'Necrotic Flesh', 'CP3013', 'primer', '#BCBE8C', 'Paint Commons · current · arcturus-miniature-paints', '72be1d60-f9e8-4ab4-8363-4ccdc501a56b'),
    ('the-army-painter', 'warpaints-primer', 'Plate Mail Metal', 'CP3008', 'primer', '#858584', 'Paint Commons · current · arcturus-miniature-paints', '418fab1d-9729-4a73-9ae0-95cf34695d74'),
    ('the-army-painter', 'warpaints-primer', 'Pure Red', 'CP3006', 'primer', '#C3231E', 'Paint Commons · current · arcturus-miniature-paints', '0f47a3ec-8cae-43d5-8dae-4b3b86f973a1'),
    ('the-army-painter', 'warpaints-primer', 'Skeleton Bone', 'CP3012', 'primer', '#D0C59A', 'Paint Commons · current · arcturus-miniature-paints', '5ce6bfa3-5614-431c-9e40-53616cfffbee'),
    ('the-army-painter', 'warpaints-primer', 'Ultramarine Blue', 'CP3022', 'primer', '#154275', 'Paint Commons · current · arcturus-miniature-paints', 'cc49bfd2-d7b9-489d-ac19-1d446129defa'),
    ('the-army-painter', 'warpaints-primer', 'Uniform Grey', 'WP1118P', 'primer', '#545D62', 'Paint Commons · current · arcturus-miniature-paints', 'ac526e7e-a9ad-461b-8fd2-4d9c1900782f'),
    ('the-army-painter', 'warpaints-primer', 'Wolf Grey', 'CP3021', 'primer', '#517383', 'Paint Commons · current · arcturus-miniature-paints', 'd6cb49a6-8f27-4224-a0db-100aea97bac1'),
    ('the-army-painter', 'warpaints-tone', 'Blue Tone', 'WP1139', 'other', '#112A47', 'Paint Commons · current · arcturus-miniature-paints', '6a081309-9e3a-42d8-8166-a09a7038f881'),
    ('the-army-painter', 'warpaints-tone', 'Dark Tone', 'WP1136', 'other', '#050505', 'Paint Commons · current · arcturus-miniature-paints', '516bad58-e03f-4e6b-a02b-a0c731643366'),
    ('the-army-painter', 'warpaints-tone', 'Flesh Wash', 'WP1143', 'other', '#4A1B0E', 'Paint Commons · current · arcturus-miniature-paints', 'd4a375ec-c693-457b-9806-8883d0319b74'),
    ('the-army-painter', 'warpaints-tone', 'Green Tone', 'WP1137', 'other', '#162F12', 'Paint Commons · current · arcturus-miniature-paints', 'e82e9869-93ce-4655-ba98-027bf3686dc2'),
    ('the-army-painter', 'warpaints-tone', 'Light Tone', 'WP1470', 'other', '#B03812', 'Paint Commons · current · arcturus-miniature-paints', 'c2a6d518-2fdc-4c82-88fb-925b981c460e'),
    ('the-army-painter', 'warpaints-tone', 'Military Shader', 'WP1471', 'other', '#4C631C', 'Paint Commons · current · arcturus-miniature-paints', '844c4188-61ba-4982-8c5f-9d26c4903304'),
    ('the-army-painter', 'warpaints-tone', 'Purple Tone', 'WP1140', 'other', '#2A1C4D', 'Paint Commons · current · arcturus-miniature-paints', 'c65314c3-bb7b-4597-b545-30dd9a0b9ed2'),
    ('the-army-painter', 'warpaints-tone', 'Red Tone', 'WP1138', 'other', '#502114', 'Paint Commons · current · arcturus-miniature-paints', '19109de5-eed5-41ea-9d9b-591c00092161'),
    ('the-army-painter', 'warpaints-tone', 'Soft Tone', 'WP1134', 'other', '#532814', 'Paint Commons · current · arcturus-miniature-paints', 'f8bbfc71-716a-42e5-99c1-0720b67c2d3c'),
    ('the-army-painter', 'warpaints-tone', 'Strong Tone', 'WP1135', 'other', '#3A2A11', 'Paint Commons · current · arcturus-miniature-paints', '26cc8621-4d8a-41ae-b2df-5fbf6d3a316a'),
    ('the-army-painter', 'zombicide-paint-set', 'Crushed Skull', 'WP1253', 'acrylic', null, 'Paint Commons · current', 'c8f92f11-fccf-474c-9e56-cfc3190c83e2'),
    ('the-army-painter', 'zombicide-paint-set', 'Goblin Skin', 'WP1254', 'acrylic', null, 'Paint Commons · current', 'b94a7827-8f70-407d-b953-a08b5f399222'),
    ('the-army-painter', 'zombicide-paint-set', 'Horde Shader', null, 'wash', null, 'Paint Commons · current', '97046239-b076-4004-84d3-0b091bee4945'),
    ('the-army-painter', 'zombicide-paint-set', 'Orc Skin', null, 'acrylic', null, 'Paint Commons · current', '3643fa87-2dba-4182-8940-80c6c4a035e9'),
    ('the-army-painter', 'zombicide-paint-set', 'Pale Flesh', null, 'acrylic', null, 'Paint Commons · current', '04b06434-ca6b-4360-a489-06f7ec47851c'),
    ('the-army-painter', 'zombicide-paint-set', 'Rough Iron', null, 'metallic', '#4A3C29', 'Paint Commons · current · army-painter-fanatic-equivalent', '58050bd1-9ac1-4e97-8366-590ae6ffd8ee'),
    ('vallejo', 'arte-deco', 'Antique Gold', '85.015', 'acrylic', '#856A3B', 'Paint Commons · discontinued · arcturus-miniature-paints', 'eca3495d-76d8-4e22-b67b-3d29671d345a'),
    ('vallejo', 'arte-deco', 'Antique Ochre', '85.175', 'acrylic', '#CD9D37', 'Paint Commons · discontinued · arcturus-miniature-paints', 'affe7c62-289a-4f73-80da-1a70fcca966f'),
    ('vallejo', 'arte-deco', 'Antique White', '85.002', 'acrylic', '#FCFDED', 'Paint Commons · discontinued · arcturus-miniature-paints', '87698bcd-703b-447a-adec-c4553abc3d61'),
    ('vallejo', 'arte-deco', 'Apple Green', '85.082', 'acrylic', '#99DA84', 'Paint Commons · discontinued · arcturus-miniature-paints', '1b2f34ca-bdf8-493b-9ea6-59c79b51a735'),
    ('vallejo', 'arte-deco', 'Arena Sand', '85.012', 'acrylic', '#FEE8D9', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e63e72e2-ea73-4ca3-9d37-8c9b46a19000'),
    ('vallejo', 'arte-deco', 'Autumn Red', '85.176', 'acrylic', '#833331', 'Paint Commons · discontinued · arcturus-miniature-paints', '2f4dba33-4e0e-4395-b09c-3598f94409ae'),
    ('vallejo', 'arte-deco', 'Baby Blue', '85.061', 'acrylic', '#BCCEEC', 'Paint Commons · discontinued · arcturus-miniature-paints', '9dbdb54f-f9a9-4458-8be2-9f92609ac0b3'),
    ('vallejo', 'arte-deco', 'Baby Pink', '85.046', 'acrylic', '#FEA8D6', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ae8cc683-1503-44be-a773-d80ad67f7570'),
    ('vallejo', 'arte-deco', 'Berry Red', '85.038', 'acrylic', '#A81915', 'Paint Commons · discontinued · arcturus-miniature-paints', '30a804fd-8332-4403-86cc-191a277b987b'),
    ('vallejo', 'arte-deco', 'Black', '85.120', 'acrylic', '#020202', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f85e8a58-d8c8-4235-8274-ea37765e249d'),
    ('vallejo', 'arte-deco', 'Black Green', '85.163', 'acrylic', '#1E3930', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a4c5de8e-4194-4a77-96db-8675832a5ef4'),
    ('vallejo', 'arte-deco', 'Blue Grey Mist', '85.072', 'acrylic', '#6AA29F', 'Paint Commons · discontinued · arcturus-miniature-paints', '7c08a444-c0b6-46c6-96b6-a88f0cb26e6a'),
    ('vallejo', 'arte-deco', 'Blue Maze', '85.073', 'acrylic', '#3B5D6A', 'Paint Commons · discontinued · arcturus-miniature-paints', 'be7601ed-3b46-4ffa-946f-9feba051e9f3'),
    ('vallejo', 'arte-deco', 'Blueberry', '85.064', 'acrylic', '#1B2E6A', 'Paint Commons · discontinued · arcturus-miniature-paints', '0048f627-cc31-40d0-a4e9-ffe50bff3dc3'),
    ('vallejo', 'arte-deco', 'Bluegrass Green', '85.080', 'acrylic', '#007B59', 'Paint Commons · discontinued · arcturus-miniature-paints', 'daa5fdc2-2310-419d-9f1c-2b7ebd90d9d9'),
    ('vallejo', 'arte-deco', 'Bougainvillea', '85.049', 'acrylic', '#AC2D84', 'Paint Commons · discontinued · arcturus-miniature-paints', '53ef3c37-fcdd-4332-9d0f-9efae00a4f04'),
    ('vallejo', 'arte-deco', 'Boysenberry Pink', '85.024', 'acrylic', '#DB4584', 'Paint Commons · discontinued · arcturus-miniature-paints', '9ec23d42-2973-4290-bd3c-e32a1b8b5f07'),
    ('vallejo', 'arte-deco', 'Brandywine', '85.042', 'acrylic', '#7B1C16', 'Paint Commons · discontinued · arcturus-miniature-paints', '2596d325-1f01-43b4-8dd9-7cf01c890288'),
    ('vallejo', 'arte-deco', 'Bright Green', '85.091', 'acrylic', '#61C44E', 'Paint Commons · discontinued · arcturus-miniature-paints', '203972ef-36c0-402b-9ee8-a4990303c47e'),
    ('vallejo', 'arte-deco', 'Bronze', '81.123', 'acrylic', '#6D4C21', 'Paint Commons · discontinued · arcturus-miniature-paints', '85218208-1b76-4146-ba2e-394656dad58a'),
    ('vallejo', 'arte-deco', 'Burgundy', '85.037', 'acrylic', '#C41422', 'Paint Commons · discontinued · arcturus-miniature-paints', 'bfad2e10-a19e-49f6-917f-c1bd2ed4cf88'),
    ('vallejo', 'arte-deco', 'Burnt Orange', '85.030', 'acrylic', '#D92625', 'Paint Commons · discontinued · arcturus-miniature-paints', '3f845828-fd63-465b-ad88-1e67445b6def'),
    ('vallejo', 'arte-deco', 'Burnt Sienna', '85.116', 'acrylic', '#672C28', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd7366c51-bbb6-4303-a18a-eea644c65c51'),
    ('vallejo', 'arte-deco', 'Burnt Umber', '85.117', 'acrylic', '#4B473E', 'Paint Commons · discontinued · arcturus-miniature-paints', '19f9ef98-2286-4d37-9bb6-d1ac7d45d447'),
    ('vallejo', 'arte-deco', 'Buttermilk', '85.003', 'acrylic', '#FFFDE2', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ed22f742-cb5d-4529-84be-ea2b5dd166c9'),
    ('vallejo', 'arte-deco', 'Calico Red', '85.033', 'acrylic', '#E20F16', 'Paint Commons · discontinued · arcturus-miniature-paints', '24ed4b1b-866d-4de0-936d-671b94e81c43'),
    ('vallejo', 'arte-deco', 'Cashmere Beige', '85.107', 'acrylic', '#FEBDB5', 'Paint Commons · discontinued · arcturus-miniature-paints', '7ffd830e-26b4-4d86-aa97-d38a315e152c'),
    ('vallejo', 'arte-deco', 'Charcoal Grey', '85.119', 'acrylic', '#253338', 'Paint Commons · discontinued · arcturus-miniature-paints', '867777da-c123-4024-b118-23fa80422fc9'),
    ('vallejo', 'arte-deco', 'Colonial Green', '85.074', 'acrylic', '#4F8384', 'Paint Commons · discontinued · arcturus-miniature-paints', '6f7ad558-3c7f-4f1f-9179-72a2f9aa8cd3'),
    ('vallejo', 'arte-deco-colores-fluoresecents', 'Neon Blue', '85.137', 'acrylic', '#06266D', 'Paint Commons · discontinued · arcturus-miniature-paints', '3ea91bd1-88f1-4415-92ac-2d7705d6312b'),
    ('vallejo', 'arte-deco-colores-fluoresecents', 'Neon Green', '85.138', 'acrylic', '#009331', 'Paint Commons · discontinued · arcturus-miniature-paints', '5339ecb3-8f8c-4f18-b05d-e05354848cd5'),
    ('vallejo', 'arte-deco-colores-fluoresecents', 'Neon Magenta', '85.136', 'acrylic', '#E60068', 'Paint Commons · discontinued · arcturus-miniature-paints', '9848682c-16d9-462a-878f-cbf81eb2968f'),
    ('vallejo', 'arte-deco-colores-fluoresecents', 'Neon Pink', '85.135', 'acrylic', '#E50058', 'Paint Commons · discontinued · arcturus-miniature-paints', '16f4efcd-ae00-4bc9-8b84-0595bc99fe06'),
    ('vallejo', 'arte-deco-colores-fluoresecents', 'Neon Red', '85.134', 'acrylic', '#EB4E22', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a9342f62-d3b3-4ef3-ac5e-bc753b063fe1'),
    ('vallejo', 'arte-deco-colores-fluoresecents', 'Neon Yellow', '85.132', 'acrylic', '#FFF170', 'Paint Commons · discontinued · arcturus-miniature-paints', '0fe0fbfd-2f43-4125-969c-cfc677f42863'),
    ('vallejo', 'arte-deco-colores-fluoresecents', 'Orange Pearl', '85.133', 'acrylic', '#F58841', 'Paint Commons · discontinued · arcturus-miniature-paints', '113af148-1b9c-4c68-b989-d5c65ce5691e'),
    ('vallejo', 'arte-deco', 'Cool Neutral Tone', '85.103', 'acrylic', '#B2A48F', 'Paint Commons · discontinued · arcturus-miniature-paints', '758c099e-fdc6-472f-8356-27fe63f0144e'),
    ('vallejo', 'arte-deco', 'Copper', '81.171', 'acrylic', '#BB4812', 'Paint Commons · discontinued · arcturus-miniature-paints', '779dcce3-9d20-4418-a707-dc29942c63bc'),
    ('vallejo', 'arte-deco', 'Coral Rose', '85.025', 'acrylic', '#ED7590', 'Paint Commons · discontinued · arcturus-miniature-paints', '16d265a2-53ec-453e-a821-f0f98f86b2fe'),
    ('vallejo', 'arte-deco', 'Country Blue', '85.056', 'acrylic', '#939ED6', 'Paint Commons · discontinued · arcturus-miniature-paints', 'dadfaf2b-ba4b-4677-a8d7-37666a0f08e4'),
    ('vallejo', 'arte-deco', 'Country Red', '85.034', 'acrylic', '#9F1B19', 'Paint Commons · discontinued · arcturus-miniature-paints', 'cad3c15d-a95e-4e5c-9f0a-b48b77065b8c'),
    ('vallejo', 'arte-deco', 'Crackle Medium', '84.160', 'acrylic', '#F8F5E5', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c74d5b2e-973a-4c6d-a96e-8a7bbe8b09aa'),
    ('vallejo', 'arte-deco', 'Cranberry', '85.043', 'acrylic', '#4A2828', 'Paint Commons · discontinued · arcturus-miniature-paints', '9ae6340c-52ad-479e-922e-6abb2005f000'),
    ('vallejo', 'arte-deco', 'Crimson Tide', '85.039', 'acrylic', '#833F58', 'Paint Commons · discontinued · arcturus-miniature-paints', '841483cf-b31f-4ecc-bb1d-9167e01c615a'),
    ('vallejo', 'arte-deco', 'Dark Chocolate', '85.118', 'acrylic', '#522721', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd4ab3dd9-78d6-4dca-b3aa-8c4b293524ae')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'arte-deco', 'Dark Orange', '85.028', 'acrylic', '#E5371C', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f5351e99-776c-436b-ba9f-f31f01ed3ecf'),
    ('vallejo', 'arte-deco', 'Dark Orchid', '85.048', 'acrylic', '#AF1F5C', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b99abfe3-94e4-4fd8-868d-de36eea23e66'),
    ('vallejo', 'arte-deco', 'Dark Pine', '85.084', 'acrylic', '#005D40', 'Paint Commons · discontinued · arcturus-miniature-paints', '4b6b8d5c-dd87-47a6-9644-2de40e232fc2'),
    ('vallejo', 'arte-deco', 'Dark Rosewood', '85.174', 'acrylic', '#421922', 'Paint Commons · discontinued · arcturus-miniature-paints', '667708a4-95a4-4358-b4a8-c0a53e6d4cf8'),
    ('vallejo', 'arte-deco', 'Dark Yellow', '85.009', 'acrylic', '#F9B105', 'Paint Commons · discontinued · arcturus-miniature-paints', '3286584b-89e2-49f4-9615-24c25f3b51a1'),
    ('vallejo', 'arte-deco', 'Deep Teal', '85.075', 'acrylic', '#01937E', 'Paint Commons · discontinued · arcturus-miniature-paints', 'bc3d6708-955e-4ecd-8307-167c738e3409'),
    ('vallejo', 'arte-deco', 'Desert Sand', '85.011', 'acrylic', '#EDEBC6', 'Paint Commons · discontinued · arcturus-miniature-paints', '1a55038a-a4e6-40b2-bb85-757d8fad946a'),
    ('vallejo', 'arte-deco', 'Desert Turquoise', '85.078', 'acrylic', '#018D8C', 'Paint Commons · discontinued · arcturus-miniature-paints', '98f1ef08-fccf-4fac-ba43-9acd60998455'),
    ('vallejo', 'arte-deco', 'Dove Grey', '85.101', 'acrylic', '#ECECEC', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c5cee3e7-73bc-4625-bfd5-ab3e137c676a'),
    ('vallejo', 'arte-deco', 'Dusty Rose', '85.020', 'acrylic', '#FC8992', 'Paint Commons · discontinued · arcturus-miniature-paints', 'dce5cd19-2b81-4559-96b6-cf440252268d'),
    ('vallejo', 'arte-deco', 'Evergreen', '85.090', 'acrylic', '#1E3930', 'Paint Commons · discontinued · arcturus-miniature-paints', '0fd93ead-2224-4e3c-9d08-5b3564bf2fe6'),
    ('vallejo', 'arte-deco', 'Fire Red', '85.029', 'acrylic', '#E20F16', 'Paint Commons · discontinued · arcturus-miniature-paints', '42a1a282-9e3a-477d-b99c-64bf0c666b9b'),
    ('vallejo', 'arte-deco', 'Flesh', '85.016', 'acrylic', '#FED2D8', 'Paint Commons · discontinued · arcturus-miniature-paints', '8f665ed6-b5e0-4b01-9a97-f9fccfd0abde'),
    ('vallejo', 'arte-deco', 'Flesh Tone no. 2', '85.018', 'acrylic', '#EEC3B2', 'Paint Commons · discontinued · arcturus-miniature-paints', '05076e62-45b0-4a03-af4b-005f951a0bb3'),
    ('vallejo', 'arte-deco', 'Forest Green', '85.089', 'acrylic', '#055D2B', 'Paint Commons · discontinued · arcturus-miniature-paints', 'bfcb96a6-0d8b-4e95-8f36-6b85e5cfad64'),
    ('vallejo', 'arte-deco', 'French Blue', '85.066', 'acrylic', '#3F6A8A', 'Paint Commons · discontinued · arcturus-miniature-paints', '9d49aa85-802c-41f6-b06f-666ff4575327'),
    ('vallejo', 'arte-deco', 'Georgia Clay', '85.031', 'acrylic', '#BE3E17', 'Paint Commons · discontinued · arcturus-miniature-paints', '9fd34dd9-5b7a-48bc-ae88-79c31494c191'),
    ('vallejo', 'arte-deco', 'Gloss Varnish', '84.154', 'acrylic', '#E5E5E5', 'Paint Commons · discontinued · arcturus-miniature-paints', '9b28dc1c-e1de-476a-8e7e-42dbb87eab87'),
    ('vallejo', 'arte-deco', 'Gold', '81.122', 'acrylic', '#E4B239', 'Paint Commons · discontinued · arcturus-miniature-paints', '88ffdd81-e3c6-451a-bf35-85ffc92302c4'),
    ('vallejo', 'arte-deco', 'Golden Ochre', '85.110', 'acrylic', '#C87356', 'Paint Commons · discontinued · arcturus-miniature-paints', '5fe7e800-f9fc-4c7b-b637-827010fb458b'),
    ('vallejo', 'arte-deco', 'Gooseberry Pink', '85.023', 'acrylic', '#DC6888', 'Paint Commons · discontinued · arcturus-miniature-paints', '871d2536-34fc-4786-b3fa-2c45da951fc7'),
    ('vallejo', 'arte-deco', 'Green', '85.088', 'acrylic', '#008B4F', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e94b7c16-cc35-4da0-9a6e-53a1c2e051f0'),
    ('vallejo', 'arte-deco', 'Grey Sky', '85.102', 'acrylic', '#C5B4A8', 'Paint Commons · discontinued · arcturus-miniature-paints', '86d39e4c-011c-45e7-92bf-b2d7ccc1bde4'),
    ('vallejo', 'arte-deco', 'Harvest Yellow', '85.013', 'acrylic', '#FEBB39', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b1e291eb-4029-49cc-916e-ba1124cbd07e'),
    ('vallejo', 'arte-deco', 'Holly Green', '85.094', 'acrylic', '#004A39', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c4be89dc-912b-48a2-bca8-5df9ff490093'),
    ('vallejo', 'arte-deco', 'Hyacinth Blue', '85.055', 'acrylic', '#986BB8', 'Paint Commons · discontinued · arcturus-miniature-paints', '525ff927-d2cd-4d32-be4f-c1affe7517d7'),
    ('vallejo', 'arte-deco', 'Hyacinth Rose', '85.021', 'acrylic', '#D39699', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ade120b1-0ef5-4ac8-8c8d-886d050f37ab'),
    ('vallejo', 'arte-deco', 'Indian Turquoise', '85.071', 'acrylic', '#9BD5D9', 'Paint Commons · discontinued · arcturus-miniature-paints', '395688b4-5a98-47e4-bdee-3e447b452471'),
    ('vallejo', 'arte-deco', 'Jade Green', '85.083', 'acrylic', '#77B48A', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a3fa5f5e-e7ef-47ac-891c-2b6ca06063e1'),
    ('vallejo', 'arte-deco', 'Kelly Green', '85.092', 'acrylic', '#008E4D', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f39f2747-ca11-4e86-ab6c-6432528f3c09'),
    ('vallejo', 'arte-deco', 'Lavender', '85.054', 'acrylic', '#7E398C', 'Paint Commons · discontinued · arcturus-miniature-paints', '7d58a319-0e51-4872-bc13-ace7a61e8911'),
    ('vallejo', 'arte-deco', 'Leaf Green', '85.098', 'acrylic', '#006E37', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b428a98a-12a2-4c3d-a7b0-bd5f6914fd33'),
    ('vallejo', 'arte-deco', 'Lemon Yellow', '85.007', 'acrylic', '#FEEC40', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ee8b5d56-d0c3-4d3b-94a8-f8cd39873968'),
    ('vallejo', 'arte-deco', 'Light Avocado', '85.096', 'acrylic', '#5DA97A', 'Paint Commons · discontinued · arcturus-miniature-paints', '9bffac37-4afc-4d86-83d5-11df6acea60f'),
    ('vallejo', 'arte-deco', 'Light Magenta', '85.047', 'acrylic', '#FA68B8', 'Paint Commons · discontinued · arcturus-miniature-paints', 'be98fa0e-7423-4261-9ca5-7b8691853f75'),
    ('vallejo', 'arte-deco', 'Lila', '85.051', 'acrylic', '#DDABD9', 'Paint Commons · discontinued · arcturus-miniature-paints', 'caa22d18-25d9-4ed9-bf2b-4ef77e1f9cca'),
    ('vallejo', 'arte-deco', 'Lt Cinnamon', '85.115', 'acrylic', '#A27784', 'Paint Commons · discontinued · arcturus-miniature-paints', '7826d656-b29e-42e1-8516-023997a52ab0'),
    ('vallejo', 'arte-deco', 'Matt Varnish', '84.155', 'acrylic', '#DCDCDC', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f310048d-e18f-4064-9909-1c4692904acb'),
    ('vallejo', 'arte-deco', 'Mauve', '85.041', 'acrylic', '#9F4F5E', 'Paint Commons · discontinued · arcturus-miniature-paints', '9e233233-75bd-45e8-bac1-e978a7ffa951'),
    ('vallejo', 'arte-deco', 'Medium Blue', '85.063', 'acrylic', '#29409A', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fafa45e3-b8be-4dfd-9522-58216ca75100'),
    ('vallejo', 'arte-deco', 'Medium Flesh', '85.017', 'acrylic', '#FAD0D1', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b6d8a604-1bbc-44ec-9b20-a785d32d454f'),
    ('vallejo', 'arte-deco', 'Midnight Blue', '85.070', 'acrylic', '#012D2C', 'Paint Commons · discontinued · arcturus-miniature-paints', '07f65352-2cdc-43ee-8cb2-d06a919a2ad3'),
    ('vallejo', 'arte-deco', 'Mink Tan', '85.108', 'acrylic', '#B57B69', 'Paint Commons · discontinued · arcturus-miniature-paints', '1f91a519-c240-4cc0-b309-ac0490ac2f7d'),
    ('vallejo', 'arte-deco', 'Mint Julep', '85.077', 'acrylic', '#A6CBAA', 'Paint Commons · discontinued · arcturus-miniature-paints', '4865e4c0-8c53-40fa-9b7a-fce6e8002097'),
    ('vallejo', 'arte-deco', 'Mistletoe', '85.093', 'acrylic', '#347645', 'Paint Commons · discontinued · arcturus-miniature-paints', '31184cf8-c71b-48e1-bddd-f3278f0d1fec'),
    ('vallejo', 'arte-deco', 'Mocha', '85.112', 'acrylic', '#FB8A7C', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c3d9638f-d9a9-498d-89fc-f29b1e0e7fbb'),
    ('vallejo', 'arte-deco', 'Moon Yellow', '85.006', 'acrylic', '#FEE8B0', 'Paint Commons · discontinued · arcturus-miniature-paints', '8cb743e8-274b-4c32-9e24-2f63807a6331'),
    ('vallejo', 'arte-deco', 'Naphthol Red', '85.032', 'acrylic', '#C61819', 'Paint Commons · discontinued · arcturus-miniature-paints', '1309e055-200b-4600-802e-1d9291d75720'),
    ('vallejo', 'arte-deco', 'Navy Blue', '85.069', 'acrylic', '#2E214F', 'Paint Commons · discontinued · arcturus-miniature-paints', '13060acc-c840-43e4-abba-4666acc5d293'),
    ('vallejo', 'arte-deco', 'Neutral Grey', '85.100', 'acrylic', '#71706B', 'Paint Commons · discontinued · arcturus-miniature-paints', 'de889769-2842-4f29-a240-9adf886d2618'),
    ('vallejo', 'arte-deco', 'Ochre', '85.109', 'acrylic', '#B6802A', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c7529fd4-0681-4843-b69d-9613ec1004d8'),
    ('vallejo', 'arte-deco', 'Old Silver', '81.124', 'acrylic', '#CCBDBA', 'Paint Commons · discontinued · arcturus-miniature-paints', '3ec2b8af-8673-46cb-ae74-395edfb76f1c'),
    ('vallejo', 'arte-deco', 'Olive Green', '85.097', 'acrylic', '#104B25', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f2b86960-f8dc-4ba3-a5cf-faba19d8db89'),
    ('vallejo', 'arte-deco', 'Orchid', '85.052', 'acrylic', '#DD97CF', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c8011424-0f66-4efc-aaec-75927cc560b5'),
    ('vallejo', 'arte-deco', 'Pale Lavender', '85.053', 'acrylic', '#CA64B6', 'Paint Commons · discontinued · arcturus-miniature-paints', '32fe438b-2a68-4750-ac7d-0a9cb7b6d905'),
    ('vallejo', 'arte-deco', 'Peaches', '85.019', 'acrylic', '#FCA6B4', 'Paint Commons · discontinued · arcturus-miniature-paints', '4a3902db-a2a8-406f-b068-d042f90e34e1'),
    ('vallejo', 'arte-deco', 'Pearl Medium', '84.158', 'acrylic', '#C2C2C2', 'Paint Commons · discontinued · arcturus-miniature-paints', '8a884d09-83fb-456a-9d8d-58deb9595205'),
    ('vallejo', 'arte-deco', 'Permanent Rose', '85.173', 'acrylic', '#940D3B', 'Paint Commons · discontinued · arcturus-miniature-paints', '4d4d584d-9624-49f7-acdb-894aa4c06f31'),
    ('vallejo', 'arte-deco', 'Pineapple', '85.005', 'acrylic', '#DEEF90', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fff8b9a2-c2a5-4208-b3df-02b6e86ff300'),
    ('vallejo', 'arte-deco', 'Plantation Pine', '85.085', 'acrylic', '#206D2F', 'Paint Commons · discontinued · arcturus-miniature-paints', '9f227651-081e-4de6-9936-15c2adc6ce62'),
    ('vallejo', 'arte-deco', 'Pumpkin', '85.027', 'acrylic', '#F64128', 'Paint Commons · discontinued · arcturus-miniature-paints', '18fde084-834d-4385-945c-dcbcb651ebd6'),
    ('vallejo', 'arte-deco', 'Purple', '85.045', 'acrylic', '#482359', 'Paint Commons · discontinued · arcturus-miniature-paints', '074d5beb-6562-4962-8c69-adc920829933'),
    ('vallejo', 'arte-deco', 'Raspberry', '85.036', 'acrylic', '#943856', 'Paint Commons · discontinued · arcturus-miniature-paints', '4acccf56-06ad-4ddb-8385-841308c4349f'),
    ('vallejo', 'arte-deco', 'Raw Sienna', '85.113', 'acrylic', '#AC7757', 'Paint Commons · discontinued · arcturus-miniature-paints', '2139fb9c-e836-4615-90d4-c0ae4e3f5f47'),
    ('vallejo', 'arte-deco', 'Red Iron Oxide', '85.040', 'acrylic', '#742916', 'Paint Commons · discontinued · arcturus-miniature-paints', '948d2f16-a5f9-4bef-ab06-1f3a1db2f819'),
    ('vallejo', 'arte-deco', 'Rookwood Red', '85.044', 'acrylic', '#663330', 'Paint Commons · discontinued · arcturus-miniature-paints', 'aef16885-2ef6-4157-9555-2bd0e329db41'),
    ('vallejo', 'arte-deco', 'Rose Red', '85.035', 'acrylic', '#E82B6D', 'Paint Commons · discontinued · arcturus-miniature-paints', '3212501a-fe0a-4129-a4ad-f504cdac74ec'),
    ('vallejo', 'arte-deco', 'Sable Brown', '85.114', 'acrylic', '#915E48', 'Paint Commons · discontinued · arcturus-miniature-paints', 'bd039dbd-c6c4-4a14-bcf1-f7615b876d47'),
    ('vallejo', 'arte-deco', 'Salem Blue', '85.062', 'acrylic', '#5A7E9F', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd8fb0938-9112-49dd-8bf8-4792c8d1baba'),
    ('vallejo', 'arte-deco', 'Sapphire Blue', '85.059', 'acrylic', '#244997', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c7cbe095-62c6-4f5e-bc3c-050a87cbba28'),
    ('vallejo', 'arte-deco', 'Satin Varnish', '84.169', 'acrylic', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', '2faa5ff2-ec36-4d84-b40a-db3e5c8b2e59'),
    ('vallejo', 'arte-deco', 'Sea Aqua', '85.076', 'acrylic', '#85CAC7', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b29287b9-4082-440b-8379-f9793a7af72a'),
    ('vallejo', 'arte-deco', 'Silver', '81.121', 'acrylic', '#C8CAC9', 'Paint Commons · discontinued · arcturus-miniature-paints', '2fcaa7c9-af3d-4fff-a71a-a7d32e2585c3'),
    ('vallejo', 'arte-deco', 'Slate Grey', '85.104', 'acrylic', '#B4B3AE', 'Paint Commons · discontinued · arcturus-miniature-paints', '97ef724a-74ae-450a-8166-11b95abcbe89'),
    ('vallejo', 'arte-deco', 'Spice Pink', '85.022', 'acrylic', '#F4A5AB', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b338c32e-2a77-46d3-8b5a-295ac7a18dae'),
    ('vallejo', 'arte-deco', 'Spring Green', '85.086', 'acrylic', '#DEF2CA', 'Paint Commons · discontinued · arcturus-miniature-paints', 'dbeec116-d707-4ad4-b5f9-666ff8a08543'),
    ('vallejo', 'arte-deco', 'Spring Yellow', '85.081', 'acrylic', '#BCD731', 'Paint Commons · discontinued · arcturus-miniature-paints', '062d12fc-74c3-4032-ad63-9511e64e9edc'),
    ('vallejo', 'arte-deco', 'Taffy Cream', '85.004', 'acrylic', '#EEF2CD', 'Paint Commons · discontinued · arcturus-miniature-paints', '51a9293f-5efe-4029-b67e-69b6ff39ebde'),
    ('vallejo', 'arte-deco', 'Tangerine', '85.026', 'acrylic', '#FB7129', 'Paint Commons · discontinued · arcturus-miniature-paints', '0284bb05-1344-4cf6-a884-11c7b0736014'),
    ('vallejo', 'arte-deco', 'Taupe', '85.105', 'acrylic', '#D37B82', 'Paint Commons · discontinued · arcturus-miniature-paints', '5a2849f8-ff3b-4b34-a2ce-d5747fb508bb')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'arte-deco', 'Teal Green', '85.099', 'acrylic', '#457E6D', 'Paint Commons · discontinued · arcturus-miniature-paints', '1e836500-0ba1-4ab5-b646-da14edd9b670'),
    ('vallejo', 'arte-deco', 'Textile Medium', '84.159', 'acrylic', '#ECECEC', 'Paint Commons · discontinued · arcturus-miniature-paints', '9e2f8cf1-0165-4eb0-87d7-3b5780770ee5'),
    ('vallejo', 'arte-deco', 'Toffee', '85.111', 'acrylic', '#FAD1B1', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd86ddd26-94fe-449d-a213-62f3ad249ffa'),
    ('vallejo', 'arte-deco', 'True Blue', '85.058', 'acrylic', '#014C8D', 'Paint Commons · discontinued · arcturus-miniature-paints', '67625b80-7f93-41f2-b6e7-71a5d1786a74'),
    ('vallejo', 'arte-deco', 'True Violet', '85.050', 'acrylic', '#412B6C', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fddccb49-8b09-4419-a738-e5fdb219fcc7'),
    ('vallejo', 'arte-deco', 'Tulip Yellow', '85.010', 'acrylic', '#FDDA9A', 'Paint Commons · discontinued · arcturus-miniature-paints', '1178db20-4bd1-4b6a-be6d-08a3bd19b0dd'),
    ('vallejo', 'arte-deco', 'Turquoise', '85.079', 'acrylic', '#006279', 'Paint Commons · discontinued · arcturus-miniature-paints', '344e907e-6989-4e80-8af0-d3acb0e63023'),
    ('vallejo', 'arte-deco', 'Ultra Blue Deep', '85.060', 'acrylic', '#2E2979', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f9460ef2-9fcb-4ae7-b332-ea912618e280'),
    ('vallejo', 'arte-deco', 'Uniform Blue', '85.068', 'acrylic', '#363153', 'Paint Commons · discontinued · arcturus-miniature-paints', '74efceeb-a894-46bf-b908-86628c47eb8a'),
    ('vallejo', 'arte-deco', 'Victorian Blue', '85.067', 'acrylic', '#35578D', 'Paint Commons · discontinued · arcturus-miniature-paints', '21f74dc2-a86e-4865-bf32-d36d3441386b'),
    ('vallejo', 'arte-deco', 'Viridian Green', '85.095', 'acrylic', '#056C41', 'Paint Commons · discontinued · arcturus-miniature-paints', '08570934-8868-48b8-9573-c74fb1516cb7'),
    ('vallejo', 'arte-deco', 'Warm Neutral Tone', '85.106', 'acrylic', '#F39C81', 'Paint Commons · discontinued · arcturus-miniature-paints', '963d25f0-6f3c-4454-ae38-ea14f5f07c37'),
    ('vallejo', 'arte-deco', 'Wedgewood Blue', '85.065', 'acrylic', '#324C65', 'Paint Commons · discontinued · arcturus-miniature-paints', 'cc091216-a0b1-48fc-a41b-227d6106bac3'),
    ('vallejo', 'arte-deco', 'White', '85.001', 'acrylic', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', '4ece2efd-fc32-4a82-9d95-f5fa95a828e3'),
    ('vallejo', 'arte-deco', 'Williamsburg Blue', '85.057', 'acrylic', '#5F779D', 'Paint Commons · discontinued · arcturus-miniature-paints', '50523eee-ae4c-48d3-bf73-abbd79418a4a'),
    ('vallejo', 'arte-deco', 'Yellow', '85.008', 'acrylic', '#FFE15D', 'Paint Commons · discontinued · arcturus-miniature-paints', 'eacccd2f-6677-4c4e-8079-47745d98c51a'),
    ('vallejo', 'arte-deco', 'Yellow Green', '85.087', 'acrylic', '#97C45B', 'Paint Commons · discontinued · arcturus-miniature-paints', '943a294a-8a07-4956-a844-83f25a6e6fa3'),
    ('vallejo', 'arte-deco', 'Yellow Ochre', '85.014', 'acrylic', '#E1A788', 'Paint Commons · discontinued · arcturus-miniature-paints', '18362ea9-5f71-41a0-bc8b-dfb888c0a8b7'),
    ('vallejo', 'game-air', 'Abyssal Turquoise', '76.120', 'acrylic', '#152730', 'Paint Commons · current · vallejo-catalogue-2026', '3bb1ea7b-7163-426f-8f20-4e5e6f880308'),
    ('vallejo', 'game-air', 'Alien Purple', '76.076', 'acrylic', '#55407B', 'Paint Commons · current · vallejo-catalogue-2026', '8a04fe03-f2c0-48d5-b01c-2f257190c405'),
    ('vallejo', 'game-air', 'Angel Green', '76.123', 'acrylic', '#222C1A', 'Paint Commons · current · vallejo-catalogue-2026', 'fc960979-e5b3-4f98-9606-0259c01dbd31'),
    ('vallejo', 'game-air', 'Athena Skin', '76.107', 'acrylic', '#AF5343', 'Paint Commons · current · vallejo-catalogue-2026', '4309a253-7c73-4e72-b357-4b4318adc707'),
    ('vallejo', 'game-air', 'Barbarian Flesh', '72.771', 'acrylic', '#A17C62', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fb727c87-27d0-4456-8197-30d5a1abe659'),
    ('vallejo', 'game-air', 'Barbarian Skin', '76.071', 'acrylic', '#7B5B37', 'Paint Commons · current · vallejo-catalogue-2026', '3e591e4e-849f-4667-8fa3-2fab4f0214ce'),
    ('vallejo', 'game-air', 'Beasty Brown', '76.043', 'acrylic', '#492D0B', 'Paint Commons · current · vallejo-catalogue-2026', 'c76dbfe1-23f1-4a30-9bab-4d18c57f9364'),
    ('vallejo', 'game-air', 'Bile Green', '76.122', 'acrylic', '#D5D900', 'Paint Commons · current · vallejo-catalogue-2026', '413de00b-601e-470f-9006-2293b54a30e9'),
    ('vallejo', 'game-air', 'Black', '76.051', 'acrylic', '#000000', 'Paint Commons · current · vallejo-catalogue-2026', 'decd903a-751b-4c6d-a854-91244acacb10'),
    ('vallejo', 'game-air', 'Bloody Red', '76.010', 'acrylic', '#9E1D13', 'Paint Commons · current · vallejo-catalogue-2026', '9a2873c6-0e8c-43a1-8bed-c97800735abd'),
    ('vallejo', 'game-air', 'Bone White', '76.034', 'acrylic', '#AF976A', 'Paint Commons · current · vallejo-catalogue-2026', '3901adb6-ea4a-4b9a-8809-5acbaf7d37de'),
    ('vallejo', 'game-air', 'Brassy Brass', '72.758', 'acrylic', '#A15323', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e850db55-f5e9-45e8-94ed-e07596593e6c'),
    ('vallejo', 'game-air', 'Bright Bronze', '72.757', 'acrylic', '#95664C', 'Paint Commons · discontinued · arcturus-miniature-paints', '9f10af9e-c8fa-419a-baa2-7717c2b9f674'),
    ('vallejo', 'game-air', 'Bronze Brown', '76.036', 'acrylic', '#B06721', 'Paint Commons · current · vallejo-catalogue-2026', 'e816fb66-8706-4a79-af2e-59eee7ddfb27'),
    ('vallejo', 'game-air', 'Bronze Flesh Tone', '72.736', 'acrylic', '#EF9849', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c2df7a3c-e3ae-4ce5-8de3-6170be50faf3'),
    ('vallejo', 'game-air', 'Burned Flesh', '72.770', 'acrylic', '#A26641', 'Paint Commons · discontinued · arcturus-miniature-paints', '56e118d5-7856-4591-8677-99ec798e2a9c'),
    ('vallejo', 'game-air', 'Camouﬂ age Green', '76.031', 'acrylic', '#786A2C', 'Paint Commons · current · vallejo-catalogue-2026', '4cb6a24d-55f4-4813-98b1-b8fd8b634ae9'),
    ('vallejo', 'game-air', 'Chain Mail Silver', '72.753', 'acrylic', '#AEAEAE', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c4ef00ac-1047-4894-aa63-e9850fa88512'),
    ('vallejo', 'game-air', 'Charred Brown', '76.045', 'acrylic', '#2D1B0F', 'Paint Commons · current · vallejo-catalogue-2026', '2ec4994f-2971-428d-a14b-fbdf6a4d146b'),
    ('vallejo', 'game-air', 'Cobra Leather', '72.740', 'acrylic', '#855C26', 'Paint Commons · discontinued · arcturus-miniature-paints', '86e64ff2-63a3-4137-85f8-407ec65929c4'),
    ('vallejo', 'game-air', 'Cold Grey', '72.750', 'acrylic', '#828385', 'Paint Commons · discontinued · arcturus-miniature-paints', '49056f9f-e3bf-4c16-af87-2824d142b9aa'),
    ('vallejo', 'game-air', 'Dark Flesh Tone', '72.744', 'acrylic', '#5B4844', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fa4c1284-5092-4e54-a67a-56021c11a6a1'),
    ('vallejo', 'game-air', 'Dark Green', '76.028', 'acrylic', '#242D22', 'Paint Commons · current · vallejo-catalogue-2026', '743890d1-d4fe-403f-844f-58aa2bc1f5dd'),
    ('vallejo', 'game-air', 'Dead Flesh', '76.035', 'acrylic', '#A58D45', 'Paint Commons · current · vallejo-catalogue-2026', '007aefd3-a87f-4218-bde8-9201bde82b4a'),
    ('vallejo', 'game-air', 'Dead White', '76.001', 'acrylic', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', 'f805e56f-58a3-449b-b67f-9d728f5fe5a4'),
    ('vallejo', 'game-air', 'Desert Yellow', '76.063', 'acrylic', '#7C5C29', 'Paint Commons · current · vallejo-catalogue-2026', '9d0c1395-8b42-4b9e-95de-adf22b5227d0'),
    ('vallejo', 'game-air', 'Dwarf Skin', '72.741', 'acrylic', '#D99169', 'Paint Commons · discontinued · arcturus-miniature-paints', '25a39f6d-ae6d-495e-b233-b990524337a7'),
    ('vallejo', 'game-air', 'Earth', '76.062', 'acrylic', '#413118', 'Paint Commons · current · vallejo-catalogue-2026', '45ad4afd-cbf8-4af0-bc64-c095a8f5f1ca'),
    ('vallejo', 'game-air', 'Electric Blue', '76.023', 'acrylic', '#337BA4', 'Paint Commons · current · vallejo-catalogue-2026', 'c9911511-d9cc-4b80-9ee7-2e3d00a91ff1'),
    ('vallejo', 'game-air', 'Elf Skin Tone', '76.004', 'acrylic', '#D68749', 'Paint Commons · current · vallejo-catalogue-2026', '51c596fc-7fef-43bc-8ab5-bb35a56961d2'),
    ('vallejo', 'game-air', 'Flesh', '72.769', 'acrylic', '#F6BD90', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd8bb9c96-050f-46d5-bfa6-b74e94925e2c'),
    ('vallejo', 'game-air', 'Ghost Green', '76.121', 'acrylic', '#54B383', 'Paint Commons · current · vallejo-catalogue-2026', '0c8cdc02-bb65-4b30-80bd-8fb5a223d61d'),
    ('vallejo', 'game-air', 'Glorious Gold', '72.756', 'acrylic', '#C4905E', 'Paint Commons · discontinued · arcturus-miniature-paints', '085e1e6a-8c5f-47f6-b883-db49826266da'),
    ('vallejo', 'game-air', 'Goblin Green', '72.730', 'acrylic', '#6B7342', 'Paint Commons · discontinued · arcturus-miniature-paints', '02483e01-fece-475b-beb9-b7be2c2141fe'),
    ('vallejo', 'game-air', 'Gold Yellow', '76.007', 'acrylic', '#ED6F03', 'Paint Commons · current · vallejo-catalogue-2026', 'd8bf6ef6-643f-46ab-81e8-198ffd082ac9'),
    ('vallejo', 'game-air', 'Gory Red', '72.711', 'acrylic', '#693B3D', 'Paint Commons · discontinued · arcturus-miniature-paints', '7dae51c0-057f-4df6-8ad7-810b71323aaa'),
    ('vallejo', 'game-air', 'Grunge Brown', '76.115', 'acrylic', '#633525', 'Paint Commons · current · vallejo-catalogue-2026', '0a89cd7a-f75c-42f9-8e5f-a7396ad4e695'),
    ('vallejo', 'game-air', 'Gunmetal', '72.754', 'acrylic', '#6E6F71', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e9372cec-66e0-4fdc-ad1f-5b6cb4bc6e8f'),
    ('vallejo', 'game-air', 'Hexed Lichen', '72.715', 'acrylic', '#39373A', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e2e7d7dc-7a12-461b-9c5d-2e96b9260c1c'),
    ('vallejo', 'game-air', 'Hot Orange', '72.709', 'acrylic', '#E64C2A', 'Paint Commons · discontinued · arcturus-miniature-paints', '2280832d-93ec-48c3-b9fb-997a6404cbbb'),
    ('vallejo', 'game-air', 'Imperial Blue', '76.020', 'acrylic', '#191A2F', 'Paint Commons · current · vallejo-catalogue-2026', '670141e2-085e-4f13-96b9-ee8c48268e25'),
    ('vallejo', 'game-air', 'Jade Green', '76.026', 'acrylic', '#00654C', 'Paint Commons · current · vallejo-catalogue-2026', '27a81ef1-463e-4799-9560-40922f0ebf12'),
    ('vallejo', 'game-air', 'Khaki', '72.761', 'acrylic', '#AA9D73', 'Paint Commons · discontinued · arcturus-miniature-paints', '9de84632-c6e8-4b48-9dda-ab8c9c89d172'),
    ('vallejo', 'game-air', 'Leather Brown', '76.040', 'acrylic', '#5E3D19', 'Paint Commons · current · vallejo-catalogue-2026', '92a7afcb-fa48-48eb-8eac-cc9ced8862ac'),
    ('vallejo', 'game-air', 'Light Livery Green', '72.733', 'acrylic', '#92BD16', 'Paint Commons · discontinued · arcturus-miniature-paints', '32b86560-182f-49bb-add7-e3916a9dc313'),
    ('vallejo', 'game-air', 'Lustful Purple', '76.114', 'acrylic', '#8965A8', 'Paint Commons · current · vallejo-catalogue-2026', '6f0c7ec0-000a-4a70-ae22-621bc405f760'),
    ('vallejo', 'game-air', 'Magic Blue', '76.021', 'acrylic', '#1C3F87', 'Paint Commons · current · vallejo-catalogue-2026', 'bd594aab-86eb-47f7-930a-b407c158c2d3'),
    ('vallejo', 'game-air', 'Midnight Purple', '76.116', 'acrylic', '#170A17', 'Paint Commons · current · vallejo-catalogue-2026', '49afe79a-46de-43b8-bf90-2a546ace249a'),
    ('vallejo', 'game-air', 'Moon Yellow', '76.005', 'acrylic', '#EEA200', 'Paint Commons · current · vallejo-catalogue-2026', '1945daa3-f66b-4508-be5d-3b180046dd6c'),
    ('vallejo', 'game-air', 'Neutral Grey', '76.050', 'acrylic', '#474747', 'Paint Commons · current · vallejo-catalogue-2026', '7f88bfc5-4b38-435e-86ed-749fb7ab7f3d'),
    ('vallejo', 'game-air', 'Night Blue', '76.019', 'acrylic', '#1C1A24', 'Paint Commons · current · vallejo-catalogue-2026', '9b2ec0b3-5025-4e05-bfee-9d5ccafb18fc'),
    ('vallejo', 'game-air', 'Nocturnal Red', '76.111', 'acrylic', '#2C1211', 'Paint Commons · current · vallejo-catalogue-2026', 'a30c67d4-9bee-4276-bb56-6f7fdd856eb7'),
    ('vallejo', 'game-air', 'Orange Fire', '76.008', 'acrylic', '#E84B0F', 'Paint Commons · current · vallejo-catalogue-2026', 'bed98ca0-0e10-4bfa-a4f6-895610cd83cb'),
    ('vallejo', 'game-air', 'Pale Flesh', '76.003', 'acrylic', '#E0A17B', 'Paint Commons · current · vallejo-catalogue-2026', '4e19df27-a3ac-459e-8e4f-494747f7f3ec'),
    ('vallejo', 'game-air', 'Parasite Brown', '76.042', 'acrylic', '#67370D', 'Paint Commons · current · vallejo-catalogue-2026', 'efe08423-f855-40d7-a5bc-c8c971f4e45a'),
    ('vallejo', 'game-air', 'Polished Gold', '72.755', 'acrylic', '#EBAE00', 'Paint Commons · discontinued · arcturus-miniature-paints', '43b6aaa9-dc17-4616-92ce-f536d53adabf'),
    ('vallejo', 'game-air', 'Red Terracotta', '72.772', 'acrylic', '#79423D', 'Paint Commons · discontinued · arcturus-miniature-paints', '1c3dbe17-ed0e-481d-8ed3-b18ee050d895'),
    ('vallejo', 'game-air', 'Rosy Flesh', '76.100', 'acrylic', '#E16F58', 'Paint Commons · current · vallejo-catalogue-2026', 'c112febb-1cab-48e5-9d3f-bb4ac261bf49'),
    ('vallejo', 'game-air', 'Royal Purple', '76.016', 'acrylic', '#291D33', 'Paint Commons · current · vallejo-catalogue-2026', '2978abf4-df5b-4aee-af32-d8c5411b7837'),
    ('vallejo', 'game-air', 'Scarlet Red', '76.012', 'acrylic', '#3F120E', 'Paint Commons · current · vallejo-catalogue-2026', '980abe8f-81f4-420d-8992-688998b364c3'),
    ('vallejo', 'game-air', 'Scorpy Green', '76.032', 'acrylic', '#527A34', 'Paint Commons · current · vallejo-catalogue-2026', '5b0b05fb-3e09-47eb-b88a-85dbdaaee59f'),
    ('vallejo', 'game-air', 'Scurvy Green', '76.027', 'acrylic', '#183A33', 'Paint Commons · current · vallejo-catalogue-2026', '52b9be53-2b5a-4e74-88ec-d866483e2fdf')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'game-air', 'Sick Green', '72.729', 'acrylic', '#246B49', 'Paint Commons · discontinued · arcturus-miniature-paints', '5a9d734c-c0d1-4498-96a1-e558f3e7c7bd'),
    ('vallejo', 'game-air', 'Silver', '72.752', 'acrylic', '#A7ACB0', 'Paint Commons · discontinued · arcturus-miniature-paints', '3dc71b2e-8bb0-47d4-8890-914483f653d4'),
    ('vallejo', 'game-air', 'Sombre Grey', '76.048', 'acrylic', '#353C43', 'Paint Commons · current · vallejo-catalogue-2026', 'a8a5c0f9-4974-435f-a6ee-b795c717ffd0'),
    ('vallejo', 'game-air', 'Squid Pink', '76.013', 'acrylic', '#B75E99', 'Paint Commons · current · vallejo-catalogue-2026', '6be22730-a936-4161-a2ce-4ede61326a0f'),
    ('vallejo', 'game-air', 'Stonewall Grey', '76.049', 'acrylic', '#726C65', 'Paint Commons · current · vallejo-catalogue-2026', '0f9904b7-50fb-4403-8827-071156ba658b'),
    ('vallejo', 'game-air', 'Sun Yellow', '76.006', 'acrylic', '#F39600', 'Paint Commons · current · vallejo-catalogue-2026', 'af9bda16-71ab-4828-96ea-1113dc77e29f'),
    ('vallejo', 'game-air', 'Sunrise Blue', '76.118', 'acrylic', '#52B0D4', 'Paint Commons · current · vallejo-catalogue-2026', '2f65462c-4c4e-490f-8bfb-a707a2dd7bee'),
    ('vallejo', 'game-air', 'Toxic Yellow', '76.109', 'acrylic', '#EDC333', 'Paint Commons · current · vallejo-catalogue-2026', '525ae4f8-35a1-4ecf-85f0-52863ea77aa5'),
    ('vallejo', 'game-air', 'Turquoise', '76.024', 'acrylic', '#004A52', 'Paint Commons · current · vallejo-catalogue-2026', '5b18bb08-9a55-44ff-a6cd-9fe762455a37'),
    ('vallejo', 'game-air', 'Ultramarine Blue', '76.022', 'acrylic', '#232340', 'Paint Commons · current · vallejo-catalogue-2026', '18fd3b56-1b59-4457-afe5-3a583534d47c'),
    ('vallejo', 'game-air', 'Warlord Purple', '76.014', 'acrylic', '#5D1737', 'Paint Commons · current · vallejo-catalogue-2026', 'a6ec04ff-70bb-4fbe-80cb-80f627dc2987'),
    ('vallejo', 'game-air', 'Wolf Grey', '76.047', 'acrylic', '#A7B9BD', 'Paint Commons · current · vallejo-catalogue-2026', '83da588d-1ebd-454d-9ecb-94314eab230c'),
    ('vallejo', 'game-color', 'Abyssal Turquoise', '72.120', 'acrylic', '#122332', 'Paint Commons · current · vallejo-catalogue-2026', '7a6fd0cb-c6aa-4c79-94f0-bef4ed3ed0d6'),
    ('vallejo', 'game-color', 'Alien Purple', '72.076', 'acrylic', '#53407B', 'Paint Commons · current · vallejo-catalogue-2026', 'd022458b-035c-4047-b79d-9a89f5e3ffa0'),
    ('vallejo', 'game-color', 'Angel Green', '72.123', 'acrylic', '#233721', 'Paint Commons · current · vallejo-catalogue-2026', '39290b1a-9da0-4716-9c1c-781dd5c5bb9b'),
    ('vallejo', 'game-color', 'Aquamarine', '72.119', 'acrylic', '#007B74', 'Paint Commons · current · vallejo-catalogue-2026', '92e03e8d-c7d5-499f-bc1d-bd088b29807c'),
    ('vallejo', 'game-color', 'Arctic White', '72.002', 'acrylic', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', '1403a964-e63c-4628-bc18-3aefe2d398e7'),
    ('vallejo', 'game-color', 'Athena Skin', '72.107', 'acrylic', '#B36254', 'Paint Commons · current · vallejo-catalogue-2026', '1a7b7af7-2e28-4859-9848-62b051add79a'),
    ('vallejo', 'game-color', 'Barbarian Skin', '72.071', 'acrylic', '#77593F', 'Paint Commons · current · vallejo-catalogue-2026', 'eb100632-1eb6-485e-a39b-d921f612e2f5'),
    ('vallejo', 'game-color', 'Beasty Brown', '72.043', 'acrylic', '#55371C', 'Paint Commons · current · vallejo-catalogue-2026', 'cf63779b-259f-4ba5-b14d-ee611df0eeb1'),
    ('vallejo', 'game-color', 'Bile Green', '72.122', 'acrylic', '#D5D900', 'Paint Commons · current · vallejo-catalogue-2026', '0e2cfcee-badd-41b0-9eb4-202be31f497b'),
    ('vallejo', 'game-color', 'Black', '72.051', 'acrylic', '#000000', 'Paint Commons · current · vallejo-catalogue-2026', '206eea03-6ddb-4b40-8873-12d5044dee49'),
    ('vallejo', 'game-color', 'Bloody Red', '72.010', 'acrylic', '#D31D1A', 'Paint Commons · current · vallejo-catalogue-2026', 'f6a60372-a946-4cf2-8a5c-bbb505b25bd5'),
    ('vallejo', 'game-color', 'Bone White', '72.034', 'acrylic', '#B39A6D', 'Paint Commons · current · vallejo-catalogue-2026', '7c380b35-cdbd-4ce8-bda4-7877caccf137'),
    ('vallejo', 'game-color', 'Bronze Fleshtone', '72.036', 'wash', '#985A1B', 'Paint Commons · current · vallejo-catalogue-2026', '634d8469-431c-4e6d-9158-665a4603bb25'),
    ('vallejo', 'game-color', 'Brown', '72.092', 'acrylic', '#9A632A', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c2d21f0a-1c1e-4bff-869f-6f692db3a140'),
    ('vallejo', 'game-color', 'Camouﬂ age Green', '72.031', 'acrylic', '#6E6128', 'Paint Commons · current · vallejo-catalogue-2026', '64517621-b807-4be8-b6ee-4e46bb3cb4cf'),
    ('vallejo', 'game-color', 'Cayman Green', '72.067', 'acrylic', '#40391A', 'Paint Commons · current · vallejo-catalogue-2026', '2c9a19de-4c8b-4218-b49c-d16aa8c1c905'),
    ('vallejo', 'game-color', 'Charcoal', '72.155', 'acrylic', '#18170E', 'Paint Commons · current · vallejo-catalogue-2026', 'ef7eddae-3744-4b01-b964-36b474db19a9'),
    ('vallejo', 'game-color', 'Charred Brown', '72.045', 'acrylic', '#271A14', 'Paint Commons · current · vallejo-catalogue-2026', '8e7deb4b-bcab-4827-9818-c4eeb23b1dee'),
    ('vallejo', 'game-color', 'Dark Blue', '72.017', 'acrylic', '#464775', 'Paint Commons · discontinued · arcturus-miniature-paints', '573617fc-bfdc-4d51-abae-4dc3a14bc45b'),
    ('vallejo', 'game-color', 'Dark Flesh Tone', '72.044', 'acrylic', '#401F14', 'Paint Commons · current · vallejo-catalogue-2026', '5859047d-2af9-4759-ab52-0e07f9ab9957'),
    ('vallejo', 'game-color', 'Dark Green', '72.028', 'acrylic', '#112317', 'Paint Commons · current · vallejo-catalogue-2026', '39fa14dd-ff9f-48de-9bee-78f3e55b8983'),
    ('vallejo', 'game-color', 'Dead Flesh', '72.035', 'acrylic', '#937F3A', 'Paint Commons · current · vallejo-catalogue-2026', 'cfd56532-705c-47e8-85bf-d88393164d4d'),
    ('vallejo', 'game-color', 'Dead White', '72.001', 'acrylic', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', 'b8064ecd-fa61-4471-960f-6e418c9c6d79'),
    ('vallejo', 'game-color', 'Deep Magenta', '72.113', 'acrylic', '#4A1B2E', 'Paint Commons · current · vallejo-catalogue-2026', '38892bac-59ee-469d-a5a9-d9b51b3239a2'),
    ('vallejo', 'game-color', 'Desert Yellow', '72.063', 'acrylic', '#7B5B2B', 'Paint Commons · current · vallejo-catalogue-2026', 'b64c16e8-7542-4a0c-8401-c38aa952f56a'),
    ('vallejo', 'game-color', 'Dirty Grey', '72.145', 'acrylic', '#493D20', 'Paint Commons · current · vallejo-catalogue-2026', '82944fe0-8e74-4df2-b723-94f0365abec3'),
    ('vallejo', 'game-color', 'Dried Blood', '72.133', 'acrylic', '#622A1D', 'Paint Commons · discontinued · arcturus-miniature-paints', '72ddf8ca-293c-4179-ad03-94d7402e364a'),
    ('vallejo', 'game-color', 'Dry Rust', '72.136', 'acrylic', '#5E332D', 'Paint Commons · discontinued · arcturus-miniature-paints', '25401690-43c6-4bed-9c56-dd04bc2c230c'),
    ('vallejo', 'game-color', 'Dwarf Skin', '72.041', 'acrylic', '#D99169', 'Paint Commons · discontinued · arcturus-miniature-paints', '9dca8c13-73fb-466d-921b-33e7e8197c52'),
    ('vallejo', 'game-color', 'Earth', '72.062', 'acrylic', '#553D24', 'Paint Commons · current · vallejo-catalogue-2026', '67294248-08a9-43b9-8716-360bd2888909'),
    ('vallejo', 'game-color', 'Electric Blue', '72.023', 'acrylic', '#006C87', 'Paint Commons · current · vallejo-catalogue-2026', 'dbc147cc-fc41-462b-a110-a58da7a3a97c'),
    ('vallejo', 'game-color', 'Elf Skin Tone', '72.004', 'acrylic', '#C37D51', 'Paint Commons · current · vallejo-catalogue-2026', '73dd73c6-3efc-4dcc-89a1-a6eaa8a7bcf3'),
    ('vallejo', 'game-color', 'Elfi c Blue', '72.117', 'acrylic', '#3D5474', 'Paint Commons · current · vallejo-catalogue-2026', 'e7fb2768-b0dc-4cd3-b1f4-5b702e241827'),
    ('vallejo', 'game-color', 'Elfi c Flesh', '72.098', 'acrylic', '#F0D5A2', 'Paint Commons · current · vallejo-catalogue-2026', '054353ea-d2e2-4416-975d-ec3de839ea4e'),
    ('vallejo', 'game-color', 'Evil Red', '72.112', 'acrylic', '#451E25', 'Paint Commons · current · vallejo-catalogue-2026', 'e0c42bc1-fc97-47c5-ab6e-6c58acc24411'),
    ('vallejo', 'game-color', 'Filthy Brown', '72.037', 'acrylic', '#E99300', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a3b8c5a1-bbc6-43aa-b59e-3e177429437b'),
    ('vallejo', 'game-color-fluo', 'Fluorescent Blue', '72.160', 'acrylic', '#0079B8', 'Paint Commons · current · vallejo-catalogue-2026', '42bfbc27-e475-4070-ab1b-05073a1558df'),
    ('vallejo', 'game-color-fluo', 'Fluorescent Cold Green', '72.161', 'acrylic', '#005F4D', 'Paint Commons · current · vallejo-catalogue-2026', '3c3ef0e0-3f68-4dfc-9caf-362cc85905a1'),
    ('vallejo', 'game-color-fluo', 'Fluorescent Green', '72.104', 'acrylic', '#5AB030', 'Paint Commons · current · vallejo-catalogue-2026', 'cc44499b-af0b-485b-81e2-1e3d47168eac'),
    ('vallejo', 'game-color-fluo', 'Fluorescent Magenta', '72.158', 'acrylic', '#E8338A', 'Paint Commons · current · vallejo-catalogue-2026', 'd848a80d-7381-4cda-9919-d749d2accfc8'),
    ('vallejo', 'game-color-fluo', 'Fluorescent Orange', '72.156', 'acrylic', '#E63A11', 'Paint Commons · current · vallejo-catalogue-2026', '48c30641-f4d6-4cd0-a204-f02421b7e363'),
    ('vallejo', 'game-color-fluo', 'Fluorescent Red', '72.157', 'acrylic', '#E32D3E', 'Paint Commons · current · vallejo-catalogue-2026', '47e7cf85-cece-4add-96f7-e2e39b2ef618'),
    ('vallejo', 'game-color-fluo', 'Fluorescent Violet', '72.159', 'acrylic', '#6D2579', 'Paint Commons · current · vallejo-catalogue-2026', '9a0900cf-2319-4071-aa23-2217b7c7745f'),
    ('vallejo', 'game-color-fluo', 'Fluorescent Yellow', '72.103', 'acrylic', '#FAEA3D', 'Paint Commons · current · vallejo-catalogue-2026', 'eac4ba71-967a-48c5-a99e-24a6478576f4'),
    ('vallejo', 'game-color', 'Foul Green', '72.025', 'acrylic', '#146D52', 'Paint Commons · current · vallejo-catalogue-2026', 'e1930934-8093-41be-903e-271deaad76f6'),
    ('vallejo', 'game-color', 'Fresh Blood', '72.132', 'acrylic', '#7E2B19', 'Paint Commons · discontinued · arcturus-miniature-paints', '27d15b9e-e259-4e10-8241-4bc1c0f3b142'),
    ('vallejo', 'game-color', 'Ghost Green', '72.121', 'acrylic', '#5BB788', 'Paint Commons · current · vallejo-catalogue-2026', 'dd10cd66-4225-4401-9d39-49d4a37e446c'),
    ('vallejo', 'game-color', 'Ghost Grey', '72.046', 'acrylic', '#C2CBD4', 'Paint Commons · discontinued · arcturus-miniature-paints', '9a04809a-dd81-49e1-bd20-160a3e517cf4'),
    ('vallejo', 'game-color', 'Glacier Blue', '72.095', 'acrylic', '#B7CFEB', 'Paint Commons · current · vallejo-catalogue-2026', '45775f40-8aef-4303-b90a-adf42dd3fff7'),
    ('vallejo', 'game-color', 'Goblin Green', '72.030', 'acrylic', '#434F29', 'Paint Commons · current · vallejo-catalogue-2026', '13f34b7b-b271-417e-8cda-16715cfe0bbc'),
    ('vallejo', 'game-color', 'Gold Yellow', '72.007', 'acrylic', '#E67711', 'Paint Commons · current · vallejo-catalogue-2026', '11a9cffa-00d9-4035-93d1-dda89dd07ef9'),
    ('vallejo', 'game-color', 'Gorgon Brown', '72.124', 'acrylic', '#3D2216', 'Paint Commons · current · vallejo-catalogue-2026', '8ca645c2-2d3e-4261-9a55-bdaeffc6a3e3'),
    ('vallejo', 'game-color', 'Gory Red', '72.011', 'acrylic', '#611715', 'Paint Commons · current · vallejo-catalogue-2026', '96622323-4b16-469e-a2d0-730c16d07eed'),
    ('vallejo', 'game-color', 'Grunge Brown', '72.115', 'acrylic', '#69361B', 'Paint Commons · current · vallejo-catalogue-2026', '3dcdb071-7be9-4e05-b867-3404f9c1b7d3'),
    ('vallejo', 'game-color', 'Heavy Black Green', '72.147', 'acrylic', '#3E4943', 'Paint Commons · discontinued · arcturus-miniature-paints', '70171d67-9dbb-439d-b594-38716a05bf0e'),
    ('vallejo', 'game-color', 'Heavy Blue', '72.143', 'acrylic', '#405B78', 'Paint Commons · discontinued · arcturus-miniature-paints', '9e4a2586-7681-414f-ad11-8c1d693432ce'),
    ('vallejo', 'game-color', 'Heavy Bluegrey', '72.144', 'acrylic', '#CBCAC8', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a3079bf7-0d74-458a-bf8e-52731082d95a'),
    ('vallejo', 'game-color', 'Heavy Brown', '72.153', 'acrylic', '#7B674E', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ca44bdd8-6aba-4d24-8f34-5c65676ba4ab'),
    ('vallejo', 'game-color', 'Heavy Gold Brown', '72.151', 'acrylic', '#B68644', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f72a0a8d-0bd9-45d6-af25-114e9777fc76'),
    ('vallejo', 'game-color', 'Heavy Green', '72.146', 'acrylic', '#566637', 'Paint Commons · discontinued · arcturus-miniature-paints', 'eac3cd95-a5f1-49b7-9761-ae3eb18ccb96'),
    ('vallejo', 'game-color', 'Heavy Kakhi', '72.149', 'acrylic', '#B49F50', 'Paint Commons · discontinued · arcturus-miniature-paints', '9d4da509-f34b-4ae9-90f2-f6bcb797e5bf'),
    ('vallejo', 'game-color', 'Heavy Ochre', '72.150', 'acrylic', '#AE7727', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd0ef2b42-fdcb-4666-b11c-5baf953fd492'),
    ('vallejo', 'game-color', 'Heavy Orange', '72.152', 'acrylic', '#EA5E0F', 'Paint Commons · discontinued · arcturus-miniature-paints', '904413d0-58e9-4c21-b927-a966ac877318'),
    ('vallejo', 'game-color', 'Heavy Red', '72.141', 'acrylic', '#8D363C', 'Paint Commons · discontinued · arcturus-miniature-paints', '3173eeff-3c13-4613-9ec7-959d8ba18c34'),
    ('vallejo', 'game-color', 'Heavy Siena', '72.154', 'acrylic', '#5E483B', 'Paint Commons · discontinued · arcturus-miniature-paints', '4188ee4c-d54d-4c0e-ac3b-8d758e8ba395'),
    ('vallejo', 'game-color', 'Heavy Skin Tone', '72.140', 'acrylic', '#AD8468', 'Paint Commons · discontinued · arcturus-miniature-paints', '4bbc058b-8b09-45f8-9dea-f0db6c32bf9c'),
    ('vallejo', 'game-color', 'Heavy Violet', '72.142', 'acrylic', '#484069', 'Paint Commons · discontinued · arcturus-miniature-paints', 'dd7df048-6bfa-46d9-86fe-a51467b6bb3f'),
    ('vallejo', 'game-color', 'Hexed Lichen', '72.015', 'acrylic', '#341938', 'Paint Commons · current · vallejo-catalogue-2026', '05ac5ece-f00b-4f55-bc99-b7b414edeb10')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'game-color', 'Hot Orange', '72.009', 'acrylic', '#D7311D', 'Paint Commons · current · vallejo-catalogue-2026', '6b3bdfdf-a43d-4333-bc3e-286945618291'),
    ('vallejo', 'game-color', 'Imperial Blue', '72.020', 'acrylic', '#122032', 'Paint Commons · current · vallejo-catalogue-2026', '484a2b0b-265a-419c-8c2c-314a9efa4b64'),
    ('vallejo', 'game-color-ink', 'Black Green', '72.090', 'ink', '#243A2B', 'Paint Commons · current · vallejo-catalogue-2026', 'ff5eb9be-202e-431a-8757-24ccbd535366'),
    ('vallejo', 'game-color-ink', 'Blue', '72.088', 'ink', '#153768', 'Paint Commons · current · vallejo-catalogue-2026', 'd5c807ed-f32f-4904-a5e5-646b159fb2f5'),
    ('vallejo', 'game-color-ink', 'Dark Turquoise', '72.084', 'ink', '#043E3C', 'Paint Commons · current · vallejo-catalogue-2026', 'a556b47f-ffc4-4abc-88d9-7305893b6805'),
    ('vallejo', 'game-color-ink', 'Green', '72.089', 'ink', '#007033', 'Paint Commons · current · vallejo-catalogue-2026', 'ecaf9004-c10b-416b-8d7c-49219df0fa22'),
    ('vallejo', 'game-color-ink', 'Magenta', '72.083', 'ink', '#9B2241', 'Paint Commons · current · vallejo-catalogue-2026', 'dd77f041-d98e-4e47-be0d-454003347c02'),
    ('vallejo', 'game-color-ink', 'Red', '72.086', 'ink', '#A71521', 'Paint Commons · current · vallejo-catalogue-2026', '5823628e-cd20-44b2-bb80-cf3b0d3c484f'),
    ('vallejo', 'game-color-ink', 'Sepia', '72.091', 'ink', '#332512', 'Paint Commons · current · vallejo-catalogue-2026', '4922fea0-1f73-40d4-ad3b-86cf333fde46'),
    ('vallejo', 'game-color-ink', 'Skin', '72.093', 'ink', '#442018', 'Paint Commons · current · vallejo-catalogue-2026', 'ecf58515-9986-4763-8fdc-2f3562bd4bc5'),
    ('vallejo', 'game-color-ink', 'Violet', '72.087', 'ink', '#49315E', 'Paint Commons · current · vallejo-catalogue-2026', 'b6223d24-814c-45bb-a871-19c329ae03f9'),
    ('vallejo', 'game-color-ink', 'White', '72.082', 'ink', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', 'cf033a3a-f499-47da-a569-a7dc11025df6'),
    ('vallejo', 'game-color-ink', 'Yellow', '72.085', 'ink', '#E99B12', 'Paint Commons · current · vallejo-catalogue-2026', '79f30e1c-4cc1-468a-aebc-9b159cc6093d'),
    ('vallejo', 'game-color', 'Jade Green', '72.026', 'acrylic', '#004837', 'Paint Commons · current · vallejo-catalogue-2026', '004bb368-e8d4-449e-871b-34f6644642fc'),
    ('vallejo', 'game-color', 'Khaki', '72.061', 'acrylic', '#776246', 'Paint Commons · current · vallejo-catalogue-2026', '44ac56f1-d1b3-463d-8f25-029119b4c3d3'),
    ('vallejo', 'game-color', 'Leather Brown', '72.040', 'acrylic', '#4E3412', 'Paint Commons · current · vallejo-catalogue-2026', 'be27d234-3ba8-4998-99da-c77b2ef3fc22'),
    ('vallejo', 'game-color', 'Livery Green', '72.033', 'acrylic', '#9DC451', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ca0a4c1d-7cdc-4469-84e3-c48e115c006b'),
    ('vallejo', 'game-color', 'Lustful Purple', '72.114', 'acrylic', '#7D5F92', 'Paint Commons · current · vallejo-catalogue-2026', '80d53d0a-df61-4789-8b03-1f8602cc4f06'),
    ('vallejo', 'game-color', 'Magic Blue', '72.021', 'acrylic', '#133C7D', 'Paint Commons · current · vallejo-catalogue-2026', 'b56e5e94-3d18-4472-a63a-04e0c9787e0d'),
    ('vallejo', 'game-color-metallic', 'Brassy Brass', '72.058', 'metallic', '#B97D5A', 'Paint Commons · current · vallejo-catalogue-2026', '85387f40-f5d9-411b-be50-2ebe29068379'),
    ('vallejo', 'game-color-metallic', 'Bright Bronze', '72.057', 'metallic', '#B27634', 'Paint Commons · current · vallejo-catalogue-2026', '8da64e5e-3226-405d-88a3-109d5f4170b2'),
    ('vallejo', 'game-color-metallic', 'Chainmail', '72.053', 'metallic', '#A7ACB1', 'Paint Commons · current · vallejo-catalogue-2026', '5b144060-9a79-4469-9539-1474d49f864b'),
    ('vallejo', 'game-color-metallic', 'Dark Gunmetal', '72.054', 'metallic', '#86868B', 'Paint Commons · current · vallejo-catalogue-2026', '5811ec35-77e4-4a46-8e4d-f6bca9918d22'),
    ('vallejo', 'game-color-metallic', 'Glorious Gold', '72.056', 'metallic', '#DA994A', 'Paint Commons · current · vallejo-catalogue-2026', '300e4f51-395b-4a30-8f77-3f32ccef154d'),
    ('vallejo', 'game-color-metallic', 'Hammered Copper', '72.059', 'metallic', '#8B6954', 'Paint Commons · current · vallejo-catalogue-2026', 'ea670413-00c9-4c4d-a76c-a0dd69ba3f97'),
    ('vallejo', 'game-color-metallic', 'Polished Gold', '72.055', 'metallic', '#E9C245', 'Paint Commons · current · vallejo-catalogue-2026', '0d1979bf-000e-411e-814d-b9746c810829'),
    ('vallejo', 'game-color-metallic', 'Silver', '72.052', 'metallic', '#BEC3C4', 'Paint Commons · current · vallejo-catalogue-2026', '213705bc-10a8-4ae4-adff-06c83667c6e8'),
    ('vallejo', 'game-color-metallic', 'Tinny Tin', '72.060', 'metallic', '#6F513E', 'Paint Commons · current · vallejo-catalogue-2026', '195773f4-0f88-4ec9-890b-1f23ba5fa127'),
    ('vallejo', 'game-color', 'Midnight Purple', '72.116', 'acrylic', '#241431', 'Paint Commons · current · vallejo-catalogue-2026', '9d1aabd8-eac8-40de-8a0e-ec5391cab2bc'),
    ('vallejo', 'game-color', 'Moon Yellow', '72.005', 'acrylic', '#EEB700', 'Paint Commons · current · vallejo-catalogue-2026', 'd2f18788-7e13-4f5a-805f-88d47721f61f'),
    ('vallejo', 'game-color', 'Mutation Green', '72.105', 'acrylic', '#4C7650', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b34a0d92-cce0-45d9-88dc-33f8be1e8cd4'),
    ('vallejo', 'game-color', 'Neutral Grey', '72.050', 'acrylic', '#474743', 'Paint Commons · current · vallejo-catalogue-2026', '88d2ba69-9ac7-4ef9-9183-6cc5b31ade4b'),
    ('vallejo', 'game-color', 'Night Blue', '72.019', 'acrylic', '#0F0E1C', 'Paint Commons · current · vallejo-catalogue-2026', '7e38b955-17cd-4203-a892-f1873e7aedba'),
    ('vallejo', 'game-color', 'Nocturnal Red', '72.111', 'acrylic', '#541C22', 'Paint Commons · current · vallejo-catalogue-2026', 'f8a8a3f2-ab50-4b38-9da5-4b5bc61e9a80'),
    ('vallejo', 'game-color', 'Off-White', '72.101', 'acrylic', '#FFEFB7', 'Paint Commons · current · vallejo-catalogue-2026', '4869090e-e40f-4556-b53c-3851e8cf51b2'),
    ('vallejo', 'game-color', 'Orange Fire', '72.008', 'acrylic', '#E9531D', 'Paint Commons · current · vallejo-catalogue-2026', '60a85690-594b-4687-b987-e0c817754d81'),
    ('vallejo', 'game-color', 'Pale Flesh', '72.003', 'acrylic', '#CE997A', 'Paint Commons · current · vallejo-catalogue-2026', 'd93b46eb-7609-4220-88e2-2b7652dbabcc'),
    ('vallejo', 'game-color', 'Pale Yellow', '72.097', 'acrylic', '#EBCE7E', 'Paint Commons · discontinued · arcturus-miniature-paints', '993e9056-cec0-41dd-9936-2a47ce4057ef'),
    ('vallejo', 'game-color', 'Parasite Brown', '72.042', 'acrylic', '#6F3B19', 'Paint Commons · current · vallejo-catalogue-2026', '3d0a3fdf-3db4-4943-b0a3-a49210f33b57'),
    ('vallejo', 'game-color', 'Plague Brown', '72.039', 'acrylic', '#8E5D24', 'Paint Commons · current · vallejo-catalogue-2026', '1c37d875-d17c-49d6-b7d8-d1f13d9e8245'),
    ('vallejo', 'game-color', 'Rosy Flesh', '72.100', 'acrylic', '#E17161', 'Paint Commons · current · vallejo-catalogue-2026', 'aa2c2763-f2da-45ca-bc38-63b82870b6db'),
    ('vallejo', 'game-color', 'Rotten White', '72.130', 'acrylic', '#F0EEEF', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f052d941-0a7a-4320-9123-aaf44296fb7a'),
    ('vallejo', 'game-color', 'Royal Purple', '72.016', 'acrylic', '#24182F', 'Paint Commons · current · vallejo-catalogue-2026', 'f335cce0-9eb1-4fdd-a665-f84a7ad65484'),
    ('vallejo', 'game-color', 'Rust', '72.131', 'acrylic', '#E45314', 'Paint Commons · discontinued · arcturus-miniature-paints', '1b97f572-d1c7-4650-87f3-45018912e8d4'),
    ('vallejo', 'game-color', 'Scarlet Blood', '72.106', 'acrylic', '#AB1F1C', 'Paint Commons · current · vallejo-catalogue-2026', '84fb37b8-5bc9-404a-8701-94c698ea268d'),
    ('vallejo', 'game-color', 'Scarlet Red', '72.012', 'acrylic', '#571A21', 'Paint Commons · current · vallejo-catalogue-2026', '4c97bdd0-8122-4486-bf95-be94688f867f'),
    ('vallejo', 'game-color', 'Scorpy Green', '72.032', 'acrylic', '#417A33', 'Paint Commons · current · vallejo-catalogue-2026', '40093c19-fa45-42d8-98f1-415f690c08aa'),
    ('vallejo', 'game-color', 'Scrofulous Brown', '72.038', 'acrylic', '#A85E16', 'Paint Commons · current · vallejo-catalogue-2026', '2fd712e2-d783-4b7b-9167-2163a300c38b'),
    ('vallejo', 'game-color', 'Scurvy Green', '72.027', 'acrylic', '#003425', 'Paint Commons · current · vallejo-catalogue-2026', '29dd0912-b00e-4a5e-8b35-a3a19420254d'),
    ('vallejo', 'game-color', 'Sick Green', '72.029', 'acrylic', '#3B5A33', 'Paint Commons · current · vallejo-catalogue-2026', '2d60aef6-a07f-4473-9f96-b0c89b48fd30'),
    ('vallejo', 'game-color', 'Skin Tone', '72.099', 'acrylic', '#E3AB84', 'Paint Commons · current · vallejo-catalogue-2026', 'bd6b183e-6fb5-4133-bf96-f6ff03187ef4'),
    ('vallejo', 'game-color', 'Smokey Ink', '72.068', 'acrylic', '#493632', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e33cd9d1-ff11-4daa-832e-a451c27a795b'),
    ('vallejo', 'game-color', 'Sombre Grey', '72.048', 'acrylic', '#373E45', 'Paint Commons · current · vallejo-catalogue-2026', 'a5d96f39-079f-4c62-9738-1eed018eb4a8'),
    ('vallejo', 'game-color-special-fx', 'Acid', '72.607', 'effect', '#6BA361', 'Paint Commons · current · vallejo-catalogue-2026', '47205a92-1ce5-477b-83a5-82ce8fc9f73b'),
    ('vallejo', 'game-color-special-fx', 'Bile', '72.606', 'effect', '#BBCE11', 'Paint Commons · current · vallejo-catalogue-2026', '00201a97-b5bb-48ff-a58e-f3bda28eaeb3'),
    ('vallejo', 'game-color-special-fx', 'Corrosion', '72.608', 'effect', '#65352B', 'Paint Commons · current · vallejo-catalogue-2026', 'df64b272-3db0-40ff-815d-1ff2a18742ab'),
    ('vallejo', 'game-color-special-fx', 'Demon Blood', '72.603', 'effect', '#7A5387', 'Paint Commons · current · vallejo-catalogue-2026', 'f340cb19-acdc-43f2-95f1-f01e0b18e004'),
    ('vallejo', 'game-color-special-fx', 'Fresh Blood', '72.601', 'effect', '#EC665C', 'Paint Commons · current · vallejo-catalogue-2026', 'ab45dd76-c79f-46f3-8cd8-0be686f854c0'),
    ('vallejo', 'game-color-special-fx', 'Frost', '72.604', 'effect', '#62AEDB', 'Paint Commons · current · vallejo-catalogue-2026', 'dd3316b3-3c4f-4682-9d66-5d3269fb7601'),
    ('vallejo', 'game-color-special-fx', 'Galvanic Corrosion', '72.610', 'effect', '#D5742D', 'Paint Commons · current · vallejo-catalogue-2026', 'ed9bc210-487a-40ae-809b-b38a7df35eb1'),
    ('vallejo', 'game-color-special-fx', 'Green Rust', '72.605', 'effect', '#97C6B2', 'Paint Commons · current · vallejo-catalogue-2026', '2c6ae609-5dad-4f18-b784-de1c16f8f034'),
    ('vallejo', 'game-color-special-fx', 'Moss and Lichen', '72.611', 'effect', '#D3CC5D', 'Paint Commons · current · vallejo-catalogue-2026', '5259c703-d198-440f-ae84-a681b2b2fb2e'),
    ('vallejo', 'game-color-special-fx', 'Rust', '72.609', 'effect', '#715850', 'Paint Commons · current · vallejo-catalogue-2026', 'bd3ae650-5395-4c69-8ca7-e1cf483e3408'),
    ('vallejo', 'game-color-special-fx', 'Thick Blood', '72.602', 'effect', '#9A493B', 'Paint Commons · current · vallejo-catalogue-2026', '6c20e58d-6982-4fb7-af31-3aa45a883482'),
    ('vallejo', 'game-color-special-fx', 'Vomit', '72.600', 'effect', '#F5AD2F', 'Paint Commons · current · vallejo-catalogue-2026', 'b4b48051-abd6-4e70-a817-9e3ef6b07cdf'),
    ('vallejo', 'game-color', 'Squid Pink', '72.013', 'acrylic', '#CA6F9E', 'Paint Commons · current · vallejo-catalogue-2026', 'a4d2b3f4-c6c1-4fbc-9efb-a9c51b135ae8'),
    ('vallejo', 'game-color', 'Steel Grey', '72.102', 'acrylic', '#495962', 'Paint Commons · current · vallejo-catalogue-2026', 'a7f9d9c9-5dfa-4729-b723-d0425d23316d'),
    ('vallejo', 'game-color', 'Stonewall Grey', '72.049', 'acrylic', '#615D5B', 'Paint Commons · current · vallejo-catalogue-2026', '81b39714-ab8b-45a4-9a9f-715a091e19e4'),
    ('vallejo', 'game-color', 'Stormy Blue', '72.018', 'acrylic', '#413F57', 'Paint Commons · discontinued · arcturus-miniature-paints', 'afd1c9e1-aac8-47c1-93cc-336d7050ac4a'),
    ('vallejo', 'game-color', 'Succubus Skin', '72.108', 'acrylic', '#73413A', 'Paint Commons · current · vallejo-catalogue-2026', 'b817a915-a088-4620-9169-41bd8f8f411a'),
    ('vallejo', 'game-color', 'Sun Yellow', '72.006', 'acrylic', '#F39405', 'Paint Commons · current · vallejo-catalogue-2026', '6a8581a4-02ab-4474-a2d9-4f88a3f3ef77'),
    ('vallejo', 'game-color', 'Sunrise Blue', '72.118', 'acrylic', '#5FB8E0', 'Paint Commons · current · vallejo-catalogue-2026', 'bf7d9845-107a-485d-960c-22acf0689569'),
    ('vallejo', 'game-color', 'Sunset Orange', '72.110', 'acrylic', '#F08231', 'Paint Commons · current · vallejo-catalogue-2026', '11e07a02-747e-4743-8efa-f844f6a9a94e'),
    ('vallejo', 'game-color', 'Tan', '72.066', 'acrylic', '#7D4B3E', 'Paint Commons · current · vallejo-catalogue-2026', '1bec5ec9-63b8-46f7-accc-f02df4eeb9dc'),
    ('vallejo', 'game-color', 'Terracotta', '72.065', 'acrylic', '#693E38', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ac04fffe-e2a3-494a-af2f-f9edfe2ce353'),
    ('vallejo', 'game-color', 'Toxic Yellow', '72.109', 'acrylic', '#E2C339', 'Paint Commons · current · vallejo-catalogue-2026', '97812621-c6eb-4e76-b191-94dbfeabf57d'),
    ('vallejo', 'game-color', 'Turquoise', '72.024', 'acrylic', '#004145', 'Paint Commons · current · vallejo-catalogue-2026', 'd160cc88-f0f7-4250-86bb-08f132eab2a9'),
    ('vallejo', 'game-color', 'Ultramarine Blue', '72.022', 'acrylic', '#1A224A', 'Paint Commons · current · vallejo-catalogue-2026', 'ba4df4e4-65c8-48cb-ada8-c318e88075fb'),
    ('vallejo', 'game-color-varnish', 'Matt Polyur. Varnish', '72.651', 'varnish', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', '87a1ff34-f2d5-4a1a-926a-7264f75fbaa2'),
    ('vallejo', 'game-color-varnish', 'Satin Polyur. Varnish', '72.652', 'varnish', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', '1a9195a9-167e-455a-b8c4-afc8445d52a9')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'game-color-varnish', 'Ultra Matt Pol. Varnish', '72.653', 'varnish', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', 'f3be4ad9-8d65-48b3-b765-0f91cdf0421b'),
    ('vallejo', 'game-color', 'Verdigris', '72.096', 'acrylic', '#86C7A9', 'Paint Commons · current · vallejo-catalogue-2026', 'bf0cce54-7026-462d-afbd-5e9b6b2cecae'),
    ('vallejo', 'game-color', 'Vomit', '72.134', 'acrylic', '#847C33', 'Paint Commons · discontinued · arcturus-miniature-paints', '505c425d-b08c-4bfb-a626-29ea37c885e6'),
    ('vallejo', 'game-color', 'Warlord Purple', '72.014', 'acrylic', '#7D223E', 'Paint Commons · current · vallejo-catalogue-2026', '4d10aeaf-e673-405c-b173-cc68961f400c'),
    ('vallejo', 'game-color', 'Warm Grey', '72.148', 'acrylic', '#7F645E', 'Paint Commons · current · vallejo-catalogue-2026', 'd3101677-edc3-4ccb-81a9-f688d0fae459'),
    ('vallejo', 'game-color', 'Wolf Grey', '72.047', 'acrylic', '#95B4BB', 'Paint Commons · current · vallejo-catalogue-2026', '5961921f-d446-4b26-bdb7-f3b5358e46e9'),
    ('vallejo', 'game-color', 'Yellow Olive', '72.064', 'acrylic', '#1E4F39', 'Paint Commons · discontinued · arcturus-miniature-paints', '87121b0b-61fc-4dbb-964e-4331c83ca481'),
    ('vallejo', 'game-ink', 'Black', '72.094', 'ink', '#000000', 'Paint Commons · current · vallejo-catalogue-2026', '5c6db94a-cb4b-4876-a8b3-ed7d3f01b0b6'),
    ('vallejo', 'game-wash', 'Black', '73.201', 'wash', '#6B686C', 'Paint Commons · current · vallejo-catalogue-2026', '5f13aa25-f39a-4b32-a817-fb2730b4c69f'),
    ('vallejo', 'game-wash', 'Blue', '73.207', 'wash', '#5494C9', 'Paint Commons · current · vallejo-catalogue-2026', '563dba48-30f1-4411-8375-05bce8a8e18c'),
    ('vallejo', 'game-wash', 'Fleshtone', '73.204', 'wash', '#BD988B', 'Paint Commons · current · vallejo-catalogue-2026', '05b0c422-c431-4af2-8293-74935a9c8316'),
    ('vallejo', 'game-wash', 'Red', '73.206', 'wash', '#CE5B58', 'Paint Commons · current · vallejo-catalogue-2026', '17429a7a-b018-42a0-aae2-624130cf6255'),
    ('vallejo', 'game-wash', 'Sepia', '73.200', 'wash', '#8E795A', 'Paint Commons · current · vallejo-catalogue-2026', 'd4469957-8e6d-4a35-b41e-32397dd79377'),
    ('vallejo', 'game-wash', 'Umber', '73.203', 'wash', '#907F71', 'Paint Commons · current · vallejo-catalogue-2026', '75070632-63b5-480c-b032-4e6626c2fffb'),
    ('vallejo', 'game-wash', 'Violet', '73.209', 'wash', '#9363A2', 'Paint Commons · current · vallejo-catalogue-2026', '84e01cbc-29d2-4696-9eee-31722364d703'),
    ('vallejo', 'game-wash', 'Yellow', '73.208', 'wash', '#F7ED5A', 'Paint Commons · current · vallejo-catalogue-2026', '02ddaf9a-c4b7-4aec-b426-d15fb3f3f480'),
    ('vallejo', 'hobby-paint', 'Alien Purple', '28.025', 'other', '#7161A8', 'Paint Commons · discontinued · arcturus-miniature-paints', '398100dc-754d-4a25-9c6c-3f8bbda7b955'),
    ('vallejo', 'hobby-paint', 'Beasty Brown', '28.019', 'other', '#785841', 'Paint Commons · discontinued · arcturus-miniature-paints', '1c00e27d-7841-46eb-8761-0f5f8864aa1c'),
    ('vallejo', 'hobby-paint', 'Black', '28.012', 'other', '#000000', 'Paint Commons · discontinued · arcturus-miniature-paints', '15be749d-880a-4df7-abc4-10a210f125f6'),
    ('vallejo', 'hobby-paint', 'Bloody Red', '28.023', 'other', '#BF1B33', 'Paint Commons · discontinued · arcturus-miniature-paints', '6d97e001-5982-4c75-a7ef-62ddf2cdf59b'),
    ('vallejo', 'hobby-paint', 'Bone White', '28.013', 'other', '#D4BE99', 'Paint Commons · discontinued · arcturus-miniature-paints', '714de13f-b1ec-46f5-a7f6-9d99bf94c432'),
    ('vallejo', 'hobby-paint', 'Dark Green', '28.026', 'other', '#3C463E', 'Paint Commons · discontinued · arcturus-miniature-paints', '6e732a65-cf4a-449f-89f7-5bb3d37dd4d6'),
    ('vallejo', 'hobby-paint', 'Dead Flesh', '28.022', 'other', '#B6A26F', 'Paint Commons · discontinued · arcturus-miniature-paints', '38c657b0-f71e-40dc-9324-2784513206c6'),
    ('vallejo', 'hobby-paint', 'Desert Yellow', '28.015', 'other', '#9D7D4A', 'Paint Commons · discontinued · arcturus-miniature-paints', 'bac1fdb1-30fb-4075-b0b3-7f58884a29bc'),
    ('vallejo', 'hobby-paint', 'English Uniform', '28.008', 'other', '#755D41', 'Paint Commons · discontinued · arcturus-miniature-paints', '18b7dedf-3c14-4b28-a425-0593c3a093a3'),
    ('vallejo', 'hobby-paint', 'German Field Grey', '28.006', 'other', '#62625A', 'Paint Commons · discontinued · arcturus-miniature-paints', '8f781cb1-3a72-4e48-a647-c8430c7ff74a'),
    ('vallejo', 'hobby-paint', 'Goblin Green', '28.027', 'other', '#6C7445', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a725360d-3d58-42c9-bf5a-e15c4e16264d'),
    ('vallejo', 'hobby-paint', 'Gory Red', '28.029', 'other', '#783C3C', 'Paint Commons · discontinued · arcturus-miniature-paints', '6d84b220-61ad-4e82-a1ea-2f03038d6d67'),
    ('vallejo', 'hobby-paint', 'Grey', '28.011', 'other', '#E7E7E7', 'Paint Commons · discontinued · arcturus-miniature-paints', '2df10980-90c7-4115-ac5b-d1535cd7c7ce'),
    ('vallejo', 'hobby-paint', 'Gunmetal', '28.031', 'other', '#65646A', 'Paint Commons · discontinued · arcturus-miniature-paints', '4fb20f2c-d7c6-4a73-ae07-67d963d11eaa'),
    ('vallejo', 'hobby-paint', 'Leather Brown', '28.014', 'other', '#87643C', 'Paint Commons · discontinued · arcturus-miniature-paints', 'dc16cc9d-56a3-49f2-a159-9ed916d34d26'),
    ('vallejo', 'hobby-paint', 'Magic Blue', '28.030', 'other', '#126DB4', 'Paint Commons · discontinued · arcturus-miniature-paints', '7649b109-7ea4-4403-b2e0-eb5ad56c348e'),
    ('vallejo', 'hobby-paint', 'Pale Flesh', '28.024', 'other', '#ECBDA9', 'Paint Commons · discontinued · arcturus-miniature-paints', '0b60e8b8-697d-49ef-9298-2176fa5cac29'),
    ('vallejo', 'hobby-paint', 'Panzer Grey', '28.002', 'other', '#4B4C50', 'Paint Commons · discontinued · arcturus-miniature-paints', '911cb664-966e-48f5-b196-1b2bc200626f'),
    ('vallejo', 'hobby-paint', 'Panzer Yellow', '28.001', 'other', '#94854E', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f4d2830d-d2f4-4853-a87a-70237a935fdb'),
    ('vallejo', 'hobby-paint', 'Russian Green 4BO', '28.003', 'other', '#575546', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ae5e274a-6ded-4a2a-ad45-7074a115c418'),
    ('vallejo', 'hobby-paint', 'Russian Uniform', '28.007', 'other', '#6B6452', 'Paint Commons · discontinued · arcturus-miniature-paints', '1900a156-f5d1-4752-bd62-02a384aca908'),
    ('vallejo', 'hobby-paint', 'Scarlet Red', '28.016', 'other', '#AA3935', 'Paint Commons · discontinued · arcturus-miniature-paints', '28d7f5dc-7a18-483b-8a53-e99c7c3c0fc6'),
    ('vallejo', 'hobby-paint', 'Sick Green', '28.028', 'other', '#4E7055', 'Paint Commons · discontinued · arcturus-miniature-paints', 'cae86911-4559-4f7c-8ae1-16a04290ccf6'),
    ('vallejo', 'hobby-paint', 'Silver', '28.021', 'other', '#A6AAB3', 'Paint Commons · discontinued · arcturus-miniature-paints', '6e6e9e0e-db10-407c-9dc4-dfcd32482f9d'),
    ('vallejo', 'hobby-paint', 'Sun Yellow', '28.018', 'other', '#F59C00', 'Paint Commons · discontinued · arcturus-miniature-paints', '1e42afab-c40b-43b9-bafe-034bb63eb7a0'),
    ('vallejo', 'hobby-paint', 'UK Bronze Green', '28.004', 'other', '#535554', 'Paint Commons · discontinued · arcturus-miniature-paints', '56eaa748-02b5-4d94-b32a-dbead22ebab4'),
    ('vallejo', 'hobby-paint', 'Ultramarine Blue', '28.017', 'other', '#4C5990', 'Paint Commons · discontinued · arcturus-miniature-paints', '384b3424-263a-4ced-8b75-81a16d36c50d'),
    ('vallejo', 'hobby-paint', 'US Khaki', '28.009', 'other', '#86785E', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fbc987a5-aed2-4b02-8c1f-69a983348ef4'),
    ('vallejo', 'hobby-paint', 'US Olive Drab', '28.005', 'other', '#635C4C', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c4275e75-9ea3-4492-b7f8-0ae1c9909ed5'),
    ('vallejo', 'hobby-paint', 'White', '28.010', 'other', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', '35f1b0d2-0f0f-40c1-88fe-b2e29365433f'),
    ('vallejo', 'hobby-paint', 'Wolf Grey', '28.020', 'other', '#B0C0D0', 'Paint Commons · discontinued · arcturus-miniature-paints', '53a10982-9950-4b69-9fac-e56f7e84ee35'),
    ('vallejo', 'liquid-gold', 'Copper', '70.797', 'other', '#E7CFC5', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b84e5981-ba95-4275-a6ce-beaa53b69a7a'),
    ('vallejo', 'liquid-gold', 'Gold', '70.791', 'other', '#EEE6E3', 'Paint Commons · discontinued · arcturus-miniature-paints', '3ae946b8-d516-4871-9e34-b861850b786c'),
    ('vallejo', 'liquid-gold', 'Green Gold', '70.795', 'other', '#E3D8C4', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ca478a48-659d-4d9d-aa98-4906cd1e2ee9'),
    ('vallejo', 'liquid-gold', 'Old Gold', '70.792', 'other', '#F2ECCA', 'Paint Commons · discontinued · arcturus-miniature-paints', '9d84e25d-75db-40ad-af8e-9e0e04bdaa48'),
    ('vallejo', 'liquid-gold', 'Red Gold', '70.794', 'other', '#F3E2C8', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e91f2292-47a3-4c47-ba8e-a6425b10a205'),
    ('vallejo', 'liquid-gold', 'Rich Gold', '70.793', 'other', '#E9DEC2', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd491581b-6511-41cc-ac5b-2798f6ccea62'),
    ('vallejo', 'liquid-gold', 'Silver', '70.790', 'other', '#F5F6F8', 'Paint Commons · discontinued · arcturus-miniature-paints', '601db392-a8ae-453d-bdea-f06bb534b6d6'),
    ('vallejo', 'liquid-gold', 'White Gold', '70.796', 'other', '#F6F6F6', 'Paint Commons · discontinued · arcturus-miniature-paints', '405db9a3-dc25-4564-8adc-1ac94ab2dbe8'),
    ('vallejo', 'mecha-color', 'Blue', '69.019', 'acrylic', '#1B2247', 'Paint Commons · current · vallejo-catalogue-2026', '0e6f3990-1eed-437b-8876-dbe2607275bc'),
    ('vallejo', 'mecha-color', 'Blue Grey', '69.015', 'acrylic', '#45656F', 'Paint Commons · current · vallejo-catalogue-2026', 'caf3cfa6-1aa4-454c-80eb-55e5385a31b5'),
    ('vallejo', 'mecha-color', 'Brown', '69.034', 'acrylic', '#694A30', 'Paint Commons · current · vallejo-catalogue-2026', 'ef6861df-ad8b-4aa2-8e68-875d925b3d81'),
    ('vallejo', 'mecha-color', 'Chipping Brown', '69.035', 'acrylic', '#2B1E16', 'Paint Commons · current · vallejo-catalogue-2026', '68bc2663-aa53-47d7-bda5-8d52cbde0949'),
    ('vallejo', 'mecha-color', 'Dark Blue', '69.021', 'acrylic', '#20313E', 'Paint Commons · current · vallejo-catalogue-2026', '52a48dca-3d90-4c9c-8a93-fec761dac093'),
    ('vallejo', 'mecha-color', 'Dark Green', '69.030', 'acrylic', '#343424', 'Paint Commons · current · vallejo-catalogue-2026', 'bdaa88e2-d447-43ea-ae41-1efb11cd960c'),
    ('vallejo', 'mecha-color', 'Dark Grey Green', '69.041', 'acrylic', '#33302F', 'Paint Commons · current · vallejo-catalogue-2026', 'adf413de-d8c9-44e4-89a2-dbeef72ed66b'),
    ('vallejo', 'mecha-color', 'Dark Red', '69.011', 'acrylic', '#60131F', 'Paint Commons · current · vallejo-catalogue-2026', '736594cd-0bbc-4291-8547-30914f670ec5'),
    ('vallejo', 'mecha-color', 'Deep Blue', '69.018', 'acrylic', '#005E92', 'Paint Commons · current · vallejo-catalogue-2026', '8ac36462-f045-49b3-a87d-dda7d7196d94'),
    ('vallejo', 'mecha-color', 'Deep Green', '69.029', 'acrylic', '#646C56', 'Paint Commons · current · vallejo-catalogue-2026', '7eef29bb-ff86-4ef0-9382-32a7e67ff452'),
    ('vallejo', 'mecha-color', 'Electric Blue', '69.020', 'acrylic', '#1B245C', 'Paint Commons · current · vallejo-catalogue-2026', '27b7c633-fdcb-41fb-8812-94c2da4a77eb'),
    ('vallejo', 'mecha-color-fluorescent', 'Black', '70.642', 'acrylic', '#010202', 'Paint Commons · current · vallejo-catalogue-2026', 'f164b1a0-1902-44e4-bf45-bf639c016b3b'),
    ('vallejo', 'mecha-color-fluorescent', 'Green Fluorescent', '69.057', 'acrylic', '#27A736', 'Paint Commons · current · vallejo-catalogue-2026', 'b7550206-bc81-422c-801e-463d79578a14'),
    ('vallejo', 'mecha-color-fluorescent', 'Grey', '70.641', 'acrylic', '#C1C1C2', 'Paint Commons · current · vallejo-catalogue-2026', 'a9a83969-bc90-441b-b156-7ef02fe7dc3d'),
    ('vallejo', 'mecha-color-fluorescent', 'Ivory', '70.643', 'acrylic', '#F0EBCA', 'Paint Commons · current · vallejo-catalogue-2026', '2da346d2-5cbe-443b-bbc8-2a9aef7c93f3'),
    ('vallejo', 'mecha-color-fluorescent', 'Magenta Fluorescent', '69.056', 'acrylic', '#E30074', 'Paint Commons · current · vallejo-catalogue-2026', 'b6724f3b-7509-4dca-9e41-317db896dade'),
    ('vallejo', 'mecha-color-fluorescent', 'Orange Fluorescent', '69.055', 'acrylic', '#E7450F', 'Paint Commons · current · vallejo-catalogue-2026', '22745814-2875-4e33-9ec0-d14e5358b41b'),
    ('vallejo', 'mecha-color-fluorescent', 'Sand', '70.644', 'acrylic', '#C0A477', 'Paint Commons · current · vallejo-catalogue-2026', '646852dd-c2a8-4531-ac42-c4e38d0e9271'),
    ('vallejo', 'mecha-color-fluorescent', 'White', '70.640', 'acrylic', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', 'e5987f93-fd34-4f49-896f-07795ec3fd55'),
    ('vallejo', 'mecha-color-fluorescent', 'Yellow Fluorescent', '69.054', 'acrylic', '#DFDD12', 'Paint Commons · current · vallejo-catalogue-2026', '72c55150-9570-4bf8-b8ee-73150c8abac4'),
    ('vallejo', 'mecha-color', 'Green', '69.026', 'acrylic', '#76816A', 'Paint Commons · current · vallejo-catalogue-2026', '2a331498-8c62-44a2-82a2-ee9bfef7bc6f'),
    ('vallejo', 'mecha-color', 'Green Blue', '69.027', 'acrylic', '#608662', 'Paint Commons · current · vallejo-catalogue-2026', 'd16ccb52-608a-4545-9678-096210ec158b'),
    ('vallejo', 'mecha-color', 'Grey', '69.037', 'acrylic', '#5B6660', 'Paint Commons · current · vallejo-catalogue-2026', '15cee387-11fd-4f80-bc71-9cb5f7cddd95'),
    ('vallejo', 'mecha-color', 'Grey Green', '69.014', 'acrylic', '#465758', 'Paint Commons · current · vallejo-catalogue-2026', 'f3151848-9daa-4bfd-b54f-310fe93a4984'),
    ('vallejo', 'mecha-color', 'Grey Sand', '69.031', 'acrylic', '#8F8371', 'Paint Commons · current · vallejo-catalogue-2026', 'f676e3c9-929b-4019-86ef-f39ba5c55432')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'mecha-color', 'Grey Z', '69.039', 'acrylic', '#50524D', 'Paint Commons · current · vallejo-catalogue-2026', '9db82675-7155-420e-9801-5fd7f1a9857c'),
    ('vallejo', 'mecha-color', 'Light Blue', '69.016', 'acrylic', '#435E79', 'Paint Commons · current · vallejo-catalogue-2026', 'fc845510-d92e-43c8-9d5f-e6372dc9e019'),
    ('vallejo', 'mecha-color', 'Light Flesh', '69.005', 'acrylic', '#FBC990', 'Paint Commons · current · vallejo-catalogue-2026', '3feb7502-131a-457c-aa09-1df7d6e8d535'),
    ('vallejo', 'mecha-color', 'Light Green', '69.025', 'acrylic', '#B7B7A6', 'Paint Commons · current · vallejo-catalogue-2026', '54c8b0f0-d6dd-4e7d-bf81-38bd84e1c8d2'),
    ('vallejo', 'mecha-color', 'Light Grey', '69.036', 'acrylic', '#77817E', 'Paint Commons · current · vallejo-catalogue-2026', '5b640b75-a5ca-4a82-81d1-daad64f8aa9f'),
    ('vallejo', 'mecha-color', 'Magenta', '69.010', 'acrylic', '#8A295E', 'Paint Commons · current · vallejo-catalogue-2026', '01831c34-65d8-41f7-8048-db08a6a613bc'),
    ('vallejo', 'mecha-color', 'Medium Grey', '69.038', 'acrylic', '#5A5B5A', 'Paint Commons · current · vallejo-catalogue-2026', '0504093d-13ed-48cf-8fc1-373261b0a48c'),
    ('vallejo', 'mecha-color-metallic', 'Bronze', '69.062', 'metallic', '#AA915C', 'Paint Commons · current · vallejo-catalogue-2026', 'cf78644a-0c12-4920-997e-d5c13db40328'),
    ('vallejo', 'mecha-color-metallic', 'Copper', '69.061', 'metallic', '#B78464', 'Paint Commons · current · vallejo-catalogue-2026', 'bf0ed842-72d4-4d40-81f1-cfb408ae507c'),
    ('vallejo', 'mecha-color-metallic', 'Dark Steel', '69.065', 'metallic', '#8D8B8B', 'Paint Commons · current · vallejo-catalogue-2026', 'acd53666-917d-4fb8-904b-e0759ae23fb8'),
    ('vallejo', 'mecha-color-metallic', 'Gold', '69.059', 'metallic', '#D3B164', 'Paint Commons · current · vallejo-catalogue-2026', 'e456abf7-334a-4413-b9b1-c1a9a70050b0'),
    ('vallejo', 'mecha-color-metallic', 'Gunmetal', '69.058', 'metallic', '#787876', 'Paint Commons · current · vallejo-catalogue-2026', '558761c7-1db6-4841-9021-d367b711b095'),
    ('vallejo', 'mecha-color-metallic', 'Light Steel', '69.064', 'metallic', '#C1C2C5', 'Paint Commons · current · vallejo-catalogue-2026', 'ccd43f73-934f-45f8-9ed2-0a9e3ae77484'),
    ('vallejo', 'mecha-color-metallic', 'Metallic Blue', '69.067', 'metallic', '#667187', 'Paint Commons · current · vallejo-catalogue-2026', 'cdeb279f-5f98-40ff-a374-84654c4044ba'),
    ('vallejo', 'mecha-color-metallic', 'Metallic Green', '69.068', 'metallic', '#6FB090', 'Paint Commons · current · vallejo-catalogue-2026', '3636ce70-0b47-40a6-bb55-fdb9b03b2faf'),
    ('vallejo', 'mecha-color-metallic', 'Metallic Red', '69.066', 'metallic', '#CB7B74', 'Paint Commons · current · vallejo-catalogue-2026', 'b715b235-dfc0-491d-aab6-5c417c2e2c3e'),
    ('vallejo', 'mecha-color-metallic', 'Old Gold', '69.060', 'metallic', '#BBA472', 'Paint Commons · current · vallejo-catalogue-2026', '0ceeb9e1-d884-492e-84f3-c284460b4a6d'),
    ('vallejo', 'mecha-color-metallic', 'Steel', '69.063', 'metallic', '#A29D99', 'Paint Commons · current · vallejo-catalogue-2026', 'aa18d582-fd85-4689-98c5-8b4862562906'),
    ('vallejo', 'mecha-color', 'Off-White', '69.003', 'acrylic', '#EAE3C9', 'Paint Commons · current · vallejo-catalogue-2026', '5717922f-27e5-40f0-8e2d-4528eeca9a9e'),
    ('vallejo', 'mecha-color', 'Olive Green', '69.028', 'acrylic', '#4F613B', 'Paint Commons · current · vallejo-catalogue-2026', 'f09324f6-10ec-4233-9e3a-1ada041aad44'),
    ('vallejo', 'mecha-color', 'Orange', '69.007', 'acrylic', '#E84B19', 'Paint Commons · current · vallejo-catalogue-2026', '506109aa-9e31-44e5-8b9c-4145ee24ce14'),
    ('vallejo', 'mecha-color', 'Phantom Grey', '69.040', 'acrylic', '#212C2E', 'Paint Commons · current · vallejo-catalogue-2026', '06999b7c-5090-4fe8-ab70-5c282ba9fd2e'),
    ('vallejo', 'mecha-color', 'Pink', '69.006', 'acrylic', '#D4735E', 'Paint Commons · current · vallejo-catalogue-2026', 'd460db69-4767-44ad-920d-8866b1f37543'),
    ('vallejo', 'mecha-color', 'Pure Black', '69.042', 'acrylic', '#000000', 'Paint Commons · current · vallejo-catalogue-2026', '02273ead-b6ae-41c1-ad8e-d87db168817d'),
    ('vallejo', 'mecha-color', 'Pure White', '69.001', 'acrylic', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', 'eecf95bf-4c4c-462e-9f19-a6f54b7692fc'),
    ('vallejo', 'mecha-color', 'Purple', '69.012', 'acrylic', '#8F6AA4', 'Paint Commons · current · vallejo-catalogue-2026', '0eb70883-bcec-4d2a-a3a5-ee28b0d347f2'),
    ('vallejo', 'mecha-color', 'Red', '69.008', 'acrylic', '#A81F1B', 'Paint Commons · current · vallejo-catalogue-2026', '0cd01215-f39a-4c73-b45d-a09eed526ccb'),
    ('vallejo', 'mecha-color', 'Sand Yellow', '69.033', 'acrylic', '#F4BE57', 'Paint Commons · current · vallejo-catalogue-2026', '9ff9eec8-52cd-4ea0-88e5-3df4cfd8ade6'),
    ('vallejo', 'mecha-color', 'Sky Blue', '69.017', 'acrylic', '#07ABCE', 'Paint Commons · current · vallejo-catalogue-2026', 'd290bc58-04c2-448f-ae63-0db6b4533b1e'),
    ('vallejo', 'mecha-color', 'Stone Grey', '69.024', 'acrylic', '#768B88', 'Paint Commons · current · vallejo-catalogue-2026', 'a33fa93c-c2a5-4f36-96b8-04b1776fd39d'),
    ('vallejo', 'mecha-color', 'SZ Red', '69.009', 'acrylic', '#912321', 'Paint Commons · current · vallejo-catalogue-2026', 'd7ecf4b9-5694-4184-a6ff-2890e463deaa'),
    ('vallejo', 'mecha-color', 'Titan Blue', '69.013', 'acrylic', '#121D2C', 'Paint Commons · current · vallejo-catalogue-2026', '52fbc84b-2fb8-4451-8ecd-bb093f854266'),
    ('vallejo', 'mecha-color', 'Titan Dark Blue', '69.022', 'acrylic', '#121C1B', 'Paint Commons · current · vallejo-catalogue-2026', '8c133ebd-ac9b-41e3-822b-c9d321bedee3'),
    ('vallejo', 'mecha-color', 'Turquoise', '69.023', 'acrylic', '#00767B', 'Paint Commons · current · vallejo-catalogue-2026', '7e4fd3e8-eb9a-4f64-bb31-84e1f351c8d8'),
    ('vallejo', 'mecha-color-weathering', 'Airbrush Thinner', '71.261', 'wash', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', '5774fc8c-3edb-4164-9e37-7f0e5e300cdd'),
    ('vallejo', 'mecha-color-weathering', 'Black Wash', '69.518', 'wash', '#000000', 'Paint Commons · current · vallejo-catalogue-2026', '3cc76130-f43c-4041-a53f-45647a29a7df'),
    ('vallejo', 'mecha-color-weathering', 'Brown Eng. Soot (Matt)', '69.818', 'wash', '#60351C', 'Paint Commons · current · vallejo-catalogue-2026', '533d12fa-e801-47d6-8936-82a91eea9b3c'),
    ('vallejo', 'mecha-color-weathering', 'Chipping Medium', '73.214', 'wash', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', '4afdea2b-0818-44fe-93a8-00e7238c4589'),
    ('vallejo', 'mecha-color-weathering', 'Dark Rust Wash', '69.507', 'wash', '#E1570A', 'Paint Commons · current · vallejo-catalogue-2026', '87e13baf-52e7-4d09-b1a6-83f6093ecc86'),
    ('vallejo', 'mecha-color-weathering', 'Decal Softener', '73.212', 'wash', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', 'de9532f1-0580-4a71-a424-2913f7df051e'),
    ('vallejo', 'mecha-color-weathering', 'Desert Dust Wash', '69.522', 'wash', '#D8BC7F', 'Paint Commons · current · vallejo-catalogue-2026', 'a2c769cc-1fbe-4e50-b3cc-9fde8d95f752'),
    ('vallejo', 'mecha-color-weathering', 'Flow Improver', '71.262', 'wash', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', '333fe040-088e-48b6-9368-6b5a4576fa20'),
    ('vallejo', 'mecha-color-weathering', 'Fuel Stains (Gloss)', '69.814', 'wash', '#9F6214', 'Paint Commons · current · vallejo-catalogue-2026', '8b421e48-f39c-4de6-931b-e69bcbb43dbf'),
    ('vallejo', 'mecha-color-weathering', 'Light Grey Wash', '69.515', 'wash', '#C8C7C5', 'Paint Commons · current · vallejo-catalogue-2026', '593c08b9-afa6-4368-90f6-d319ef09cf48'),
    ('vallejo', 'mecha-color-weathering', 'Light Rust Wash', '69.505', 'wash', '#EB7717', 'Paint Commons · current · vallejo-catalogue-2026', 'af4c4626-68ec-4d50-8f38-9215909134ad'),
    ('vallejo', 'mecha-color-weathering', 'Mecha Gloss Varnish', '69.701', 'wash', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', 'c2438aea-c37a-45ad-bef8-3048ec63a629'),
    ('vallejo', 'mecha-color-weathering', 'Mecha Matt Varnish', '69.702', 'wash', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', '405f6c05-35dd-4479-866e-09e077fe5669'),
    ('vallejo', 'mecha-color-weathering', 'Mecha Satin Varnish', '69.703', 'wash', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', '45e9e191-41b6-4a8b-9300-f1e6598dde46'),
    ('vallejo', 'mecha-color-weathering', 'Oil Stains (Gloss)', '69.813', 'wash', '#745418', 'Paint Commons · current · vallejo-catalogue-2026', 'd52c8554-90e2-4710-b8b2-9fff744126ff'),
    ('vallejo', 'mecha-color-weathering', 'Oiled Earth Wash', '69.521', 'wash', '#6C5A4E', 'Paint Commons · current · vallejo-catalogue-2026', '58572b1b-947a-4b94-936c-f49e1b9f41cd'),
    ('vallejo', 'mecha-color-weathering', 'Petrol Spills (Gloss)', '69.817', 'wash', '#1A1C1F', 'Paint Commons · current · vallejo-catalogue-2026', 'ed04e0d0-6ede-4028-bc27-1ceac71739b6'),
    ('vallejo', 'mecha-color-weathering', 'Rust Texture (Matt)', '69.821', 'wash', '#693328', 'Paint Commons · current · vallejo-catalogue-2026', '26a69f9a-44ed-4faf-a0eb-55bbebfdc99d'),
    ('vallejo', 'mecha-color', 'White Grey', '69.002', 'acrylic', '#BCB9A8', 'Paint Commons · current · vallejo-catalogue-2026', '88bb2699-827e-4fc1-80f7-db4633a72d6b'),
    ('vallejo', 'mecha-color', 'Yellow', '69.004', 'acrylic', '#E59700', 'Paint Commons · current · vallejo-catalogue-2026', 'f778261f-6ceb-45b6-964c-98952e5aec3b'),
    ('vallejo', 'mecha-color', 'Yellow Ochre', '69.032', 'acrylic', '#AE7020', 'Paint Commons · current · vallejo-catalogue-2026', '232de804-5dd1-4153-a6db-ee6769b75e72'),
    ('vallejo', 'metal-color', 'Aluminium', '77.701', 'metallic', '#8B8B91', 'Paint Commons · current · vallejo-catalogue-2026', '043125d9-ffd1-4dbb-bbc5-4b0fac227eec'),
    ('vallejo', 'metal-color', 'Burnt Iron', '77.721', 'metallic', '#342F2E', 'Paint Commons · current · vallejo-catalogue-2026', 'b66b6d61-cae9-404b-9a0c-d410953a2d58'),
    ('vallejo', 'metal-color', 'Chrome', '77.707', 'metallic', '#8D8B8B', 'Paint Commons · current · vallejo-catalogue-2026', 'd590e8d3-1f3f-4e3e-9ca6-d258e6258bb7'),
    ('vallejo', 'metal-color', 'Copper', '77.710', 'metallic', '#7B5745', 'Paint Commons · current · vallejo-catalogue-2026', '4551694d-38ac-4ba7-b95f-af75d8b0f0f2'),
    ('vallejo', 'metal-color', 'Dark Aluminium', '77.703', 'metallic', '#666467', 'Paint Commons · current · vallejo-catalogue-2026', '33cc0bb4-a2c0-4e0a-b998-29d2cbd3eea6'),
    ('vallejo', 'metal-color', 'Dull Aluminium', '77.717', 'metallic', '#9F9FA6', 'Paint Commons · current · vallejo-catalogue-2026', '127d8ace-b703-4cbf-8ea1-9c4219a69759'),
    ('vallejo', 'metal-color', 'Duraluminium', '77.702', 'metallic', '#7B7981', 'Paint Commons · current · vallejo-catalogue-2026', '3bf95794-53e9-4a01-a1b2-381328cf0b04'),
    ('vallejo', 'metal-color', 'Exhaust Manifold', '77.723', 'metallic', '#2B2821', 'Paint Commons · current · vallejo-catalogue-2026', '72604f77-4d43-4b65-bf71-fb8972d92e08'),
    ('vallejo', 'metal-color', 'Gloss Black Primer', '77.660', 'metallic', '#1B160A', 'Paint Commons · current · vallejo-catalogue-2026', 'a52d0741-e15a-456e-9843-e1c8992f633d'),
    ('vallejo', 'metal-color', 'Gloss Metal Varnish', '77.657', 'metallic', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', '1c696cc5-7fbe-4ffc-9a1a-a4707c39e2e3'),
    ('vallejo', 'metal-color', 'Gold', '77.725', 'metallic', '#957742', 'Paint Commons · current · vallejo-catalogue-2026', '135b0c5b-c2dc-4601-acf5-629a039b2984'),
    ('vallejo', 'metal-color', 'Gunmetal Grey', '77.720', 'metallic', '#272725', 'Paint Commons · current · vallejo-catalogue-2026', '9d5d1c68-7f46-4c55-b7d9-6eee22c40eaa'),
    ('vallejo', 'metal-color', 'Jet Exhaust', '77.713', 'metallic', '#1E1B17', 'Paint Commons · current · vallejo-catalogue-2026', 'b0bbf355-92dc-44ba-973e-98593bf73e16'),
    ('vallejo', 'metal-color', 'Magnesium', '77.711', 'metallic', '#494849', 'Paint Commons · current · vallejo-catalogue-2026', '3e75c0fd-999c-453e-a3a6-9c35299ddbe8'),
    ('vallejo', 'metal-color', 'Pale Burnt Metal', '77.704', 'metallic', '#8C8D8E', 'Paint Commons · current · vallejo-catalogue-2026', 'cb565353-64c0-4256-ae47-e98c977ae969'),
    ('vallejo', 'metal-color', 'Semi Matt Aluminium', '77.716', 'metallic', '#A5A8B0', 'Paint Commons · current · vallejo-catalogue-2026', '0099eafd-96af-45bb-9590-fe4aed29d3bf'),
    ('vallejo', 'metal-color', 'Silver', '77.724', 'metallic', '#78777E', 'Paint Commons · current · vallejo-catalogue-2026', 'e669969f-b981-40d4-ad6d-60e8101e6a3e'),
    ('vallejo', 'metal-color', 'Steel', '77.712', 'metallic', '#2D302D', 'Paint Commons · current · vallejo-catalogue-2026', 'a0d65055-55cd-4b51-82c4-0793505b3816'),
    ('vallejo', 'metal-color', 'White Aluminium', '77.706', 'metallic', '#989DA7', 'Paint Commons · current · vallejo-catalogue-2026', '0d93d627-733e-40ac-baf8-d2d90cd3975b'),
    ('vallejo', 'model-air', '3B Russian Green', '71.281', 'acrylic', '#484845', 'Paint Commons · current · vallejo-catalogue-2026', '7976a3d8-48d3-4161-9487-de9f2709dfe6'),
    ('vallejo', 'model-air', '6K Russian Brown', '71.282', 'acrylic', '#4C4541', 'Paint Commons · current · vallejo-catalogue-2026', '5cd2c35c-25c1-493c-91b3-e457f3dc7112'),
    ('vallejo', 'model-air', '7K Russian Tan', '71.283', 'acrylic', '#7B715C', 'Paint Commons · current · vallejo-catalogue-2026', '01062d34-4acb-4e30-aefe-f4d8e7f9b8fc'),
    ('vallejo', 'model-air', 'A-14 Steel Grey', '71.336', 'acrylic', '#68706E', 'Paint Commons · current · vallejo-catalogue-2026', 'd1782ce9-9322-484d-981f-326707525f5a'),
    ('vallejo', 'model-air', 'A-24M Cam. Green', '71.303', 'acrylic', '#595947', 'Paint Commons · current · vallejo-catalogue-2026', '88ead241-1731-46dc-bc61-1090519a06f7'),
    ('vallejo', 'model-air', 'A-28M Greyish Blue', '71.319', 'acrylic', '#709F98', 'Paint Commons · current · vallejo-catalogue-2026', 'e1eea63d-e36e-4a71-aaa2-dedbc58c8826')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'model-air', 'Aged White', '71.132', 'acrylic', '#E4D2B1', 'Paint Commons · current · vallejo-catalogue-2026', '2cd90e59-66e1-43d1-ab94-84afc6a20002'),
    ('vallejo', 'model-air', 'Aggressor Gray', '71.274', 'acrylic', '#7B7D82', 'Paint Commons · current · vallejo-catalogue-2026', '70cb29d6-2da7-4713-a383-191851d08f3f'),
    ('vallejo', 'model-air', 'AII SV. Gol Light Blue', '71.317', 'acrylic', '#79C6DA', 'Paint Commons · current · vallejo-catalogue-2026', '0c80a577-a8ab-43c2-94c4-7703b94d365c'),
    ('vallejo', 'model-air', 'Aluminium (Metallic)', '71.062', 'metallic', '#C5C5CD', 'Paint Commons · current · vallejo-catalogue-2026', '8cf4b517-cfec-4a61-b567-f25528bf1cf4'),
    ('vallejo', 'model-air', 'AMT-1 Light Grey. Brown', '71.320', 'acrylic', '#958A7D', 'Paint Commons · current · vallejo-catalogue-2026', '12e17c4e-458d-4661-b1bb-9485cdb9059b'),
    ('vallejo', 'model-air', 'AMT-11 Blue Grey', '71.304', 'acrylic', '#5C5F67', 'Paint Commons · current · vallejo-catalogue-2026', '4d5a53e3-4c2e-43d9-bbc6-0e80cfe61c08'),
    ('vallejo', 'model-air', 'AMT-12 Dark Grey', '71.308', 'acrylic', '#464950', 'Paint Commons · current · vallejo-catalogue-2026', 'bb7867f7-15cc-426d-9303-105963a82938'),
    ('vallejo', 'model-air', 'AMT-4 Cam. Green', '71.301', 'acrylic', '#675F41', 'Paint Commons · current · vallejo-catalogue-2026', 'bd5f7783-09a5-4b75-9ecf-560cbbb44f5c'),
    ('vallejo', 'model-air', 'AMT-7 Greyish Blue', '71.318', 'acrylic', '#618B9C', 'Paint Commons · current · vallejo-catalogue-2026', 'e6a560cb-d16f-4d4e-afa1-61bf0046b066'),
    ('vallejo', 'model-air', 'Anthracite Grey', '71.052', 'acrylic', '#505254', 'Paint Commons · current · vallejo-catalogue-2026', '6a57489c-143a-469e-b5ed-a52daad39a9b'),
    ('vallejo', 'model-air', 'Arctic Blue (Metallic)', '71.071', 'metallic', '#706C7B', 'Paint Commons · current · vallejo-catalogue-2026', '1b2e78a1-3332-459a-80f3-943db7010f14'),
    ('vallejo', 'model-air', 'Armour Brown', '71.041', 'acrylic', '#443B38', 'Paint Commons · current · vallejo-catalogue-2026', 'c8ab2d85-20ef-48ee-9a8d-0bad37288713'),
    ('vallejo', 'model-air', 'Beige', '71.074', 'acrylic', '#E6C47F', 'Paint Commons · current · vallejo-catalogue-2026', '07a6bae8-7cac-439d-b2e9-f706adbf50dc'),
    ('vallejo', 'model-air', 'Black', '71.057', 'acrylic', '#000000', 'Paint Commons · current · manual-override', 'e4d48535-061b-41e8-88b0-5387c6bf2caa'),
    ('vallejo', 'model-air', 'Black (Metallic)', '71.073', 'metallic', '#918B95', 'Paint Commons · current · vallejo-catalogue-2026', '8e1fc5d6-4dfc-4e7f-846b-1fd9d3928291'),
    ('vallejo', 'model-air', 'Black Green', '71.018', 'acrylic', '#484E50', 'Paint Commons · current · vallejo-catalogue-2026', '025ab621-9a2b-43b4-8fe9-d612d7834701'),
    ('vallejo', 'model-air', 'Black Green RLM70', '71.021', 'acrylic', '#444B47', 'Paint Commons · current · vallejo-catalogue-2026', '72883a38-217e-40f6-aaae-feb8d5e58c56'),
    ('vallejo', 'model-air', 'Black Grey RLM66', '71.055', 'acrylic', '#505556', 'Paint Commons · current · vallejo-catalogue-2026', '6fbecb38-8693-4088-a73b-02baa5d81dcb'),
    ('vallejo', 'model-air', 'Blue', '71.004', 'acrylic', '#344167', 'Paint Commons · current · vallejo-catalogue-2026', '3a6570ff-d87c-48a3-99c1-0cb97332afdf'),
    ('vallejo', 'model-air', 'Blue Grey', '71.115', 'acrylic', '#484B53', 'Paint Commons · current · vallejo-catalogue-2026', 'da09f642-cb97-45eb-a5a3-baf210a20b94'),
    ('vallejo', 'model-air', 'Bright Brass (Metal.)', '71.067', 'metallic', '#BDAF8D', 'Paint Commons · current · vallejo-catalogue-2026', '353bc752-b33d-46ac-9eb9-e78fb8b8d0a3'),
    ('vallejo', 'model-air', 'Bronze Green', '71.250', 'acrylic', '#57584C', 'Paint Commons · current · vallejo-catalogue-2026', '97704622-1223-4aab-80a9-16f784d1b0d7'),
    ('vallejo', 'model-air', 'Brown Green', '71.030', 'acrylic', '#916F49', 'Paint Commons · current · vallejo-catalogue-2026', '43420f4c-b600-423b-9098-396188e20db1'),
    ('vallejo', 'model-air', 'Brown Grey', '71.248', 'acrylic', '#676259', 'Paint Commons · current · vallejo-catalogue-2026', '21fc1f80-b6d4-4a59-8575-3bfa7a1278b1'),
    ('vallejo', 'model-air', 'Brown RLM26', '71.105', 'acrylic', '#874237', 'Paint Commons · current · vallejo-catalogue-2026', 'a487ef58-b34f-4f96-b55d-5349b595a18a'),
    ('vallejo', 'model-air', 'Brown Violet RLM81', '71.264', 'acrylic', '#675C4C', 'Paint Commons · current · vallejo-catalogue-2026', '958d5b74-90bb-461b-b864-165e639d8a8f'),
    ('vallejo', 'model-air', 'BS Dark Earth', '71.323', 'acrylic', '#705C43', 'Paint Commons · current · vallejo-catalogue-2026', '709d3d36-65e2-477b-ab91-4ae251acf122'),
    ('vallejo', 'model-air', 'BS Dark Green', '71.324', 'acrylic', '#474735', 'Paint Commons · current · vallejo-catalogue-2026', 'daf295d8-0789-4f7e-9863-84bf098e0d7d'),
    ('vallejo', 'model-air', 'BS Medium Sea Grey', '71.307', 'acrylic', '#838A8C', 'Paint Commons · current · vallejo-catalogue-2026', 'f483e79a-d0f7-4b45-89cc-ac631333f70a'),
    ('vallejo', 'model-air', 'Burnt Umber', '71.040', 'acrylic', '#3F322B', 'Paint Commons · current · vallejo-catalogue-2026', '06ecef5e-0523-4537-a01c-ae8d271140d0'),
    ('vallejo', 'model-air', 'Cam. Medium Brown', '71.038', 'acrylic', '#625041', 'Paint Commons · current · vallejo-catalogue-2026', 'ec274b99-031b-4366-9805-1a3f4759be6b'),
    ('vallejo', 'model-air', 'Camouf. Dark Green', '71.019', 'acrylic', '#4E504A', 'Paint Commons · current · vallejo-catalogue-2026', '1f1a70e9-2f29-44d3-85fd-77c798e35cc5'),
    ('vallejo', 'model-air', 'Camouf. Grey Green', '71.116', 'acrylic', '#7D6B4F', 'Paint Commons · current · vallejo-catalogue-2026', 'ac7d503d-2647-462f-a68d-d0e5b0b447ad'),
    ('vallejo', 'model-air', 'Camouf. Pale Brown', '71.035', 'acrylic', '#6F5847', 'Paint Commons · current · vallejo-catalogue-2026', 'b151e59c-e247-4179-bda3-45efe0a6d785'),
    ('vallejo', 'model-air', 'Camouﬂ age Brown', '71.117', 'acrylic', '#AF8F6F', 'Paint Commons · current · vallejo-catalogue-2026', 'b5c23c35-1426-4e19-b341-a6781d0c5151'),
    ('vallejo', 'model-air', 'Camouﬂ age Gray', '71.280', 'acrylic', '#6C6C6B', 'Paint Commons · current · vallejo-catalogue-2026', '56fa3126-0013-48c9-a0f9-62e270d3942c'),
    ('vallejo', 'model-air', 'Camouﬂ age Grey', '71.118', 'acrylic', '#877559', 'Paint Commons · current · vallejo-catalogue-2026', '2870660c-4991-46cf-a9c5-1c56aa078fa8'),
    ('vallejo', 'model-air', 'Cement Grey', '71.045', 'acrylic', '#909482', 'Paint Commons · current · vallejo-catalogue-2026', 'df048a8d-f7cf-4485-80d0-19591195410e'),
    ('vallejo', 'model-air', 'Chrome (Metallic)', '71.064', 'metallic', '#C3C1CB', 'Paint Commons · current · vallejo-catalogue-2026', '73f6c127-5956-424c-aea3-0f260c7a5e89'),
    ('vallejo', 'model-air', 'Cockpit Emer. G.“Faded”', '71.331', 'acrylic', '#449785', 'Paint Commons · current · vallejo-catalogue-2026', '9772c24c-4ad0-41d5-ab25-179cb31161a8'),
    ('vallejo', 'model-air', 'Concrete', '71.131', 'acrylic', '#786F64', 'Paint Commons · current · vallejo-catalogue-2026', '54614d39-7aac-4ff6-8ad3-1ec9ccdda81b'),
    ('vallejo', 'model-air', 'Copper (Metallic)', '71.068', 'metallic', '#AC8777', 'Paint Commons · current · vallejo-catalogue-2026', '6a6abd9d-d3fb-4616-8d9d-04705be78793'),
    ('vallejo', 'model-air', 'Dark Blue', '71.266', 'acrylic', '#364962', 'Paint Commons · current · vallejo-catalogue-2026', '33043d30-a37c-4fbb-89f4-5ac858eacfb5'),
    ('vallejo', 'model-air', 'Dark Brown RLM61', '71.042', 'acrylic', '#4A3F39', 'Paint Commons · current · vallejo-catalogue-2026', 'a0f52901-d5ad-4fff-9b59-53f525ddf7b6'),
    ('vallejo', 'model-air', 'Dark Earth', '71.029', 'acrylic', '#615544', 'Paint Commons · current · vallejo-catalogue-2026', 'e068a700-3847-471b-bd9c-b7126d371170'),
    ('vallejo', 'model-air', 'Dark Ghost Gray', '71.120', 'acrylic', '#8B969E', 'Paint Commons · current · vallejo-catalogue-2026', '212effe0-fa0c-4759-8d38-577376745bba'),
    ('vallejo', 'model-air', 'Dark Gray', '71.110', 'acrylic', '#56595D', 'Paint Commons · current · vallejo-catalogue-2026', '7b4701cb-c584-4bc4-9627-66dc014cf66b'),
    ('vallejo', 'model-air', 'Dark Green', '71.012', 'acrylic', '#575642', 'Paint Commons · current · vallejo-catalogue-2026', '070c5593-2bd9-452c-972e-253e456474ca'),
    ('vallejo', 'model-air', 'Dark Green RLM71', '71.015', 'acrylic', '#50492F', 'Paint Commons · current · vallejo-catalogue-2026', 'aa0bda3b-20e6-423d-aa38-022a5f71e0d7'),
    ('vallejo', 'model-air', 'Dark Green RLM83', '71.011', 'acrylic', '#515046', 'Paint Commons · current · vallejo-catalogue-2026', '9cb60a32-a682-4b0a-88c6-adc0b4ebec2e'),
    ('vallejo', 'model-air', 'Dark Grey Blue', '71.054', 'acrylic', '#4B4D55', 'Paint Commons · current · vallejo-catalogue-2026', 'adb3c12d-b707-4afe-b926-03e038cfda04'),
    ('vallejo', 'model-air', 'Dark Grey RLM42', '71.123', 'acrylic', '#545457', 'Paint Commons · current · vallejo-catalogue-2026', '7a401fef-3b94-4c1b-8dfa-6d89da89ab98'),
    ('vallejo', 'model-air', 'Dark Gull Gray', '71.277', 'acrylic', '#828282', 'Paint Commons · current · vallejo-catalogue-2026', 'dfa8da94-3a35-4792-9dd0-002c52a4e166'),
    ('vallejo', 'model-air', 'Dark Mediterr. Blue', '71.313', 'acrylic', '#29384F', 'Paint Commons · current · vallejo-catalogue-2026', '2affdf01-66fa-4992-b434-6fba352e1551'),
    ('vallejo', 'model-air', 'Dark Sea Gray', '71.053', 'acrylic', '#51565B', 'Paint Commons · current · vallejo-catalogue-2026', '97e30ad8-1061-4109-b901-bc2985879b4c'),
    ('vallejo', 'model-air', 'Dark Slate Grey', '71.309', 'acrylic', '#575642', 'Paint Commons · current · vallejo-catalogue-2026', 'fc6fbd5a-edce-4e4b-8052-1e07ac9b375a'),
    ('vallejo', 'model-air', 'Dark Yellow', '71.025', 'acrylic', '#967A48', 'Paint Commons · current · vallejo-catalogue-2026', 'a25774e7-ca95-4d8e-a75e-775ba90a54f4'),
    ('vallejo', 'model-air', 'Deep Sky', '71.090', 'acrylic', '#263955', 'Paint Commons · current · vallejo-catalogue-2026', '5b9e78ee-6f29-484d-8223-d10f75eb69ec'),
    ('vallejo', 'model-air', 'Dirt', '71.133', 'acrylic', '#7B6241', 'Paint Commons · current · vallejo-catalogue-2026', '4bbd6a3c-2491-4032-b596-2b56843b5c3f'),
    ('vallejo', 'model-air', 'Eau de Nil “D.E.Green”', '71.009', 'acrylic', '#AAB980', 'Paint Commons · current · vallejo-catalogue-2026', 'faf7c0f3-89dd-41c7-925f-39b3e6bae958'),
    ('vallejo', 'model-air', 'Engine Gray', '71.048', 'acrylic', '#535B66', 'Paint Commons · current · vallejo-catalogue-2026', 'b8525857-755e-4e3e-8c98-fc2f52911761'),
    ('vallejo', 'model-air', 'Faded P.R.U. Blue', '71.109', 'acrylic', '#546E77', 'Paint Commons · current · vallejo-catalogue-2026', '8a756951-c431-4b67-b651-3deba1b5882f'),
    ('vallejo', 'model-air', 'Ferrari Red', '71.085', 'acrylic', '#AE362B', 'Paint Commons · current · vallejo-catalogue-2026', 'ac258962-0cc4-4201-a192-4b5283438dec'),
    ('vallejo', 'model-air', 'Fire Red', '71.084', 'acrylic', '#863E30', 'Paint Commons · current · vallejo-catalogue-2026', '17034d92-a445-4ca2-ba8f-41c1a5ed5196'),
    ('vallejo', 'model-air', 'Flanker Blue', '71.337', 'acrylic', '#8FAEB7', 'Paint Commons · current · vallejo-catalogue-2026', '56401854-98ae-4319-b329-d1058f3607df'),
    ('vallejo', 'model-air', 'Flanker Light Blue', '71.334', 'acrylic', '#B0C8C3', 'Paint Commons · current · vallejo-catalogue-2026', '136fc889-4a5f-4486-969c-8eed8ff5f10e'),
    ('vallejo', 'model-air', 'Flanker Light Gray', '71.335', 'acrylic', '#9AA6A0', 'Paint Commons · current · vallejo-catalogue-2026', '58d4cdfb-061e-4ba8-818e-89ba689351b0'),
    ('vallejo', 'model-air', 'Fluorescent Red', '71.082', 'acrylic', '#EB5F4D', 'Paint Commons · current · vallejo-catalogue-2026', '73be1085-30f4-413d-91bb-3a7bd790ec12'),
    ('vallejo', 'model-air', 'French Blue', '71.088', 'acrylic', '#2A446F', 'Paint Commons · current · vallejo-catalogue-2026', '5933e07d-1c20-4c81-8ccc-b12b30d7b671'),
    ('vallejo', 'model-air', 'German Grey', '71.268', 'acrylic', '#484A44', 'Paint Commons · current · vallejo-catalogue-2026', '85cbead1-5b46-4a88-9678-bd85f1100de0'),
    ('vallejo', 'model-air', 'German Red Brown', '71.271', 'acrylic', '#674239', 'Paint Commons · current · vallejo-catalogue-2026', 'c61fcc24-b2eb-4ade-ab22-1a57c36eb684'),
    ('vallejo', 'model-air', 'German Yellow Brown', '71.272', 'acrylic', '#856F4C', 'Paint Commons · current · vallejo-catalogue-2026', '0dee94ad-6a4e-4cc0-8957-853c7adc4dc2'),
    ('vallejo', 'model-air', 'Glossy Sea Blue', '71.300', 'acrylic', '#272D34', 'Paint Commons · current · vallejo-catalogue-2026', '1224885e-fc07-461d-b278-89a837502b16'),
    ('vallejo', 'model-air', 'Gold (Metallic)', '71.066', 'metallic', '#BBA586', 'Paint Commons · current · vallejo-catalogue-2026', '63478596-d9b9-44d0-868f-828e5d5b68dd'),
    ('vallejo', 'model-air', 'Golden Brown', '71.032', 'acrylic', '#866440', 'Paint Commons · current · vallejo-catalogue-2026', '69d8d876-4512-48b1-a278-9bdbe9f24981'),
    ('vallejo', 'model-air', 'Gray Violet', '71.128', 'acrylic', '#676460', 'Paint Commons · current · vallejo-catalogue-2026', '39321e89-69c4-41dd-b0a3-75e087abb1b3'),
    ('vallejo', 'model-air', 'Green', '71.329', 'acrylic', '#646C62', 'Paint Commons · current · vallejo-catalogue-2026', '99fc0a6f-9d74-4efe-8db1-8064445ec556'),
    ('vallejo', 'model-air', 'Green Brown', '71.020', 'acrylic', '#4D4C42', 'Paint Commons · current · vallejo-catalogue-2026', 'd1a177d2-fceb-4912-ab21-bff47fbe7b10'),
    ('vallejo', 'model-air', 'Green Grey', '71.341', 'acrylic', '#5A6457', 'Paint Commons · current · vallejo-catalogue-2026', '557b91ba-01f5-44e3-a24f-dde15437fdf3'),
    ('vallejo', 'model-air', 'Green RLM62', '71.104', 'acrylic', '#5C5F45', 'Paint Commons · current · vallejo-catalogue-2026', '71429bda-b611-44ec-a415-e16e43312717')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'model-air', 'Green RLM72', '71.263', 'acrylic', '#464641', 'Paint Commons · current · vallejo-catalogue-2026', '10feefe1-2670-4b00-8fde-2467c11e5927'),
    ('vallejo', 'model-air', 'Green RLM73', '71.256', 'acrylic', '#464D47', 'Paint Commons · current · vallejo-catalogue-2026', 'd111d671-a9c9-43f7-8f93-bdce3c4d011e'),
    ('vallejo', 'model-air', 'Green Zinc Chromate', '71.094', 'acrylic', '#57613C', 'Paint Commons · current · vallejo-catalogue-2026', '5987704b-6847-43a0-8a6a-3f28e4429ee4'),
    ('vallejo', 'model-air', 'Grey', '71.047', 'acrylic', '#575A61', 'Paint Commons · current · vallejo-catalogue-2026', 'a8b49025-3482-429b-80ec-9493510182c5'),
    ('vallejo', 'model-air', 'Grey Blue', '71.005', 'acrylic', '#464B58', 'Paint Commons · current · vallejo-catalogue-2026', '933cdbfe-192e-440d-ad30-4ecad9313ac9'),
    ('vallejo', 'model-air', 'Grey Blue RLM84', '71.103', 'acrylic', '#A1A39A', 'Paint Commons · current · vallejo-catalogue-2026', '25a71d50-6d78-428f-a60b-608b41db7187'),
    ('vallejo', 'model-air', 'Grey Green', '71.340', 'acrylic', '#787E78', 'Paint Commons · current · vallejo-catalogue-2026', '626a9fb7-f51e-4c68-aa9b-7940dae78350'),
    ('vallejo', 'model-air', 'Grey Green RLM74', '71.258', 'acrylic', '#535551', 'Paint Commons · current · vallejo-catalogue-2026', '28404cbe-ecaf-4161-9734-7440f89e564b'),
    ('vallejo', 'model-air', 'Grey RLM02', '71.044', 'acrylic', '#767462', 'Paint Commons · current · vallejo-catalogue-2026', '57bceb3e-205b-45ed-903d-b7ed52efc271'),
    ('vallejo', 'model-air', 'Grey Violet RLM75', '71.259', 'acrylic', '#646566', 'Paint Commons · current · vallejo-catalogue-2026', '74d09ff9-dbb0-40bc-ac15-9b055e0d837d'),
    ('vallejo', 'model-air', 'Gunmetal (Metallic)', '71.072', 'metallic', '#A3A0A7', 'Paint Commons · current · vallejo-catalogue-2026', '26cd6845-1b17-4021-84f2-a12cb68f7449'),
    ('vallejo', 'model-air', 'Gunship Green', '71.014', 'acrylic', '#4C5846', 'Paint Commons · current · vallejo-catalogue-2026', 'b0cde1e5-2df9-439e-b7f9-459bddae86bd'),
    ('vallejo', 'model-air', 'Hemp', '71.023', 'acrylic', '#847A5C', 'Paint Commons · current · vallejo-catalogue-2026', '1f14386e-49f7-4a77-b0ef-6b5d997cb3dc'),
    ('vallejo', 'model-air', 'Hull Red', '71.039', 'acrylic', '#473631', 'Paint Commons · current · vallejo-catalogue-2026', 'e21d744c-fa5d-4728-8f26-b1a23433dc77'),
    ('vallejo', 'model-air', 'IAF Sand', '71.327', 'acrylic', '#BBAD97', 'Paint Commons · current · vallejo-catalogue-2026', 'f3082bfb-a496-4b40-81b3-31ddc9457124'),
    ('vallejo', 'model-air', 'IDF Blue', '71.113', 'acrylic', '#537587', 'Paint Commons · current · vallejo-catalogue-2026', 'da83a2dd-a3c7-488a-a300-a0748014b3ea'),
    ('vallejo', 'model-air', 'IDF Sand Grey 73', '71.141', 'acrylic', '#AB9E86', 'Paint Commons · current · vallejo-catalogue-2026', 'e61b4d4f-d4ef-46c0-a386-239e85e63a0f'),
    ('vallejo', 'model-air', 'IDF Sinai Grey 82', '71.142', 'acrylic', '#7B7367', 'Paint Commons · current · vallejo-catalogue-2026', 'c78f6dab-7972-4b05-ac3d-2d047b3def77'),
    ('vallejo', 'model-air', 'IDF/IAF Green', '71.126', 'acrylic', '#778770', 'Paint Commons · current · vallejo-catalogue-2026', 'c9cd9da4-90af-43ce-9165-35f4692335c1'),
    ('vallejo', 'model-air', 'IJA Chrome Yellow', '71.135', 'acrylic', '#F4A700', 'Paint Commons · current · vallejo-catalogue-2026', 'b7c682de-a811-455b-bdfc-b423b9b05021'),
    ('vallejo', 'model-air', 'IJA Dark Green', '71.285', 'acrylic', '#565444', 'Paint Commons · current · vallejo-catalogue-2026', '40611873-7f77-47bf-9c5e-e12f354b229e'),
    ('vallejo', 'model-air', 'IJA Earth Brown', '71.136', 'acrylic', '#7B654E', 'Paint Commons · current · vallejo-catalogue-2026', '5dfb5688-f27e-4e45-820d-0ea230261f78'),
    ('vallejo', 'model-air', 'IJA Grey Green', '71.326', 'acrylic', '#BBB49C', 'Paint Commons · current · vallejo-catalogue-2026', '496fed6c-670e-489c-8965-ce004b330f45'),
    ('vallejo', 'model-air', 'IJA Khaki Brown', '71.287', 'acrylic', '#6D5B43', 'Paint Commons · current · vallejo-catalogue-2026', '687b1f05-67e3-4b9e-9a4f-312fe7c7f2bb'),
    ('vallejo', 'model-air', 'IJA Light Grey Green', '71.321', 'acrylic', '#A4AA95', 'Paint Commons · current · vallejo-catalogue-2026', '7d70e07f-bf0d-420f-a20d-80a424da9a87'),
    ('vallejo', 'model-air', 'IJA Midouri Green', '71.134', 'acrylic', '#424B3E', 'Paint Commons · current · vallejo-catalogue-2026', '62e39648-ecaf-4e92-b233-e9dc8aaafc8b'),
    ('vallejo', 'model-air', 'IJA Olive Green', '71.286', 'acrylic', '#50492F', 'Paint Commons · current · vallejo-catalogue-2026', 'aac4689a-dd8b-43d2-b43f-f039e4f2078b'),
    ('vallejo', 'model-air', 'IJN Ash Grey', '71.311', 'acrylic', '#8A826E', 'Paint Commons · current · vallejo-catalogue-2026', '28677c95-a0b4-499a-bb31-4b6450c7f875'),
    ('vallejo', 'model-air', 'IJN Black Green', '71.322', 'acrylic', '#424B3E', 'Paint Commons · current · vallejo-catalogue-2026', '9af00ce6-93c3-4187-9e54-077dc8cac43f'),
    ('vallejo', 'model-air', 'IJN Dark Black Green', '71.325', 'acrylic', '#464743', 'Paint Commons · current · vallejo-catalogue-2026', '0457c48d-8dd2-4fa0-b8be-d887e1d562b7'),
    ('vallejo', 'model-air', 'IJN Deep Dark Green', '71.310', 'acrylic', '#374F4E', 'Paint Commons · current · vallejo-catalogue-2026', '24ac014a-e3f1-470f-96e5-0ec5714089d9'),
    ('vallejo', 'model-air', 'IJN Medium Grey', '71.312', 'acrylic', '#9C998D', 'Paint Commons · current · vallejo-catalogue-2026', '8be062c3-2ab1-4e34-9ab9-eadc20cee54d'),
    ('vallejo', 'model-air', 'Insignia White', '71.279', 'acrylic', '#E2E2D4', 'Paint Commons · current · vallejo-catalogue-2026', 'b7b083cd-bc74-4039-a76d-40a79bd0d638'),
    ('vallejo', 'model-air', 'Interior Green', '71.010', 'acrylic', '#675F41', 'Paint Commons · current · vallejo-catalogue-2026', 'b35cfb78-045c-4de5-b976-467dafb6dcf2'),
    ('vallejo', 'model-air', 'Interior Grey Green', '71.305', 'acrylic', '#96A28D', 'Paint Commons · current · vallejo-catalogue-2026', 'f0015f27-8910-4f2a-90c6-35d9e5b1b147'),
    ('vallejo', 'model-air', 'Intermediate Blue', '71.299', 'acrylic', '#5D6A76', 'Paint Commons · current · vallejo-catalogue-2026', 'bcac7a78-6ea1-4d5c-9eb0-ce8b13817c9e'),
    ('vallejo', 'model-air', 'Ivory', '71.075', 'acrylic', '#C0AE89', 'Paint Commons · current · vallejo-catalogue-2026', '2cd21e86-2c03-41c1-b51a-137691d739a5'),
    ('vallejo', 'model-air', 'Ivory RLM05', '71.106', 'acrylic', '#C6B36B', 'Paint Commons · current · vallejo-catalogue-2026', '879d247a-7f38-454e-901b-1de93b502aae'),
    ('vallejo', 'model-air', 'JGSD Brown 3606', '71.297', 'acrylic', '#6A6058', 'Paint Commons · current · vallejo-catalogue-2026', '94b42b0b-1ccb-4913-a3fc-1762b3a6f9bc'),
    ('vallejo', 'model-air', 'Khaki Brown', '71.024', 'acrylic', '#92795B', 'Paint Commons · current · vallejo-catalogue-2026', 'adfdb687-cf2c-48ed-95c9-19083f2b4693'),
    ('vallejo', 'model-air', 'Khaki Green N. 3', '71.330', 'acrylic', '#584D43', 'Paint Commons · current · vallejo-catalogue-2026', '4206c585-2a17-4dcb-9bb0-8193af62c084'),
    ('vallejo', 'model-air', 'Light Blue', '71.328', 'acrylic', '#C4CBBE', 'Paint Commons · current · vallejo-catalogue-2026', 'cd0bf922-5f11-4e46-a8fa-6e1b7f50b30d'),
    ('vallejo', 'model-air', 'Light Blue RLM65', '71.255', 'acrylic', '#899F9B', 'Paint Commons · current · vallejo-catalogue-2026', '9c27d32f-ee18-4f5a-bf8b-e1862d59c2f2'),
    ('vallejo', 'model-air', 'Light Blue RLM76', '71.257', 'acrylic', '#97AAA7', 'Paint Commons · current · vallejo-catalogue-2026', '484b10cd-895e-4096-9854-addf619a23ad'),
    ('vallejo', 'model-air', 'Light Blue RLM78', '71.101', 'acrylic', '#809595', 'Paint Commons · current · vallejo-catalogue-2026', '8ea5462c-2359-404c-b481-c834a1961a84'),
    ('vallejo', 'model-air', 'Light Brown', '71.027', 'acrylic', '#B19168', 'Paint Commons · current · vallejo-catalogue-2026', '67c05839-89e1-460a-95e1-c2dbfa75f49e'),
    ('vallejo', 'model-air', 'Light Gray', '71.050', 'acrylic', '#8D9297', 'Paint Commons · current · vallejo-catalogue-2026', 'e20edd08-1da8-44ee-82c0-587971748022'),
    ('vallejo', 'model-air', 'Light Green Chrom.', '71.006', 'acrylic', '#5F6844', 'Paint Commons · current · vallejo-catalogue-2026', 'ffee94e4-5780-4005-a9cf-4e9555af68e1'),
    ('vallejo', 'model-air', 'Light Green RLM25', '71.267', 'acrylic', '#49796D', 'Paint Commons · current · vallejo-catalogue-2026', '43725c2c-7b3c-44a6-9453-6d0e99e5f78d'),
    ('vallejo', 'model-air', 'Light Green RLM82', '71.022', 'acrylic', '#4C5140', 'Paint Commons · current · vallejo-catalogue-2026', 'bda8ab2e-faa8-4043-8c5b-a45f9f246cac'),
    ('vallejo', 'model-air', 'Light Grey RLM63', '71.260', 'acrylic', '#6C7063', 'Paint Commons · current · vallejo-catalogue-2026', 'a9feb8f4-c6cf-4bd2-a6a0-6e1df5d56596'),
    ('vallejo', 'model-air', 'Light Gull Gray', '71.121', 'acrylic', '#A8AAA5', 'Paint Commons · current · vallejo-catalogue-2026', '1f307f95-5a48-43aa-a450-cd3dcd68b2a1'),
    ('vallejo', 'model-air', 'Light Olive', '71.247', 'acrylic', '#69614A', 'Paint Commons · current · vallejo-catalogue-2026', '7d22f4d5-b2da-474f-a651-9507bee6df39'),
    ('vallejo', 'model-air', 'Light Red', '71.086', 'acrylic', '#E1431E', 'Paint Commons · current · vallejo-catalogue-2026', '7019cafc-16e4-4fec-8df7-84d487952c62'),
    ('vallejo', 'model-air', 'Light Rust', '71.129', 'acrylic', '#905F44', 'Paint Commons · current · vallejo-catalogue-2026', 'a4f3ee7f-4dd8-43af-908d-e8fee4d803af'),
    ('vallejo', 'model-air', 'Light Sea Blue', '71.089', 'acrylic', '#00A3D7', 'Paint Commons · current · vallejo-catalogue-2026', '33e3ddcf-fe02-4471-b05c-d109d5dc7ddf'),
    ('vallejo', 'model-air', 'Loam Beige', '71.245', 'acrylic', '#978864', 'Paint Commons · current · vallejo-catalogue-2026', 'e2a6c127-e896-405c-8cd9-ccf42ba8abef'),
    ('vallejo', 'model-air', 'M495 Light Gray', '71.298', 'acrylic', '#9C9888', 'Paint Commons · current · vallejo-catalogue-2026', 'e9662e61-e6d5-40c0-b376-0e271a55cc72'),
    ('vallejo', 'model-air', 'Mahogany', '71.036', 'acrylic', '#4D3D36', 'Paint Commons · current · vallejo-catalogue-2026', '511a508e-d117-499a-a60b-7fbe67f0f0dc'),
    ('vallejo', 'model-air', 'Medium Gray', '71.114', 'acrylic', '#6B7E83', 'Paint Commons · current · vallejo-catalogue-2026', '21df08fa-f607-41e0-95b6-32b93f854194'),
    ('vallejo', 'model-air', 'Medium Gunship Gray', '71.097', 'acrylic', '#5C5F67', 'Paint Commons · current · vallejo-catalogue-2026', 'b5aaacf3-1a88-4b8e-aac4-42827a6fbd8e'),
    ('vallejo', 'model-air', 'Medium Olive', '71.092', 'acrylic', '#535545', 'Paint Commons · current · vallejo-catalogue-2026', 'e5a2e1ac-c484-46e9-9e40-2917ddc39758'),
    ('vallejo', 'model-air', 'Medium Yellow', '71.002', 'acrylic', '#F9B000', 'Paint Commons · current · vallejo-catalogue-2026', '8b833079-812e-41a0-a262-36b5f8524795'),
    ('vallejo', 'model-air', 'Middle Stone', '71.031', 'acrylic', '#997D50', 'Paint Commons · current · vallejo-catalogue-2026', '13352e42-c01b-4db2-b4ca-08bd1985b98c'),
    ('vallejo', 'model-air', 'Mud Brown', '71.037', 'acrylic', '#8D654B', 'Paint Commons · current · vallejo-catalogue-2026', '24b12587-ef1f-4c8a-81ef-37609e69ef02'),
    ('vallejo', 'model-air', 'N. 41 Dark Olive Drab', '71.316', 'acrylic', '#50492F', 'Paint Commons · current · vallejo-catalogue-2026', '98e33ef4-c4cb-426d-bf84-d8314dae8f25'),
    ('vallejo', 'model-air', 'NATO Black', '71.251', 'acrylic', '#333133', 'Paint Commons · current · vallejo-catalogue-2026', '2c528818-583f-40fa-9604-fe44f6fa9fb4'),
    ('vallejo', 'model-air', 'NATO Brown', '71.249', 'acrylic', '#5E4F46', 'Paint Commons · current · vallejo-catalogue-2026', '3bcf39e7-f1ae-4fe0-bbbe-e91609f78446'),
    ('vallejo', 'model-air', 'NATO Green', '71.093', 'acrylic', '#545A4F', 'Paint Commons · current · vallejo-catalogue-2026', '97f88ec9-e6a5-43e0-9a3b-274babae5349'),
    ('vallejo', 'model-air', 'Neutral Gray', '71.051', 'acrylic', '#71787D', 'Paint Commons · current · vallejo-catalogue-2026', 'c43d56a8-e6a7-4d28-8bd0-355ff56cd1a7'),
    ('vallejo', 'model-air', 'Ocean Gray', '71.273', 'acrylic', '#6C7682', 'Paint Commons · current · vallejo-catalogue-2026', '6b26b0fd-2aa5-4fc5-a919-5756e202b65b'),
    ('vallejo', 'model-air', 'Ochre', '71.081', 'acrylic', '#796A3B', 'Paint Commons · current · vallejo-catalogue-2026', 'bf55aa0f-25f9-4fa9-bdfa-7916a0e9a3f8'),
    ('vallejo', 'model-air', 'Off-White', '71.270', 'acrylic', '#E6D9BD', 'Paint Commons · current · vallejo-catalogue-2026', 'da95ad74-e831-4a61-96cf-5b4602100a6d'),
    ('vallejo', 'model-air', 'Olive Green', '71.007', 'acrylic', '#363A39', 'Paint Commons · current · vallejo-catalogue-2026', '080f7f19-3da9-4c06-9923-e2925bd1fb1d'),
    ('vallejo', 'model-air', 'Olive Green RLM80', '71.265', 'acrylic', '#4B5040', 'Paint Commons · current · vallejo-catalogue-2026', 'ac451ef2-14c9-479f-8063-e806ad04433b'),
    ('vallejo', 'model-air', 'Olive Grey', '71.096', 'acrylic', '#616757', 'Paint Commons · current · vallejo-catalogue-2026', '49264598-1120-4a1d-9573-3b2386b78ac9'),
    ('vallejo', 'model-air', 'Orange', '71.083', 'acrylic', '#E3481F', 'Paint Commons · current · vallejo-catalogue-2026', '5eeb8e11-705a-498d-ae7a-1d12194fc29d'),
    ('vallejo', 'model-air', 'Orange Rust', '71.130', 'acrylic', '#C76631', 'Paint Commons · current · vallejo-catalogue-2026', 'c5e80e3d-8791-4575-931e-ef0d04ccff9f'),
    ('vallejo', 'model-air', 'Pale Blue', '71.008', 'acrylic', '#759499', 'Paint Commons · current · vallejo-catalogue-2026', 'e9b13cdd-09e8-4780-8875-19abacf16f3c'),
    ('vallejo', 'model-air', 'Pale Blue Grey', '71.046', 'acrylic', '#969C9F', 'Paint Commons · current · vallejo-catalogue-2026', 'f4780659-18dc-48c4-99c4-a918084f545c')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'model-air', 'Pale Green', '71.095', 'acrylic', '#718354', 'Paint Commons · current · vallejo-catalogue-2026', '06edae6b-4a6d-4788-a8da-441448301a3e'),
    ('vallejo', 'model-air', 'Panzer Dark Grey', '71.056', 'acrylic', '#464749', 'Paint Commons · current · vallejo-catalogue-2026', 'f503da2f-fb04-4412-bd87-a8fd0c1d06d0'),
    ('vallejo', 'model-air', 'R. AF Grey Protec. Coat', '71.344', 'acrylic', '#B3CDD5', 'Paint Commons · current · vallejo-catalogue-2026', 'a0a28242-3f57-4293-91bd-7753904a4500'),
    ('vallejo', 'model-air', 'Red (71.102)', '71.102', 'acrylic', '#B22C31', 'Paint Commons · current · vallejo-catalogue-2026', 'cb911ebd-09fb-4fc3-b5a1-56fc0d8628c1'),
    ('vallejo', 'model-air', 'Red (71.269)', '71.269', 'acrylic', '#9F3C34', 'Paint Commons · current · vallejo-catalogue-2026', '539e4e05-4eaa-4ccd-b9d8-bc31db6e4f4e'),
    ('vallejo', 'model-air', 'Red RLM23', '71.003', 'acrylic', '#C72417', 'Paint Commons · current · vallejo-catalogue-2026', 'd4fd4ec1-a734-4c2e-acc6-67992c4d0f03'),
    ('vallejo', 'model-air', 'Russian AF Blue', '71.333', 'acrylic', '#008EB8', 'Paint Commons · current · vallejo-catalogue-2026', '61cc5953-7f26-4df6-8c7e-6bf84634f3e0'),
    ('vallejo', 'model-air', 'Russian AF Dark Green', '71.347', 'acrylic', '#4D4838', 'Paint Commons · current · vallejo-catalogue-2026', '75044ac9-0a2a-4544-9fa5-2974290b0ffe'),
    ('vallejo', 'model-air', 'Russian AF Grey Blue', '71.338', 'acrylic', '#9FACAA', 'Paint Commons · current · vallejo-catalogue-2026', 'a80eecc9-aca4-4e8d-84b0-1378b34de101'),
    ('vallejo', 'model-air', 'Russian AF Grey N.3', '71.339', 'acrylic', '#888E8C', 'Paint Commons · current · vallejo-catalogue-2026', 'ea8d1896-5119-4e21-ab52-2e9451a677d7'),
    ('vallejo', 'model-air', 'Russian AF Grey N.4', '71.346', 'acrylic', '#ACA894', 'Paint Commons · current · vallejo-catalogue-2026', '6528bd3d-c51f-498d-bbef-795a41f5a798'),
    ('vallejo', 'model-air', 'Russian AF Grey N.7', '71.343', 'acrylic', '#6F97AF', 'Paint Commons · current · vallejo-catalogue-2026', '8bac2b4d-5d83-46fc-88a2-f73cc0975de8'),
    ('vallejo', 'model-air', 'Russian AF Grey N.8', '71.345', 'acrylic', '#9FB3C1', 'Paint Commons · current · vallejo-catalogue-2026', '94c8df31-50d1-4534-896b-b67ccfe760bd'),
    ('vallejo', 'model-air', 'Russian AF Light Blue', '71.342', 'acrylic', '#A9C8C4', 'Paint Commons · current · vallejo-catalogue-2026', '6aca032f-e2a8-4468-895c-def4a6a1b30c'),
    ('vallejo', 'model-air', 'Russian Green 4BO', '71.017', 'acrylic', '#565444', 'Paint Commons · current · vallejo-catalogue-2026', '37367fd1-a688-4310-a47e-837f474e89eb'),
    ('vallejo', 'model-air', 'Rust', '71.080', 'acrylic', '#75564F', 'Paint Commons · current · vallejo-catalogue-2026', '4c062e1f-ddf8-4cc4-a08a-6001d50e2b34'),
    ('vallejo', 'model-air', 'Rust (Metallic)', '71.069', 'metallic', '#9D8375', 'Paint Commons · current · vallejo-catalogue-2026', 'd5984291-c574-48bb-a3dc-9184996d98bb'),
    ('vallejo', 'model-air', 'Sand', '71.112', 'acrylic', '#9E867B', 'Paint Commons · current · vallejo-catalogue-2026', 'd8644720-2cbc-4bb4-b5da-46e0078a610d'),
    ('vallejo', 'model-air', 'Sand Beige', '71.244', 'acrylic', '#B79F7D', 'Paint Commons · current · vallejo-catalogue-2026', '9ad101ff-4709-4985-8d7b-3744f1065979'),
    ('vallejo', 'model-air', 'Sand Brown', '71.034', 'acrylic', '#966A54', 'Paint Commons · current · vallejo-catalogue-2026', 'c238ae75-8082-4b7a-816f-ddd2efce1743'),
    ('vallejo', 'model-air', 'Sand Yellow', '71.028', 'acrylic', '#A38C71', 'Paint Commons · current · vallejo-catalogue-2026', '297fc18d-badf-44a5-9e36-f493f575d9d3'),
    ('vallejo', 'model-air', 'Sand Yellow RLM79', '71.278', 'acrylic', '#967650', 'Paint Commons · current · vallejo-catalogue-2026', '0b5b93c5-8903-4682-9d0a-2a7195839e0b'),
    ('vallejo', 'model-air', 'Sea Grey', '71.049', 'acrylic', '#656971', 'Paint Commons · current · vallejo-catalogue-2026', '29bcca96-5f2b-40d3-968f-09150efcddef'),
    ('vallejo', 'model-air', 'Seaplane Gray', '71.314', 'acrylic', '#585757', 'Paint Commons · current · vallejo-catalogue-2026', 'e863dab8-35f8-4355-b5ee-3c0a84541526'),
    ('vallejo', 'model-air', 'Signal Blue', '71.091', 'acrylic', '#293340', 'Paint Commons · current · vallejo-catalogue-2026', '709d0c00-533d-4647-9ab9-aff33b078a0e'),
    ('vallejo', 'model-air', 'Signal Red (Metallic)', '71.070', 'metallic', '#CB5970', 'Paint Commons · current · manual-override', '17c15181-9c93-4713-82e7-09e493f3a164'),
    ('vallejo', 'model-air', 'Silver RLM01 (Metal.)', '71.063', 'metallic', '#C6C5D0', 'Paint Commons · current · vallejo-catalogue-2026', '3e22e3e0-a154-464d-878c-67be1075d7b5'),
    ('vallejo', 'model-air', 'Skin Tone', '71.076', 'acrylic', '#F8C390', 'Paint Commons · current · vallejo-catalogue-2026', '89f2be52-c81f-4e99-939d-24f9d1be888e'),
    ('vallejo', 'model-air', 'Sky Blue', '71.306', 'acrylic', '#CBD9DA', 'Paint Commons · current · vallejo-catalogue-2026', '4a8b1dc4-280c-45d5-9595-762db06d053a'),
    ('vallejo', 'model-air', 'Sky Type S', '71.302', 'acrylic', '#A1A48F', 'Paint Commons · current · vallejo-catalogue-2026', 'ef8153da-1e7a-48c6-acaf-b37d7eff9d42'),
    ('vallejo', 'model-air', 'Steel (Metallic)', '71.065', 'metallic', '#CFCFDA', 'Paint Commons · current · vallejo-catalogue-2026', 'e6dbb6f9-4df5-45fa-be85-2de4884e9e33'),
    ('vallejo', 'model-air', 'Steel Blue', '71.087', 'acrylic', '#1C3F54', 'Paint Commons · current · vallejo-catalogue-2026', '72c6fced-3845-443a-aac4-8589f6b6c872'),
    ('vallejo', 'model-air', 'Tan Earth', '71.079', 'acrylic', '#A7806C', 'Paint Commons · current · vallejo-catalogue-2026', 'd960ffab-7240-4c6b-a23d-93e09cf5b644'),
    ('vallejo', 'model-air', 'Tire Black', '71.315', 'acrylic', '#454845', 'Paint Commons · current · vallejo-catalogue-2026', 'b9b7e1fa-1844-4ee3-a707-98bd0f1c79fa'),
    ('vallejo', 'model-air', 'UK Azure Blue', '71.108', 'acrylic', '#708CAF', 'Paint Commons · current · vallejo-catalogue-2026', 'b43a8019-9690-48bd-8fc6-fe8b222b1059'),
    ('vallejo', 'model-air', 'UK BSC 64 Portl. Stone', '71.288', 'acrylic', '#CBBD93', 'Paint Commons · current · vallejo-catalogue-2026', 'a8e9d2d9-b137-4bce-b690-97a8b8fb5b5a'),
    ('vallejo', 'model-air', 'UK Light Mud', '71.284', 'acrylic', '#857E70', 'Paint Commons · current · vallejo-catalogue-2026', '94740053-24ef-4bed-9874-e45d28e44492'),
    ('vallejo', 'model-air', 'UK Light Stone', '71.143', 'acrylic', '#B39B69', 'Paint Commons · current · vallejo-catalogue-2026', 'afe344e4-bf93-4b4f-ac6f-d4e95fd153b8'),
    ('vallejo', 'model-air', 'Underside Blue “Faded”', '71.332', 'acrylic', '#89B0C5', 'Paint Commons · current · vallejo-catalogue-2026', '326e3ec2-9353-4308-8a0f-60e931d64afc'),
    ('vallejo', 'model-air', 'US Dark Green', '71.289', 'acrylic', '#595947', 'Paint Commons · current · vallejo-catalogue-2026', '9382efd7-083c-4997-b8cd-270f29b57241'),
    ('vallejo', 'model-air', 'US Desert Armour 686', '71.122', 'acrylic', '#AE9A80', 'Paint Commons · current · vallejo-catalogue-2026', '0deb5d7b-08c6-4571-bc0e-7c0d9449f191'),
    ('vallejo', 'model-air', 'US Desert Sand', '71.140', 'acrylic', '#A98D7C', 'Paint Commons · current · vallejo-catalogue-2026', 'd4ff65d6-262a-4523-af73-f11ff87ba386'),
    ('vallejo', 'model-air', 'US Earth Brown', '71.290', 'acrylic', '#5F544A', 'Paint Commons · current · vallejo-catalogue-2026', '060b10ca-bf1e-4fb4-9559-12d038d38cad'),
    ('vallejo', 'model-air', 'US Earth Red', '71.293', 'acrylic', '#7D6150', 'Paint Commons · current · vallejo-catalogue-2026', '6299249c-9278-44eb-ace5-37ceda366ea3'),
    ('vallejo', 'model-air', 'US Earth Yellow', '71.291', 'acrylic', '#B98E5E', 'Paint Commons · current · vallejo-catalogue-2026', '15744879-df86-4289-a15b-893bf4de5ad4'),
    ('vallejo', 'model-air', 'US Field Drab', '71.139', 'acrylic', '#6D5B43', 'Paint Commons · current · vallejo-catalogue-2026', 'd50c1911-5fde-463a-b468-6bf0d96146c6'),
    ('vallejo', 'model-air', 'US Forest Green', '71.294', 'acrylic', '#555547', 'Paint Commons · current · vallejo-catalogue-2026', 'bec3edbd-3177-4597-820e-19f147d0e343'),
    ('vallejo', 'model-air', 'US Interior Yellow', '71.107', 'acrylic', '#CBA453', 'Paint Commons · current · vallejo-catalogue-2026', '9cfd0d2d-311c-4b4d-acc2-ec49fd16be13'),
    ('vallejo', 'model-air', 'US Light Green', '71.137', 'acrylic', '#696642', 'Paint Commons · current · vallejo-catalogue-2026', '43fcc5dc-6082-48b7-88e0-2d74c8ebf2e2'),
    ('vallejo', 'model-air', 'US Loam', '71.292', 'acrylic', '#53554C', 'Paint Commons · current · vallejo-catalogue-2026', '727af617-1aa0-43b9-9543-741f00855ce3'),
    ('vallejo', 'model-air', 'US Olive Drab', '71.043', 'acrylic', '#5C5246', 'Paint Commons · current · vallejo-catalogue-2026', 'ca22fe14-e992-4cd8-bb9b-1c0e31ff098f'),
    ('vallejo', 'model-air', 'US Sand', '71.138', 'acrylic', '#968669', 'Paint Commons · current · vallejo-catalogue-2026', '5000ba56-8c7d-433f-bcba-c243cb02179a'),
    ('vallejo', 'model-air', 'USA Flat Brown', '71.026', 'acrylic', '#896747', 'Paint Commons · current · vallejo-catalogue-2026', 'fe16cd1d-6c3e-4427-acb7-e4163a53bafb'),
    ('vallejo', 'model-air', 'USAAF Light Gray', '71.296', 'acrylic', '#BDBBAD', 'Paint Commons · current · vallejo-catalogue-2026', 'f9ad97b3-08cf-48d1-89fb-26144eb32b3a'),
    ('vallejo', 'model-air', 'USAF Brown', '71.125', 'acrylic', '#8B7260', 'Paint Commons · current · vallejo-catalogue-2026', 'f93ae684-73bc-47ef-99c0-eae99a064b62'),
    ('vallejo', 'model-air', 'USAF Green', '71.124', 'acrylic', '#4F5C5B', 'Paint Commons · current · vallejo-catalogue-2026', 'a2297d23-e181-4dce-8b42-13e22b254cd7'),
    ('vallejo', 'model-air', 'USAF Light Blue', '71.111', 'acrylic', '#556878', 'Paint Commons · current · vallejo-catalogue-2026', '85ec7a9b-7a51-43f1-9f4d-d11edaad5992'),
    ('vallejo', 'model-air', 'USAF Light Gray', '71.276', 'acrylic', '#C1C4C0', 'Paint Commons · current · vallejo-catalogue-2026', '6206a5eb-572f-4acf-b54a-3f163c7e5c21'),
    ('vallejo', 'model-air', 'USAF Medium Gray', '71.275', 'acrylic', '#83848A', 'Paint Commons · current · vallejo-catalogue-2026', '3595c39f-690c-4dfd-ab97-d84b7d2713d5'),
    ('vallejo', 'model-air', 'USAF Olive Drab', '71.016', 'acrylic', '#655D49', 'Paint Commons · current · vallejo-catalogue-2026', '0a6cbaee-14be-4fa1-ac21-f9c0cb08c693'),
    ('vallejo', 'model-air', 'USAF Tan', '71.348', 'acrylic', '#C0966A', 'Paint Commons · current · vallejo-catalogue-2026', '498e284a-61ec-4b0d-be81-9630aa63cf61'),
    ('vallejo', 'model-air', 'USN Sea Blue', '71.295', 'acrylic', '#44464D', 'Paint Commons · current · vallejo-catalogue-2026', 'd2b46141-f2a2-45aa-89a5-a5ed99073a8d'),
    ('vallejo', 'model-air', 'White', '71.001', 'acrylic', '#F9FAF8', 'Paint Commons · current · vallejo-catalogue-2026', '4170ac69-68ba-4753-a0bc-4f8dae8cef17'),
    ('vallejo', 'model-air', 'White Grey', '71.119', 'acrylic', '#D9D7CC', 'Paint Commons · current · vallejo-catalogue-2026', '2125ab16-608a-40cd-92a2-c0986ceb7557'),
    ('vallejo', 'model-air', 'Wood', '71.077', 'acrylic', '#A8733A', 'Paint Commons · current · vallejo-catalogue-2026', '27f89e9f-d9d8-4b54-a74f-c0433801644c'),
    ('vallejo', 'model-air', 'Yellow Brown', '71.246', 'acrylic', '#978569', 'Paint Commons · current · vallejo-catalogue-2026', 'e063c526-2963-4877-b38d-b9eb02b52bad'),
    ('vallejo', 'model-air', 'Yellow Ochre', '71.033', 'acrylic', '#D9912E', 'Paint Commons · current · vallejo-catalogue-2026', 'e30f1fbd-88ff-4824-9328-a14f26ab1df0'),
    ('vallejo', 'model-air', 'Yellow Olive', '71.013', 'acrylic', '#464743', 'Paint Commons · current · vallejo-catalogue-2026', 'c86e16b7-9088-4249-8517-1e658e9d1e5c'),
    ('vallejo', 'model-air', 'Yellow RLM04', '71.078', 'acrylic', '#E89F22', 'Paint Commons · current · vallejo-catalogue-2026', '1b904ce3-e135-4694-89a3-c74d1930ecf9'),
    ('vallejo', 'model-color', 'Amaranth Red', '70.829', 'acrylic', '#D14E30', 'Paint Commons · current · vallejo-catalogue-2026', 'e2723b6f-23aa-4ce3-8205-51c33831ee3a'),
    ('vallejo', 'model-color', 'Andrea Blue', '70.841', 'acrylic', '#0070AC', 'Paint Commons · current · vallejo-catalogue-2026', '86f843ea-efdf-47f4-8183-5b059e84b75a'),
    ('vallejo', 'model-color', 'Azure', '70.902', 'acrylic', '#5B6A9E', 'Paint Commons · current · vallejo-catalogue-2026', 'e6733e9d-b45b-4dd7-814a-65cac1702b6d'),
    ('vallejo', 'model-color', 'Basalt Grey', '70.869', 'acrylic', '#5B585C', 'Paint Commons · current · vallejo-catalogue-2026', '2cadaa7f-e8e9-4fb9-9f67-876db12e4c36'),
    ('vallejo', 'model-color', 'Basic Skin Tone', '70.815', 'wash', '#E8AC8C', 'Paint Commons · current · vallejo-catalogue-2026', 'be2c7aa8-36f2-47ef-8799-3948d4be55b8'),
    ('vallejo', 'model-color', 'BC Dark Brown', '70.768', 'acrylic', '#75573C', 'Paint Commons · current · vallejo-catalogue-2026', 'd1cf7074-d452-46ef-9a3f-82542ec9ae73'),
    ('vallejo', 'model-color', 'Beige', '70.917', 'acrylic', '#E0BD6D', 'Paint Commons · current · vallejo-catalogue-2026', '4ee75891-73ec-43a8-8dca-3a3c96a85abd'),
    ('vallejo', 'model-color', 'Beige Brown', '70.875', 'acrylic', '#815F43', 'Paint Commons · current · vallejo-catalogue-2026', '61edcabc-1733-4dd9-81da-4601a2626fe6'),
    ('vallejo', 'model-color', 'Beige Red', '70.804', 'acrylic', '#B06E4A', 'Paint Commons · current · vallejo-catalogue-2026', '9b199eb2-fc2d-492e-8a76-1d89ee89770e'),
    ('vallejo', 'model-color', 'Black', '70.950', 'acrylic', '#000000', 'Paint Commons · current · manual-override', '02bf2f51-0357-4284-9142-16481ea6ce01'),
    ('vallejo', 'model-color', 'Black Glaze', '70.855', 'acrylic', '#383838', 'Paint Commons · discontinued · arcturus-miniature-paints', '3023440d-a962-4bdc-b9a7-fd9c76d00d60')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'model-color', 'Black Green', '70.980', 'acrylic', '#28352A', 'Paint Commons · current · vallejo-catalogue-2026', 'edd228c8-855e-4dc1-879f-b487b746979f'),
    ('vallejo', 'model-color', 'Black Grey', '70.862', 'acrylic', '#2F2621', 'Paint Commons · current · vallejo-catalogue-2026', 'f584165d-c6a2-4a2d-b449-74f96491e1f3'),
    ('vallejo', 'model-color', 'Black Red', '70.859', 'acrylic', '#542E2A', 'Paint Commons · current · vallejo-catalogue-2026', '9d5a0f74-6aa7-4646-8210-049f0c4c30b7'),
    ('vallejo', 'model-color', 'Black Violet', '70.751', 'acrylic', '#382931', 'Paint Commons · current · vallejo-catalogue-2026', 'aebf9718-5b58-4a20-9648-5a1ae120e10f'),
    ('vallejo', 'model-color', 'Blue', '70.925', 'acrylic', '#372C4B', 'Paint Commons · current · vallejo-catalogue-2026', '66afb211-0b6e-4e7c-933e-e588b081317c'),
    ('vallejo', 'model-color', 'Blue Fluorescent', '70.736', 'acrylic', '#0370B1', 'Paint Commons · discontinued · arcturus-miniature-paints', '24395e98-0b66-4c61-b10b-f015921e0ab0'),
    ('vallejo', 'model-color', 'Blue Green', '70.808', 'acrylic', '#007886', 'Paint Commons · current · vallejo-catalogue-2026', '9e794427-4875-428b-9a30-af0e4a557a79'),
    ('vallejo', 'model-color', 'Blue Grey Pale', '70.905', 'acrylic', '#808485', 'Paint Commons · current · vallejo-catalogue-2026', 'dad1ed96-901d-48f5-a158-28bef9b31b43'),
    ('vallejo', 'model-color', 'Blue Violet', '70.811', 'acrylic', '#5D3875', 'Paint Commons · current · vallejo-catalogue-2026', '58699418-dd6b-41da-9806-31f96cfcadf8'),
    ('vallejo', 'model-color', 'Bright Green', '70.758', 'acrylic', '#6E8249', 'Paint Commons · current · vallejo-catalogue-2026', '9ef042af-f275-4067-9a38-61097843da11'),
    ('vallejo', 'model-color', 'Bright Orange', '70.851', 'acrylic', '#DD5A20', 'Paint Commons · current · vallejo-catalogue-2026', 'cc56704d-6ef6-482d-8b69-4f561dcc7374'),
    ('vallejo', 'model-color', 'Bronze Green', '70.897', 'acrylic', '#313A28', 'Paint Commons · current · vallejo-catalogue-2026', 'd05bc6ed-f5f2-4aa4-a53c-cf506ed14d49'),
    ('vallejo', 'model-color', 'Brown Glaze', '70.854', 'acrylic', '#4E403D', 'Paint Commons · discontinued · arcturus-miniature-paints', '22dfcf85-4f30-4c1a-87c3-bc3fdd2e6195'),
    ('vallejo', 'model-color', 'Brown Rose', '70.803', 'acrylic', '#9C665F', 'Paint Commons · current · vallejo-catalogue-2026', 'cb499041-33e4-4e45-a2a0-33b42094d1da'),
    ('vallejo', 'model-color', 'Brown Sand', '70.876', 'acrylic', '#916043', 'Paint Commons · current · vallejo-catalogue-2026', 'dc9d9284-a035-4383-b230-0b64cc377628'),
    ('vallejo', 'model-color', 'Buff', '70.976', 'acrylic', '#D5B04D', 'Paint Commons · current · vallejo-catalogue-2026', 'd2d02c0e-b792-41f7-8c4c-1002fcca9c07'),
    ('vallejo', 'model-color', 'Burnt Red', '70.814', 'acrylic', '#753B3A', 'Paint Commons · current · vallejo-catalogue-2026', 'a2e86545-3f04-4960-b180-99afea4bbbff'),
    ('vallejo', 'model-color', 'Burnt Umber', '70.941', 'acrylic', '#503A30', 'Paint Commons · current · vallejo-catalogue-2026', '6a4c44b3-946a-4cb7-9fe1-f049e7532bea'),
    ('vallejo', 'model-color', 'Cam. Black Brown', '70.822', 'acrylic', '#413434', 'Paint Commons · current · vallejo-catalogue-2026', '88fbbe3d-c43e-49a8-80ad-f271c9345a08'),
    ('vallejo', 'model-color', 'Cam. Black Green', '70.741', 'acrylic', '#312F28', 'Paint Commons · current · vallejo-catalogue-2026', 'aefb98e3-3ba4-40d3-88df-812710676122'),
    ('vallejo', 'model-color', 'Cam. Dark Green', '70.979', 'acrylic', '#253022', 'Paint Commons · current · vallejo-catalogue-2026', '63629c5e-88a3-4e73-93ad-2fcae3fbb0ad'),
    ('vallejo', 'model-color', 'Cam. Middle Brown', '70.740', 'acrylic', '#503E20', 'Paint Commons · current · vallejo-catalogue-2026', '63fa7075-8516-417e-9133-8500aed4e6e7'),
    ('vallejo', 'model-color', 'Cam. Olive Green', '70.894', 'acrylic', '#3C3B2E', 'Paint Commons · current · vallejo-catalogue-2026', '339add46-ad50-433e-87c4-2293e5bfde81'),
    ('vallejo', 'model-color', 'Canvas', '70.763', 'acrylic', '#4B3E1E', 'Paint Commons · current · vallejo-catalogue-2026', 'c2f53ed1-4c1c-49dd-84d0-1bbf1a65aa4c'),
    ('vallejo', 'model-color', 'Carmine Red', '70.908', 'acrylic', '#96201D', 'Paint Commons · current · vallejo-catalogue-2026', 'b77c9860-7702-4a54-a218-45e03e698711'),
    ('vallejo', 'model-color', 'Cavalry Brown', '70.982', 'acrylic', '#854337', 'Paint Commons · current · vallejo-catalogue-2026', '074403f8-f437-4bde-b085-64615412d8fc'),
    ('vallejo', 'model-color', 'Chestnut Brown', '70.746', 'acrylic', '#603F39', 'Paint Commons · current · vallejo-catalogue-2026', 'fd2cbc4f-31ed-4662-91a2-375be010cfb4'),
    ('vallejo', 'model-color', 'Chocolate Brown', '70.872', 'acrylic', '#604E44', 'Paint Commons · current · vallejo-catalogue-2026', '52fd5621-b255-42d4-9160-1b3c891f30a6'),
    ('vallejo', 'model-color', 'Clear Orange', '70.956', 'acrylic', '#CC4625', 'Paint Commons · current · vallejo-catalogue-2026', '84d6ce90-d8f1-434b-9196-0eda750fedcc'),
    ('vallejo', 'model-color', 'Cold White', '70.919', 'acrylic', '#F6F5F9', 'Paint Commons · current · vallejo-catalogue-2026', 'ad7505f4-5def-4e3d-81cf-2bfe15e5d062'),
    ('vallejo', 'model-color', 'Continental Blue', '70.754', 'acrylic', '#25232A', 'Paint Commons · current · vallejo-catalogue-2026', '38344eda-d5f1-40db-8f42-c067f5bfa952'),
    ('vallejo', 'model-color', 'Cork Brown', '70.843', 'acrylic', '#9F6F4E', 'Paint Commons · current · vallejo-catalogue-2026', '677970f7-518b-4a36-a676-5bf63db22a53'),
    ('vallejo', 'model-color', 'Cream White', '70.766', 'acrylic', '#E1D1C3', 'Paint Commons · current · vallejo-catalogue-2026', '9405bef6-b3e6-4c95-acae-b6c3aef1d407'),
    ('vallejo', 'model-color', 'Dark Blue', '70.930', 'acrylic', '#263361', 'Paint Commons · current · vallejo-catalogue-2026', '622d525c-e72a-4baf-9461-a5cd31ba7fcb'),
    ('vallejo', 'model-color', 'Dark Blue Grey', '70.867', 'acrylic', '#424345', 'Paint Commons · current · vallejo-catalogue-2026', '64367110-13a4-4383-b499-2c1c405f411d'),
    ('vallejo', 'model-color', 'Dark Flesh', '70.927', 'acrylic', '#D19239', 'Paint Commons · current · vallejo-catalogue-2026', '5497f6c1-ce03-4ec2-af7a-a8eda17a3c40'),
    ('vallejo', 'model-color', 'Dark Grey', '70.994', 'acrylic', '#312D33', 'Paint Commons · current · vallejo-catalogue-2026', '9475e4f7-3dd3-4d23-a614-9f885e9d1a40'),
    ('vallejo', 'model-color', 'Dark Prussian Blue', '70.899', 'acrylic', '#262539', 'Paint Commons · current · vallejo-catalogue-2026', '22d4a90d-6e80-4ef7-8844-e709c1d16882'),
    ('vallejo', 'model-color', 'Dark Purple', '70.749', 'acrylic', '#442633', 'Paint Commons · current · vallejo-catalogue-2026', '2aba6f52-bffa-499b-9e06-b87b051dd925'),
    ('vallejo', 'model-color', 'Dark Red', '70.946', 'acrylic', '#692E24', 'Paint Commons · current · vallejo-catalogue-2026', '27d07060-84a9-4b71-8dab-3dce0a51433a'),
    ('vallejo', 'model-color', 'Dark Rose', '70.745', 'acrylic', '#7F5251', 'Paint Commons · current · vallejo-catalogue-2026', 'c30b8b4b-7cfe-4cdf-be63-b476401889a8'),
    ('vallejo', 'model-color', 'Dark Rust', '70.771', 'acrylic', '#3C2424', 'Paint Commons · current · vallejo-catalogue-2026', '9dfd99a9-30d5-4dd0-bcec-2ec3fb1d7519'),
    ('vallejo', 'model-color', 'Dark Sand', '70.847', 'acrylic', '#CAA665', 'Paint Commons · current · vallejo-catalogue-2026', '47b2931f-4f77-4a5d-bc16-5faab82334ae'),
    ('vallejo', 'model-color', 'Dark Sea Blue', '70.898', 'acrylic', '#262C38', 'Paint Commons · current · vallejo-catalogue-2026', 'daba9939-c376-4923-aeac-ac5fbe041081'),
    ('vallejo', 'model-color', 'Dark Sea Green', '70.868', 'acrylic', '#4A4445', 'Paint Commons · current · vallejo-catalogue-2026', '734d3d4e-8280-43b4-9981-c710dc3e86f9'),
    ('vallejo', 'model-color', 'Dark Sea Grey', '70.991', 'acrylic', '#6B6A69', 'Paint Commons · current · vallejo-catalogue-2026', '83a8fb25-9423-423e-895d-0fd1409e745d'),
    ('vallejo', 'model-color', 'Dark Vermilion', '70.947', 'acrylic', '#B52926', 'Paint Commons · current · vallejo-catalogue-2026', '36909269-1f22-415a-aa21-d5ed5ac1e1b7'),
    ('vallejo', 'model-color', 'Dark Yellow', '70.978', 'acrylic', '#908739', 'Paint Commons · current · vallejo-catalogue-2026', 'd640f140-568f-46d3-bc6e-e901fe6c6d49'),
    ('vallejo', 'model-color', 'Deck Tan', '70.986', 'acrylic', '#A9A28F', 'Paint Commons · current · vallejo-catalogue-2026', '094e5be6-a205-44ee-aef1-0bc56f37f21c'),
    ('vallejo', 'model-color', 'Deep Green', '70.970', 'acrylic', '#1C4B2E', 'Paint Commons · current · vallejo-catalogue-2026', '5738d24c-b79f-4ff4-ae11-b8acacad4d8b'),
    ('vallejo', 'model-color', 'Deep Sky Blue', '70.844', 'acrylic', '#4D95C4', 'Paint Commons · current · vallejo-catalogue-2026', 'a0021f90-2a9b-4f18-9292-bd8ac4250a7e'),
    ('vallejo', 'model-color', 'Deep Yellow', '70.915', 'acrylic', '#EFC600', 'Paint Commons · current · vallejo-catalogue-2026', '9ca4b06e-109a-4a1c-93f4-93a478312e33'),
    ('vallejo', 'model-color', 'Desert Brown', '70.767', 'acrylic', '#AC8354', 'Paint Commons · current · vallejo-catalogue-2026', '3a72f9c3-3534-405d-9381-39d5db288926'),
    ('vallejo', 'model-color', 'Desert Tan', '70.765', 'acrylic', '#B5A286', 'Paint Commons · current · vallejo-catalogue-2026', 'd2c303d7-ec9d-4b86-9f79-a2204895baba'),
    ('vallejo', 'model-color', 'Desert Yellow', '70.977', 'acrylic', '#B48447', 'Paint Commons · current · vallejo-catalogue-2026', '70c46a0b-b399-43e7-a897-8db910d9b349'),
    ('vallejo', 'model-color', 'Emerald', '70.838', 'acrylic', '#006149', 'Paint Commons · current · vallejo-catalogue-2026', '8c2c93d2-6419-4ab3-a1fb-d60cb6d4c06e'),
    ('vallejo', 'model-color', 'English Uniform', '70.921', 'acrylic', '#6F532B', 'Paint Commons · current · vallejo-catalogue-2026', 'b666f4cd-7a08-454e-9ed2-8c36ca477abc'),
    ('vallejo', 'model-color', 'Extra Dark Green', '70.896', 'acrylic', '#2A2914', 'Paint Commons · current · vallejo-catalogue-2026', 'ac3df484-c06f-4ad7-9a5c-1cf1133f6f59'),
    ('vallejo', 'model-color', 'Faded Red', '70.747', 'acrylic', '#BA584E', 'Paint Commons · current · vallejo-catalogue-2026', 'e1d8bec5-f528-4c76-9992-d412465d5e46'),
    ('vallejo', 'model-color', 'Fern Green', '70.833', 'acrylic', '#445633', 'Paint Commons · current · vallejo-catalogue-2026', '664374cc-a5b6-41a2-a10e-489ebeda5003'),
    ('vallejo', 'model-color', 'Field Blue', '70.964', 'acrylic', '#4C5257', 'Paint Commons · current · vallejo-catalogue-2026', 'a515e27f-feb7-431d-87a1-a71d10c4cb46'),
    ('vallejo', 'model-color', 'Flat Blue', '70.962', 'acrylic', '#3E4874', 'Paint Commons · current · vallejo-catalogue-2026', 'a3b5a435-0efb-4edd-9d49-ae7e02f939f4'),
    ('vallejo', 'model-color', 'Flat Brown', '70.984', 'acrylic', '#6F4037', 'Paint Commons · current · vallejo-catalogue-2026', 'e806c652-bc40-42a1-9826-39a0f8d01356'),
    ('vallejo', 'model-color', 'Flat Earth', '70.983', 'acrylic', '#674428', 'Paint Commons · current · vallejo-catalogue-2026', '1d757880-233d-4a0d-9e2b-cf40773990d1'),
    ('vallejo', 'model-color', 'Flat Flesh', '70.955', 'acrylic', '#DE9A58', 'Paint Commons · current · vallejo-catalogue-2026', 'cf23d01c-e2b3-4fb6-aa7c-502a348799b5'),
    ('vallejo', 'model-color', 'Flat Green', '70.968', 'acrylic', '#354B2C', 'Paint Commons · current · vallejo-catalogue-2026', '3704d942-4076-45c7-8616-227b9ba24c76'),
    ('vallejo', 'model-color', 'Flat Red', '70.957', 'acrylic', '#A12B28', 'Paint Commons · current · vallejo-catalogue-2026', '21292bf8-7fe4-42f4-99d1-ebd6e1c68818'),
    ('vallejo', 'model-color', 'Flat Yellow', '70.953', 'acrylic', '#F5B934', 'Paint Commons · current · vallejo-catalogue-2026', '9b062886-3920-496b-af27-1fa8773c10b5'),
    ('vallejo', 'model-color', 'French Mirage Blue', '70.900', 'acrylic', '#5F6772', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e42ca26b-1df7-4edd-9097-9fa041fca239'),
    ('vallejo', 'model-color', 'Ger. Fieldgrey WWII', '70.830', 'acrylic', '#565139', 'Paint Commons · current · vallejo-catalogue-2026', '1c45c20d-e5c1-44f0-a248-672f7eb1a7fe'),
    ('vallejo', 'model-color', 'Germ. Beige WWII', '70.821', 'acrylic', '#776950', 'Paint Commons · current · vallejo-catalogue-2026', '118e3d8f-ce60-42c5-9a71-e0e928893c6e'),
    ('vallejo', 'model-color', 'German Grey', '70.995', 'acrylic', '#2D2D2B', 'Paint Commons · current · vallejo-catalogue-2026', '7dd206c4-4089-4bbb-b173-a3eb7f9b96b3'),
    ('vallejo', 'model-color', 'German Orange', '70.805', 'acrylic', '#BB6255', 'Paint Commons · current · vallejo-catalogue-2026', '85b8d507-9146-46d0-9cd7-e8be59421dcf'),
    ('vallejo', 'model-color', 'German Tank Crew', '70.759', 'acrylic', '#524A3D', 'Paint Commons · current · vallejo-catalogue-2026', '98ac487f-7afa-4c57-ad62-731ce1cc8ac4'),
    ('vallejo', 'model-color', 'German Uniform', '70.920', 'acrylic', '#434E42', 'Paint Commons · current · vallejo-catalogue-2026', '8f04eaaa-5112-4f0f-b02d-b86996b72499'),
    ('vallejo', 'model-color', 'German Yellow', '70.806', 'acrylic', '#CDB65E', 'Paint Commons · current · vallejo-catalogue-2026', '8c0743a4-563d-4f0f-8a79-ecbd77149562'),
    ('vallejo', 'model-color', 'Gloss Black', '70.861', 'acrylic', '#241D1F', 'Paint Commons · current · vallejo-catalogue-2026', '44178a25-f06f-4765-b411-1ab17d8fa7c8'),
    ('vallejo', 'model-color', 'Gloss White', '70.842', 'acrylic', '#F5F3F4', 'Paint Commons · discontinued · arcturus-miniature-paints', '04bc1dfa-eb41-455b-a5b8-ee6e260338bb'),
    ('vallejo', 'model-color', 'Gold Brown', '70.877', 'acrylic', '#BE863C', 'Paint Commons · current · vallejo-catalogue-2026', 'e4d8ba16-3bc4-42d7-a4c4-d11e7336631b'),
    ('vallejo', 'model-color', 'Golden Olive', '70.857', 'acrylic', '#808145', 'Paint Commons · discontinued · arcturus-miniature-paints', '03858d52-5106-418a-9cc2-94d6ba3c1fa5')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'model-color', 'Golden Yellow', '70.948', 'acrylic', '#F7A833', 'Paint Commons · current · vallejo-catalogue-2026', '7ca47a28-cb52-4592-8224-5bd233976649'),
    ('vallejo', 'model-color', 'Green Brown', '70.879', 'acrylic', '#816C30', 'Paint Commons · current · vallejo-catalogue-2026', '47978ca9-1601-4a18-8962-676ced5d90a6'),
    ('vallejo', 'model-color', 'Green Fluorescent', '70.737', 'acrylic', '#A8C958', 'Paint Commons · discontinued · arcturus-miniature-paints', '2e7a0190-1e5e-4d01-92d9-460aa9025939'),
    ('vallejo', 'model-color', 'Green Grey', '70.886', 'acrylic', '#64624E', 'Paint Commons · current · vallejo-catalogue-2026', '137e4cf5-dd0b-4551-9e1a-9f44e171902f'),
    ('vallejo', 'model-color', 'Green Ochre', '70.914', 'acrylic', '#A07E36', 'Paint Commons · current · vallejo-catalogue-2026', 'c09f8403-ebde-422e-bb71-bce39c2588d4'),
    ('vallejo', 'model-color', 'Green Sky', '70.974', 'acrylic', '#789064', 'Paint Commons · current · vallejo-catalogue-2026', 'cf6c9b5c-9a43-4576-ac64-fb8bc990bb6c'),
    ('vallejo', 'model-color', 'Green Yellow', '70.881', 'acrylic', '#6E653C', 'Paint Commons · current · vallejo-catalogue-2026', 'ceb1cbba-f94e-4852-8a48-079c049c52e4'),
    ('vallejo', 'model-color', 'Grey Blue', '70.943', 'acrylic', '#596D84', 'Paint Commons · current · vallejo-catalogue-2026', 'daa0d7b3-8dfe-4a88-9af5-328ed7093ffe'),
    ('vallejo', 'model-color', 'Grey Brown', '70.762', 'acrylic', '#5B4922', 'Paint Commons · current · vallejo-catalogue-2026', '3d5ae64d-ba17-4655-9ea0-5a227ef86041'),
    ('vallejo', 'model-color', 'Grey Green', '70.866', 'acrylic', '#423E3D', 'Paint Commons · current · vallejo-catalogue-2026', '972e9b26-2175-47cc-ba82-2fffbe92c71f'),
    ('vallejo', 'model-color', 'Gunship Green', '70.895', 'acrylic', '#4B5740', 'Paint Commons · current · vallejo-catalogue-2026', '80e5c758-80c1-4ce3-9c91-e7150155218a'),
    ('vallejo', 'model-color', 'Hull Red', '70.985', 'acrylic', '#5D3837', 'Paint Commons · current · vallejo-catalogue-2026', 'd91f3473-39ab-4051-a184-8d5a96ee3cf8'),
    ('vallejo', 'model-color', 'Ice Yellow', '70.858', 'acrylic', '#ECCF6F', 'Paint Commons · current · vallejo-catalogue-2026', 'a2c3fa30-6637-48f4-8a69-a7059717c81b'),
    ('vallejo', 'model-color', 'Infantry Blue', '70.752', 'acrylic', '#25202B', 'Paint Commons · current · vallejo-catalogue-2026', '00b954a7-e985-4bc8-8196-1aecd857862e'),
    ('vallejo', 'model-color', 'Intermediate Blue', '70.903', 'acrylic', '#646D76', 'Paint Commons · discontinued · arcturus-miniature-paints', '6aabb1d3-ea9d-4a34-8016-b71ebf3059e2'),
    ('vallejo', 'model-color', 'Intermediate Green', '70.891', 'acrylic', '#506642', 'Paint Commons · current · vallejo-catalogue-2026', '449de856-46c6-4d56-9196-04f8c9a93c2b'),
    ('vallejo', 'model-color', 'Iraqi Sand', '70.819', 'acrylic', '#B4925D', 'Paint Commons · current · vallejo-catalogue-2026', 'a1d29202-9a18-4b44-a03c-cb65db7d94e7'),
    ('vallejo', 'model-color', 'Ivory', '70.918', 'acrylic', '#EAE2D1', 'Paint Commons · current · vallejo-catalogue-2026', '574d7d77-2ddc-435a-8c36-86d038ed9620'),
    ('vallejo', 'model-color', 'Japan. Unif. WWII', '70.923', 'acrylic', '#9E8029', 'Paint Commons · current · vallejo-catalogue-2026', 'b7166dc2-dee8-47cb-a7e0-187fa58f62a0'),
    ('vallejo', 'model-color', 'Khaki', '70.988', 'acrylic', '#786438', 'Paint Commons · current · vallejo-catalogue-2026', 'f9117c49-54fc-4209-a00b-74c303d28e94'),
    ('vallejo', 'model-color', 'Khaki Grey', '70.880', 'acrylic', '#7C6238', 'Paint Commons · current · vallejo-catalogue-2026', '7f060416-fb15-4eb3-9cd0-618c1cc694fc'),
    ('vallejo', 'model-color', 'Lavender Grey', '70.774', 'acrylic', '#7E6E6E', 'Paint Commons · current · vallejo-catalogue-2026', '05673cdb-8383-41af-afb8-df76a7a594b8'),
    ('vallejo', 'model-color', 'Leather Brown', '70.871', 'acrylic', '#584335', 'Paint Commons · current · vallejo-catalogue-2026', '1339da11-2ebd-418d-aca4-8d2af2e7651b'),
    ('vallejo', 'model-color', 'Lemon Yellow', '70.952', 'acrylic', '#E5D102', 'Paint Commons · current · vallejo-catalogue-2026', '7747782a-5132-48a1-93c2-b0b665e4f8cf'),
    ('vallejo', 'model-color', 'Light Blue Green', '70.753', 'acrylic', '#0097A4', 'Paint Commons · current · vallejo-catalogue-2026', '6e385045-1d3c-414b-a7d2-28b14540670f'),
    ('vallejo', 'model-color', 'Light Brown', '70.929', 'acrylic', '#A05A31', 'Paint Commons · current · vallejo-catalogue-2026', '44e24d31-5cad-4c13-abdd-0ba441a79a2b'),
    ('vallejo', 'model-color', 'Light Emerald', '70.755', 'acrylic', '#007B72', 'Paint Commons · current · vallejo-catalogue-2026', '9a9c08b3-886d-43b7-a235-e914065bcafa'),
    ('vallejo', 'model-color', 'Light Flesh', '70.928', 'acrylic', '#F2D3B7', 'Paint Commons · current · vallejo-catalogue-2026', '9d767c33-420f-4cec-9c6d-59009162a992'),
    ('vallejo', 'model-color', 'Light Green', '70.942', 'acrylic', '#007943', 'Paint Commons · discontinued · arcturus-miniature-paints', '332be3f4-db8f-4bef-a59b-c9ccb35ed214'),
    ('vallejo', 'model-color', 'Light Green Blue', '70.972', 'acrylic', '#86958D', 'Paint Commons · current · vallejo-catalogue-2026', 'bcc8b9a4-6e72-4fa2-b7a3-6ae7cf5cd371'),
    ('vallejo', 'model-color', 'Light Green Grey', '70.971', 'acrylic', '#B4B5AB', 'Paint Commons · current · vallejo-catalogue-2026', 'd00189d5-f365-49c0-9251-d8f097e2f96d'),
    ('vallejo', 'model-color', 'Light Grey', '70.990', 'acrylic', '#8E9193', 'Paint Commons · current · vallejo-catalogue-2026', '3cb5049e-b4b4-4418-b684-fe4ff562bcc6'),
    ('vallejo', 'model-color', 'Light Mud', '70.760', 'acrylic', '#79755A', 'Paint Commons · current · vallejo-catalogue-2026', 'd392b25d-163d-4945-ba86-0c11675709ba'),
    ('vallejo', 'model-color', 'Light Orange', '70.911', 'acrylic', '#ED7225', 'Paint Commons · current · vallejo-catalogue-2026', '7754d617-3075-41c4-b90a-bc97ea056178'),
    ('vallejo', 'model-color', 'Light Pink', '70.748', 'acrylic', '#E08DA2', 'Paint Commons · current · vallejo-catalogue-2026', 'd2250172-7a52-4b53-888e-3b36469292ec'),
    ('vallejo', 'model-color', 'Light Sea Grey', '70.973', 'acrylic', '#A1B1B1', 'Paint Commons · discontinued · arcturus-miniature-paints', '3dc8f651-024e-4b1c-bf4d-86a9264751db'),
    ('vallejo', 'model-color', 'Light Turquoise', '70.840', 'acrylic', '#00688B', 'Paint Commons · current · vallejo-catalogue-2026', 'b872f160-283f-46b6-9e26-9e96040db66a'),
    ('vallejo', 'model-color', 'Light Violet', '70.750', 'acrylic', '#A793BA', 'Paint Commons · current · vallejo-catalogue-2026', '144b5590-31dd-4deb-9fc3-24282309f208'),
    ('vallejo', 'model-color', 'Light Yellow', '70.949', 'acrylic', '#F7D345', 'Paint Commons · current · vallejo-catalogue-2026', '075ddc09-f50e-42a4-a88f-c776022079eb'),
    ('vallejo', 'model-color', 'Lime Green', '70.827', 'acrylic', '#7C9334', 'Paint Commons · current · vallejo-catalogue-2026', 'b274185f-0528-44ee-be90-82431a231a78'),
    ('vallejo', 'model-color', 'London Grey', '70.836', 'acrylic', '#686261', 'Paint Commons · current · vallejo-catalogue-2026', '23499501-4609-45a9-8b42-42017d88b8cb'),
    ('vallejo', 'model-color', 'Luftwaffe Green', '70.823', 'acrylic', '#373E24', 'Paint Commons · current · vallejo-catalogue-2026', '8b3f6018-bbef-407e-bc38-7cabd021e070'),
    ('vallejo', 'model-color', 'Luftwaffe Uniform', '70.816', 'acrylic', '#44414B', 'Paint Commons · current · vallejo-catalogue-2026', '7a60dcec-ade7-4d21-8317-e25676ad1d2d'),
    ('vallejo', 'model-color', 'Magenta', '70.945', 'acrylic', '#902F54', 'Paint Commons · current · vallejo-catalogue-2026', '4acbab15-86cd-4113-96c1-f030fed2206f'),
    ('vallejo', 'model-color', 'Magenta Fluorescent', '70.735', 'acrylic', '#E6418D', 'Paint Commons · discontinued · arcturus-miniature-paints', '1b9d2f53-3a51-4b4d-b516-c23534e47b13'),
    ('vallejo', 'model-color', 'Mahogany Brown', '70.846', 'acrylic', '#784D47', 'Paint Commons · current · vallejo-catalogue-2026', 'b2e51d3b-bbc3-462f-9d94-8023584cb87a'),
    ('vallejo', 'model-color', 'Mahogany Ink', '70.828', 'acrylic', '#664540', 'Paint Commons · current · vallejo-catalogue-2026', '7e2bd715-a3f5-4daa-adbc-4a2621ea0652'),
    ('vallejo', 'model-color', 'Medium Blue', '70.963', 'acrylic', '#16416D', 'Paint Commons · current · vallejo-catalogue-2026', '78416874-6db0-476b-a4b4-24bd5e669444'),
    ('vallejo', 'model-color', 'Medium Brown', '70.826', 'acrylic', '#5B463B', 'Paint Commons · current · vallejo-catalogue-2026', '74279af2-1d29-46c6-9fab-48e0d2d675c5'),
    ('vallejo', 'model-color', 'Medium Fleshtone', '70.860', 'wash', '#B0793E', 'Paint Commons · current · vallejo-catalogue-2026', '9ee40f06-3127-415d-8b4c-41ea3dbf03b0'),
    ('vallejo', 'model-color', 'Medium Grey', '70.987', 'acrylic', '#857258', 'Paint Commons · current · vallejo-catalogue-2026', '9614a409-ad3d-4276-b96c-046d0b2e34c7'),
    ('vallejo', 'model-color', 'Medium Grey Blue', '70.772', 'acrylic', '#769C93', 'Paint Commons · current · vallejo-catalogue-2026', '6979e2c0-bcc1-4637-b548-8f3be87693d4'),
    ('vallejo', 'model-color', 'Medium Olive', '70.850', 'acrylic', '#3F4D30', 'Paint Commons · current · vallejo-catalogue-2026', 'ef37bf01-dcac-4216-ab6e-19bc4309c938'),
    ('vallejo', 'model-color', 'Medium Sea Grey', '70.870', 'acrylic', '#7C7B7A', 'Paint Commons · current · vallejo-catalogue-2026', 'c7c3e8bb-ba89-4a82-94ae-30a13c5d76ca'),
    ('vallejo', 'model-color-metallic', 'Brass', '70.801', 'metallic', '#8D6A4B', 'Paint Commons · current · vallejo-catalogue-2026', '51a17d66-5a3f-480b-9846-2938c695573d'),
    ('vallejo', 'model-color-metallic', 'Bronze', '70.998', 'metallic', '#80684B', 'Paint Commons · current · vallejo-catalogue-2026', 'd43f4092-2eb8-4985-a53c-18c54a441e89'),
    ('vallejo', 'model-color-metallic', 'Copper', '70.999', 'metallic', '#A26957', 'Paint Commons · current · vallejo-catalogue-2026', '111f0ec1-18d8-4257-88b8-ec9752a2e3ac'),
    ('vallejo', 'model-color-metallic', 'Gold', '70.996', 'metallic', '#B89360', 'Paint Commons · current · vallejo-catalogue-2026', '6d77618a-1659-4352-be0b-6ce69da310f9'),
    ('vallejo', 'model-color-metallic', 'Gunmetal', '70.863', 'metallic', '#605456', 'Paint Commons · current · vallejo-catalogue-2026', '4018fc0d-4577-41aa-90c6-a7eccab1f87e'),
    ('vallejo', 'model-color-metallic', 'Gunmetal Blue', '70.800', 'metallic', '#58525D', 'Paint Commons · current · vallejo-catalogue-2026', 'df7861c9-1cd4-4095-93aa-480d3987c8b4'),
    ('vallejo', 'model-color-metallic', 'Natural Steel', '70.864', 'metallic', '#857E82', 'Paint Commons · current · vallejo-catalogue-2026', '6d69d863-839f-440c-8c7b-9ca38c79744d'),
    ('vallejo', 'model-color-metallic', 'Oily Steel', '70.865', 'metallic', '#786C6E', 'Paint Commons · current · vallejo-catalogue-2026', '744ec391-9cac-41eb-8af1-d421e2118960'),
    ('vallejo', 'model-color-metallic', 'Old Gold', '70.878', 'metallic', '#806448', 'Paint Commons · current · vallejo-catalogue-2026', 'b72c6a0f-8fe3-48f2-9d12-4ac9444af5db'),
    ('vallejo', 'model-color-metallic', 'Silver', '70.997', 'metallic', '#B5B2B1', 'Paint Commons · current · vallejo-catalogue-2026', '51448e2b-af64-45bb-ad99-d72c307b1440'),
    ('vallejo', 'model-color', 'Middle Stone', '70.882', 'acrylic', '#927E40', 'Paint Commons · current · vallejo-catalogue-2026', '6af2edce-87da-4268-8a94-c8383c51abfb'),
    ('vallejo', 'model-color', 'Military Green', '70.975', 'acrylic', '#434233', 'Paint Commons · current · vallejo-catalogue-2026', '2854b336-3253-4feb-8bed-f002e18a0043'),
    ('vallejo', 'model-color', 'Military Yellow', '70.764', 'acrylic', '#927625', 'Paint Commons · current · vallejo-catalogue-2026', '0e0a3237-4738-4ad8-aced-0edb8b110cef'),
    ('vallejo', 'model-color', 'Mustard Brown', '70.769', 'acrylic', '#9E7249', 'Paint Commons · current · vallejo-catalogue-2026', '55e522c3-74dd-48fa-aff0-763dc8201181'),
    ('vallejo', 'model-color', 'Natural Wood Grain', '70.834', 'acrylic', '#EAA432', 'Paint Commons · discontinued · arcturus-miniature-paints', '03199d59-8d1f-4125-80b4-ac620e204698'),
    ('vallejo', 'model-color', 'Neutral Grey', '70.992', 'acrylic', '#60605F', 'Paint Commons · current · vallejo-catalogue-2026', '8d8564fd-467e-4208-bc3e-6bf2b46d2c7c'),
    ('vallejo', 'model-color', 'New Wood', '70.770', 'acrylic', '#89603B', 'Paint Commons · current · vallejo-catalogue-2026', '7fcaae71-dbfa-48a5-b8b4-320de2671245'),
    ('vallejo', 'model-color', 'Ochre Brown', '70.856', 'acrylic', '#AA793D', 'Paint Commons · current · vallejo-catalogue-2026', 'd959d742-ff34-4ce8-8cf8-3ed1d661f674'),
    ('vallejo', 'model-color', 'Off-White', '70.820', 'acrylic', '#F4EDE6', 'Paint Commons · current · vallejo-catalogue-2026', '87fbb874-b1ac-494e-b27f-30c9772f34ee'),
    ('vallejo', 'model-color', 'Old Rose', '70.944', 'acrylic', '#BC6E6F', 'Paint Commons · current · vallejo-catalogue-2026', 'd704a6da-fdfb-46b6-aa57-24eb69857484'),
    ('vallejo', 'model-color', 'Old Wood', '70.761', 'acrylic', '#816C53', 'Paint Commons · current · vallejo-catalogue-2026', 'a20896fa-cfd1-4b03-bbef-7e0e1f7f91a7'),
    ('vallejo', 'model-color', 'Olive Brown', '70.889', 'acrylic', '#3F3127', 'Paint Commons · current · vallejo-catalogue-2026', 'c80dd0cb-001a-433b-a99f-ba93b2983e08'),
    ('vallejo', 'model-color', 'Olive Green', '70.967', 'acrylic', '#4F6237', 'Paint Commons · current · vallejo-catalogue-2026', 'e8b732dc-b589-49f0-88fc-a6ed4c8348fe'),
    ('vallejo', 'model-color', 'Olive Grey', '70.888', 'acrylic', '#41402C', 'Paint Commons · current · vallejo-catalogue-2026', '954412d2-98f4-45dd-8358-ae34307084bf'),
    ('vallejo', 'model-color', 'Orange Brown', '70.981', 'acrylic', '#AC623A', 'Paint Commons · current · vallejo-catalogue-2026', '42b939a7-6daf-4fb5-9ea6-c4d9d52aa937'),
    ('vallejo', 'model-color', 'Orange Fluorescent', '70.733', 'acrylic', '#E86016', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f4cdb051-d1ba-4b6a-9641-334aea6a6c70')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'model-color', 'Orange Ochre', '70.824', 'acrylic', '#AA8136', 'Paint Commons · current · vallejo-catalogue-2026', '574d5002-98a3-4fe2-8929-ab45eac26d60'),
    ('vallejo', 'model-color', 'Orange Red', '70.910', 'acrylic', '#DC4319', 'Paint Commons · discontinued · arcturus-miniature-paints', '72aa8db4-60ac-4e02-a864-6c170730ace0'),
    ('vallejo', 'model-color', 'Oxford Blue', '70.807', 'acrylic', '#3D3853', 'Paint Commons · current · vallejo-catalogue-2026', '250d5209-7872-48eb-8cbe-505dfd2dd6d8'),
    ('vallejo', 'model-color', 'Pacifi c Green', '70.757', 'acrylic', '#576F63', 'Paint Commons · current · vallejo-catalogue-2026', 'c74c4e87-e044-4b5b-8746-1f175302f917'),
    ('vallejo', 'model-color', 'Pale Blue', '70.906', 'acrylic', '#8FA2A6', 'Paint Commons · current · vallejo-catalogue-2026', 'f9974a91-6cb7-4745-a6e1-927d06250167'),
    ('vallejo', 'model-color', 'Pale Brown', '70.825', 'acrylic', '#9F8273', 'Paint Commons · current · vallejo-catalogue-2026', '3d5fb014-3bc5-4423-8493-e2b7d973ce7a'),
    ('vallejo', 'model-color', 'Pale Grey Blue', '70.907', 'acrylic', '#A7B4B4', 'Paint Commons · current · vallejo-catalogue-2026', '0b2b6e50-509d-400a-a684-394eb3bdd0d1'),
    ('vallejo', 'model-color', 'Pale Sand', '70.837', 'acrylic', '#E3C28D', 'Paint Commons · current · vallejo-catalogue-2026', '1a02cdde-0f16-4b20-a66b-fcde75aa4552'),
    ('vallejo', 'model-color', 'Park Green Flat', '70.969', 'acrylic', '#1E634A', 'Paint Commons · current · vallejo-catalogue-2026', '0086bef2-c1db-471d-84b4-5e136dea0f1f'),
    ('vallejo', 'model-color', 'Pastel Blue', '70.901', 'acrylic', '#5F7A91', 'Paint Commons · current · vallejo-catalogue-2026', 'd10b6938-5c9e-4f06-95a6-49345f34658a'),
    ('vallejo', 'model-color', 'Pastel Green', '70.885', 'acrylic', '#94966E', 'Paint Commons · current · vallejo-catalogue-2026', 'd712a86a-312c-4da4-b014-981d047c9029'),
    ('vallejo', 'model-color', 'Pink', '70.958', 'acrylic', '#B14E7B', 'Paint Commons · current · vallejo-catalogue-2026', '742d63ae-169d-4ce1-855a-c6f504b6379d'),
    ('vallejo', 'model-color', 'Prussian Blue', '70.965', 'acrylic', '#38405D', 'Paint Commons · current · vallejo-catalogue-2026', 'f9bebf5d-f4fa-4c05-81e0-762b5ba709d3'),
    ('vallejo', 'model-color', 'Purple', '70.959', 'acrylic', '#523052', 'Paint Commons · current · vallejo-catalogue-2026', '603e1c39-b995-4945-9278-9346057b83d2'),
    ('vallejo', 'model-color', 'Red', '70.926', 'acrylic', '#7A2725', 'Paint Commons · current · vallejo-catalogue-2026', '39a95d32-b7cc-4db9-8764-b9b488e472eb'),
    ('vallejo', 'model-color', 'Red Leather', '70.818', 'acrylic', '#955338', 'Paint Commons · current · vallejo-catalogue-2026', 'ec3dc01b-1b64-4d34-975d-df4300e94e04'),
    ('vallejo', 'model-color', 'Refractive Green', '70.890', 'acrylic', '#454833', 'Paint Commons · current · vallejo-catalogue-2026', 'a72a4c95-0680-4609-a02e-91c0c5964634'),
    ('vallejo', 'model-color', 'Royal Blue', '70.809', 'acrylic', '#1A427D', 'Paint Commons · current · vallejo-catalogue-2026', '2f56027c-4a0a-4a1f-aca9-c29dc118c0a5'),
    ('vallejo', 'model-color', 'Royal Purple', '70.810', 'acrylic', '#4A2640', 'Paint Commons · current · vallejo-catalogue-2026', '6b60456c-b827-4dcd-b7cb-3652083be15d'),
    ('vallejo', 'model-color', 'Russian Unif. WWII', '70.924', 'acrylic', '#545235', 'Paint Commons · current · vallejo-catalogue-2026', 'a69e8e53-a1fb-4241-98b5-1c2eeb13a473'),
    ('vallejo', 'model-color', 'Saddle Brown', '70.940', 'acrylic', '#8B645B', 'Paint Commons · current · vallejo-catalogue-2026', '826d0950-2041-4b55-a45c-78ddb63b0ace'),
    ('vallejo', 'model-color', 'Salmon Rose', '70.835', 'acrylic', '#E18E7B', 'Paint Commons · current · vallejo-catalogue-2026', '6bac13fb-5209-407f-9cbd-ecf483d36c5b'),
    ('vallejo', 'model-color', 'Sand Yellow', '70.916', 'acrylic', '#EABF54', 'Paint Commons · current · vallejo-catalogue-2026', '177eb1d9-d29f-44ee-93ef-7f30bd4f74f3'),
    ('vallejo', 'model-color', 'Scarlet', '70.817', 'acrylic', '#C13D2E', 'Paint Commons · current · vallejo-catalogue-2026', '75bd2b4e-024f-4372-9650-d6a13839ff51'),
    ('vallejo', 'model-color', 'Silver Grey', '70.883', 'acrylic', '#D7CFC5', 'Paint Commons · current · vallejo-catalogue-2026', 'cb0c5e77-2c84-4907-a906-8a6b42b35bcc'),
    ('vallejo', 'model-color', 'Sky Blue', '70.961', 'acrylic', '#74B7D0', 'Paint Commons · current · vallejo-catalogue-2026', '7f29635a-a54e-4a41-9cdc-f75a5cffbef5'),
    ('vallejo', 'model-color', 'Sky Grey', '70.989', 'acrylic', '#A8A9AB', 'Paint Commons · current · vallejo-catalogue-2026', 'd48f7e41-570c-469c-a70d-b6a4ed8f90d6'),
    ('vallejo', 'model-color', 'Smoke Ink', '70.939', 'acrylic', '#5C4844', 'Paint Commons · current · vallejo-catalogue-2026', 'ad7625b5-3a91-49e2-bb6e-7adfb2ea16bd'),
    ('vallejo', 'model-color', 'Splinter Green', '70.756', 'acrylic', '#446441', 'Paint Commons · current · vallejo-catalogue-2026', '311a8d5c-d5cc-4415-877b-7fcfc2523de6'),
    ('vallejo', 'model-color', 'Stone Grey', '70.884', 'acrylic', '#897C63', 'Paint Commons · current · vallejo-catalogue-2026', '13f0f9f2-548f-4a9f-897e-c3d1bc73f3e4'),
    ('vallejo', 'model-color', 'Sunny Skin Tone', '70.845', 'wash', '#EB9645', 'Paint Commons · current · vallejo-catalogue-2026', '04b0391e-6bc4-4d03-be8e-fd5a1182005f'),
    ('vallejo', 'model-color', 'Sunset Red', '70.802', 'acrylic', '#BE2A4A', 'Paint Commons · current · vallejo-catalogue-2026', 'a7578bd3-cc49-479c-861a-2a9036608695'),
    ('vallejo', 'model-color', 'Tan Earth', '70.874', 'acrylic', '#977557', 'Paint Commons · current · vallejo-catalogue-2026', 'a5fbb193-0902-47ea-84cc-bc39c079737c'),
    ('vallejo', 'model-color', 'Tan Glaze', '70.831', 'acrylic', '#D59335', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e13a6a96-1062-47e9-bd33-14405b5fc799'),
    ('vallejo', 'model-color', 'Tan Yellow', '70.912', 'acrylic', '#C19B6E', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b2fb3956-f844-4848-ac5d-31c49244d0d3'),
    ('vallejo', 'model-color', 'Transparent Blue', '70.938', 'acrylic', '#323D5D', 'Paint Commons · discontinued · arcturus-miniature-paints', 'cda7afde-e486-4f0f-8587-a95526796cc5'),
    ('vallejo', 'model-color', 'Transparent Green', '70.936', 'acrylic', '#007943', 'Paint Commons · discontinued · arcturus-miniature-paints', '4b600ebd-735c-4d91-bdd7-95a2b226f394'),
    ('vallejo', 'model-color', 'Transparent Orange', '70.935', 'acrylic', '#EA651A', 'Paint Commons · discontinued · arcturus-miniature-paints', '42fe5f45-d9e4-48f5-ab5e-9998299f9d31'),
    ('vallejo', 'model-color', 'Transparent Red', '70.934', 'acrylic', '#B62336', 'Paint Commons · discontinued · arcturus-miniature-paints', 'cf17540d-b5fd-4923-aa8c-c115f7081d7c'),
    ('vallejo', 'model-color', 'Transparent Yellow', '70.937', 'acrylic', '#F7A501', 'Paint Commons · discontinued · arcturus-miniature-paints', '65618d0a-1ef9-40b6-8951-9d01956d2805'),
    ('vallejo', 'model-color', 'Turquoise', '70.966', 'acrylic', '#0D425A', 'Paint Commons · current · vallejo-catalogue-2026', '26043bc9-a4b2-47b2-a5b9-c11f942ee419'),
    ('vallejo', 'model-color', 'Ultramarine', '70.839', 'acrylic', '#2D559D', 'Paint Commons · discontinued · arcturus-miniature-paints', '697c0bda-3a19-449c-b02c-94902adb2684'),
    ('vallejo', 'model-color', 'Uniform Green', '70.922', 'acrylic', '#48542E', 'Paint Commons · current · vallejo-catalogue-2026', '70daac8d-7f88-49dc-890b-082c30a6a239'),
    ('vallejo', 'model-color', 'US Dark Green', '70.893', 'acrylic', '#4A4937', 'Paint Commons · current · vallejo-catalogue-2026', '25aa57b1-481d-4a02-af24-1a61bb5434ba'),
    ('vallejo', 'model-color', 'US Field Drab', '70.873', 'acrylic', '#816644', 'Paint Commons · current · vallejo-catalogue-2026', 'ab88c609-e886-4564-9d4c-7de65618e956'),
    ('vallejo', 'model-color', 'US Olive Drab', '70.887', 'acrylic', '#57513B', 'Paint Commons · current · vallejo-catalogue-2026', '208e8f67-982e-4975-acec-8022a0590e5e'),
    ('vallejo', 'model-color-varnish', 'Gloss Varnish', '70.510', 'varnish', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', '39e2c2b3-d50e-47be-a431-3cdacf73f527'),
    ('vallejo', 'model-color-varnish', 'Satin Varnish', '70.522', 'varnish', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', 'cea46fa1-b3c4-4f63-b39c-d776acc5fa9c'),
    ('vallejo', 'model-color', 'Verdigris Glaze', '70.832', 'acrylic', '#99D0CA', 'Paint Commons · discontinued · arcturus-miniature-paints', '2b8e27ff-fe40-474a-a38a-0031976ef5c3'),
    ('vallejo', 'model-color', 'Vermilion', '70.909', 'acrylic', '#C32928', 'Paint Commons · current · vallejo-catalogue-2026', '00937961-9c7c-453e-b2e5-6abeec42ab58'),
    ('vallejo', 'model-color', 'Violet', '70.960', 'acrylic', '#3B2B4B', 'Paint Commons · current · vallejo-catalogue-2026', '4de95a6f-6470-4868-baa0-ddd5f86f0a39'),
    ('vallejo', 'model-color', 'Violet Grey', '70.773', 'acrylic', '#5A5957', 'Paint Commons · current · vallejo-catalogue-2026', '840247c6-d58a-4e18-bd85-466c73778e6e'),
    ('vallejo', 'model-color', 'Violet Red', '70.812', 'acrylic', '#63343E', 'Paint Commons · current · vallejo-catalogue-2026', 'f27da187-81ce-4f1c-a388-eafb26ff8933'),
    ('vallejo', 'model-color', 'White', '70.951', 'acrylic', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', '01b0b6a0-9a31-49ce-833c-e97822f1b1ea'),
    ('vallejo', 'model-color', 'White Glaze', '70.853', 'acrylic', '#F4F4F6', 'Paint Commons · discontinued · arcturus-miniature-paints', '8543d730-8a48-48e9-9e8d-e279c88b325d'),
    ('vallejo', 'model-color', 'White Grey', '70.993', 'acrylic', '#E4DFDE', 'Paint Commons · current · vallejo-catalogue-2026', '2c403cbd-a396-4afb-a254-d83debb3e18b'),
    ('vallejo', 'model-color', 'Yellow Fluorescent', '70.730', 'acrylic', '#EFE641', 'Paint Commons · discontinued · arcturus-miniature-paints', '8b0ff260-3aea-4719-abfc-417ec229bdd5'),
    ('vallejo', 'model-color', 'Yellow Green', '70.954', 'acrylic', '#DDDD25', 'Paint Commons · current · vallejo-catalogue-2026', 'fe548966-228d-4d35-aa16-a0dc4dd87249'),
    ('vallejo', 'model-color', 'Yellow Ochre', '70.913', 'acrylic', '#DEAA46', 'Paint Commons · current · vallejo-catalogue-2026', '9ee12c3e-7e62-4667-b526-df3bda8eaae2'),
    ('vallejo', 'model-color', 'Yellow Olive', '70.892', 'acrylic', '#373A30', 'Paint Commons · current · vallejo-catalogue-2026', '972f126e-57d8-4430-a9c6-eaa296b22c55'),
    ('vallejo', 'nocturna-models', 'Amethyst', '74.027', 'acrylic', '#702A81', 'Paint Commons · discontinued · arcturus-miniature-paints', '9ce3fd14-8737-4ad3-944c-fc4196bc8799'),
    ('vallejo', 'nocturna-models', 'Base Flesh', '74.004', 'acrylic', '#846759', 'Paint Commons · discontinued · arcturus-miniature-paints', '501fd0ad-55fc-40d6-b2bc-b45445b4ff7e'),
    ('vallejo', 'nocturna-models', 'Blueberry', '74.031', 'acrylic', '#6C75B8', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd34eb73f-b364-4cf7-82a8-dab11d05b197'),
    ('vallejo', 'nocturna-models', 'Burned Flesh', '74.002', 'acrylic', '#614746', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f79dcf6c-e011-4eef-8946-1855be116e0c'),
    ('vallejo', 'nocturna-models', 'Chalice Red', '74.017', 'acrylic', '#45384C', 'Paint Commons · discontinued · arcturus-miniature-paints', '2f5fe91c-cc30-4055-bfcb-2425a0d95cbb'),
    ('vallejo', 'nocturna-models', 'Cold Flesh', '74.014', 'acrylic', '#838591', 'Paint Commons · discontinued · arcturus-miniature-paints', '8bbd110f-4ee3-45cb-9198-078f17b3432f'),
    ('vallejo', 'nocturna-models', 'Crimson', '74.018', 'acrylic', '#65263E', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd5b625ad-1d01-44c2-836f-dba5d4e7a0c8'),
    ('vallejo', 'nocturna-models', 'Deep Forest Skin', '74.009', 'acrylic', '#3E4A4A', 'Paint Commons · discontinued · arcturus-miniature-paints', '3f86f603-709f-4f52-a390-889e6c1fe8c1'),
    ('vallejo', 'nocturna-models', 'Devil Red', '74.019', 'acrylic', '#921251', 'Paint Commons · discontinued · arcturus-miniature-paints', '2a3ac23e-de98-4833-9dc9-cf4b36ea1f3f'),
    ('vallejo', 'nocturna-models', 'Fairy Flesh', '74.007', 'acrylic', '#F5AC89', 'Paint Commons · discontinued · arcturus-miniature-paints', '76a90ec3-9387-4118-aaee-47e0de785c3f'),
    ('vallejo', 'nocturna-models', 'Fire Flame', '74.024', 'acrylic', '#C41F3D', 'Paint Commons · discontinued · arcturus-miniature-paints', '087a8152-6134-45f5-8709-f96a02b03991'),
    ('vallejo', 'nocturna-models', 'Forest Skin', '74.013', 'acrylic', '#867562', 'Paint Commons · discontinued · arcturus-miniature-paints', '66af3ccc-ca93-4fc9-8b4d-c439923a0763'),
    ('vallejo', 'nocturna-models', 'Frozen Flesh', '74.010', 'acrylic', '#57555B', 'Paint Commons · discontinued · arcturus-miniature-paints', '7135f483-bf46-48af-950f-f195f5a4cf2f'),
    ('vallejo', 'nocturna-models', 'Highlight Skin', '74.008', 'acrylic', '#F0D4BE', 'Paint Commons · discontinued · arcturus-miniature-paints', '7618458b-70ec-4bd6-8ba6-e28e76ea3525'),
    ('vallejo', 'nocturna-models', 'Imperial Purple', '74.025', 'acrylic', '#4E2D79', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ab0b69e8-f8ad-485f-8745-4d9df4ce2bbd'),
    ('vallejo', 'nocturna-models', 'Inferno Red', '74.022', 'acrylic', '#DD323A', 'Paint Commons · discontinued · arcturus-miniature-paints', '0790bd97-2dfa-463f-8f96-0d95773d940c'),
    ('vallejo', 'nocturna-models', 'Lipstick', '74.029', 'acrylic', '#82125A', 'Paint Commons · discontinued · arcturus-miniature-paints', '6d5f5233-6517-4bd4-b75d-25062351979e'),
    ('vallejo', 'nocturna-models', 'Magenta Blood', '74.021', 'acrylic', '#AA2038', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ef35bd75-431e-47b7-bdc8-160078aedbd2'),
    ('vallejo', 'nocturna-models', 'Malefic Flesh', '74.012', 'acrylic', '#696061', 'Paint Commons · discontinued · arcturus-miniature-paints', 'eaa662b5-bf24-4ea9-b5cc-fe65cce3706d'),
    ('vallejo', 'nocturna-models', 'Medium Flesh', '74.005', 'acrylic', '#E98877', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f3eab765-27c2-467f-b8ee-e44066e36da5')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'nocturna-models', 'Natural Flesh', '74.006', 'acrylic', '#C0947B', 'Paint Commons · discontinued · arcturus-miniature-paints', '20fbced0-5725-4640-9106-1d9a5dc831e8'),
    ('vallejo', 'nocturna-models', 'Nocturna Shadow', '74.001', 'acrylic', '#434646', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ab68e484-d954-4786-ac46-56594902f837'),
    ('vallejo', 'nocturna-models', 'Orchid Light', '74.032', 'acrylic', '#9E9CCD', 'Paint Commons · discontinued · arcturus-miniature-paints', '6eb02f37-95bb-4db0-a8ce-4b86756ed9cc'),
    ('vallejo', 'nocturna-models', 'Pale Flesh', '74.015', 'acrylic', '#B0A39A', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b8e4af4c-78af-490f-bd34-dc84e4b54f6c'),
    ('vallejo', 'nocturna-models', 'Purple Hex', '74.026', 'acrylic', '#6A297F', 'Paint Commons · discontinued · arcturus-miniature-paints', '58bae98a-4c55-4787-bb09-67eb2d8aace6'),
    ('vallejo', 'nocturna-models', 'Purple Shadow', '74.011', 'acrylic', '#584852', 'Paint Commons · discontinued · arcturus-miniature-paints', '7d292b42-8c77-4b34-8011-5b04cc3f51e5'),
    ('vallejo', 'nocturna-models', 'Reddish Flesh', '74.003', 'acrylic', '#9E6569', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a678f4e6-1f4d-48ef-a9f4-454cb8693339'),
    ('vallejo', 'nocturna-models', 'Sanctuary Red', '74.020', 'acrylic', '#981937', 'Paint Commons · discontinued · arcturus-miniature-paints', '83314711-5379-4cb4-aef6-467df0ca4eba'),
    ('vallejo', 'nocturna-models', 'Violet Vamp', '74.030', 'acrylic', '#5E4D7A', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c0e2c2a4-ef96-4397-a4f7-feade27a8749'),
    ('vallejo', 'nocturna-models', 'White Flesh', '74.016', 'acrylic', '#F5D7CC', 'Paint Commons · discontinued · arcturus-miniature-paints', '54c41272-0b73-42ce-9bc4-1d06b8972daa'),
    ('vallejo', 'nocturna-models', 'Witch Purple', '74.028', 'acrylic', '#801D6D', 'Paint Commons · discontinued · arcturus-miniature-paints', '37829f41-f1eb-4314-b509-19c5dc104830'),
    ('vallejo', 'nocturna-models', 'Worn Red', '74.023', 'acrylic', '#C71E49', 'Paint Commons · discontinued · arcturus-miniature-paints', '30073fbf-a90b-49c6-bb45-e73513f3845f'),
    ('vallejo', 'panzer-aces', 'Afrikakorps Tank Crew', '70.336', 'acrylic', '#6E705B', 'Paint Commons · discontinued · arcturus-miniature-paints', '4fd64b73-b1cc-4862-90bb-74bb2334c838'),
    ('vallejo', 'panzer-aces', 'Afrikakorps Tank Crew Highlights', '70.340', 'acrylic', '#A99D75', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ab2e8107-1ceb-4bd0-ae46-dafe6749d127'),
    ('vallejo', 'panzer-aces', 'British Tank Crew', '70.317', 'acrylic', '#756D56', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a4a14fba-d38d-41d4-a61e-c84ae5772280'),
    ('vallejo', 'panzer-aces', 'British Tank Crew Highlights', '70.321', 'acrylic', '#EAC284', 'Paint Commons · discontinued · arcturus-miniature-paints', '42760255-f584-4def-843e-5c5742d6241b'),
    ('vallejo', 'panzer-aces', 'Canvas', '70.314', 'acrylic', '#6E6554', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c560115b-2f60-40f1-aa6a-46554d055b00'),
    ('vallejo', 'panzer-aces', 'Dark Mud', '70.316', 'acrylic', '#685F4E', 'Paint Commons · discontinued · arcturus-miniature-paints', '28506e13-ebe8-416b-9db5-154297a9bf07'),
    ('vallejo', 'panzer-aces', 'Dark Rubber', '70.306', 'acrylic', '#505153', 'Paint Commons · discontinued · arcturus-miniature-paints', '2c8bf28e-4dc7-4dfc-8b43-f987b2426aaf'),
    ('vallejo', 'panzer-aces', 'Dark Rust', '70.302', 'acrylic', '#4F4442', 'Paint Commons · discontinued · arcturus-miniature-paints', '7fe75b7c-a491-4013-a76d-bbc2b4bf19af'),
    ('vallejo', 'panzer-aces', 'Flesh Base', '70.341', 'acrylic', '#A4531E', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b40c62f3-3a01-458e-8faf-0cceed0d1342'),
    ('vallejo', 'panzer-aces', 'Flesh Highlights', '70.342', 'acrylic', '#FCD2A8', 'Paint Commons · discontinued · arcturus-miniature-paints', '1c751ed4-818d-4ae7-ad8b-9d451239ba22'),
    ('vallejo', 'panzer-aces', 'Flesh Shadows', '70.343', 'acrylic', '#551305', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ed4863be-fd60-49f6-a94e-361f1152ab3a'),
    ('vallejo', 'panzer-aces', 'French Tank Crew', '70.320', 'acrylic', '#756D56', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b585b599-31b1-476a-92d2-048c806051fa'),
    ('vallejo', 'panzer-aces', 'French Tank Crew Highlights', '70.324', 'acrylic', '#897C73', 'Paint Commons · discontinued · arcturus-miniature-paints', '60382177-643f-4b59-a14c-5dfd073c8ad5'),
    ('vallejo', 'panzer-aces', 'German Green Tail Light', '70.308', 'acrylic', '#3D5347', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f055ae48-f757-422a-a3dd-1cc2a8446eae'),
    ('vallejo', 'panzer-aces', 'German Red Tail Light', '70.307', 'acrylic', '#503428', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ec3a68f5-3756-4191-af09-f64e4b545088'),
    ('vallejo', 'panzer-aces', 'German Tank Crew', '70.333', 'acrylic', '#434949', 'Paint Commons · discontinued · arcturus-miniature-paints', '0e2a806f-0194-4a14-b2e8-2c31144e2e67'),
    ('vallejo', 'panzer-aces', 'German Tank Crew Highlights', '70.337', 'acrylic', '#3C2618', 'Paint Commons · discontinued · arcturus-miniature-paints', '341fe44d-4920-4293-b7d6-b2c71ced37ce'),
    ('vallejo', 'panzer-aces', 'German Tank Crew Highlights I', '70.338', 'acrylic', '#5B7572', 'Paint Commons · discontinued · arcturus-miniature-paints', '38577da8-ecdc-4452-9f1c-4c886b7b1a1e'),
    ('vallejo', 'panzer-aces', 'German Tank Crew Highlights II', '70.339', 'acrylic', '#94795E', 'Paint Commons · discontinued · arcturus-miniature-paints', '7b5805da-0645-4be8-af34-3ad78646c716'),
    ('vallejo', 'panzer-aces', 'German Tank Crew I', '70.334', 'acrylic', '#013E2C', 'Paint Commons · discontinued · arcturus-miniature-paints', '4e6ea650-c9a1-4318-a339-2b88382b265a'),
    ('vallejo', 'panzer-aces', 'German Tank Crew II', '70.335', 'acrylic', '#473C26', 'Paint Commons · discontinued · arcturus-miniature-paints', '2699d4fc-7664-417c-b46d-df951f081770'),
    ('vallejo', 'panzer-aces', 'German White Tank Crew', '70.344', 'acrylic', '#E0DFDB', 'Paint Commons · discontinued · arcturus-miniature-paints', '69eba07e-6f0f-4f75-9897-5da72f31a812'),
    ('vallejo', 'panzer-aces', 'Italian Tank Crew', '70.327', 'acrylic', '#4B461C', 'Paint Commons · discontinued · arcturus-miniature-paints', '0e522795-894d-4359-809a-1ba903a77eca'),
    ('vallejo', 'panzer-aces', 'Italian Tank Crew Highlights', '70.331', 'acrylic', '#9EB193', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ad98e9dd-e404-401d-bfd1-5832637b9f51'),
    ('vallejo', 'panzer-aces', 'Japanese Tank Crew', '70.328', 'acrylic', '#5C5632', 'Paint Commons · discontinued · arcturus-miniature-paints', 'aa4f6dfc-bf29-4f67-9017-0d2372d02e39'),
    ('vallejo', 'panzer-aces', 'Japanese Tank Crew Highlights', '70.332', 'acrylic', '#AAA391', 'Paint Commons · discontinued · arcturus-miniature-paints', '828ff339-6804-4490-bf62-864878847415'),
    ('vallejo', 'panzer-aces', 'Leather Belt', '70.312', 'acrylic', '#665249', 'Paint Commons · discontinued · arcturus-miniature-paints', '3289658f-a6be-4a12-975c-fd30c9aaa0da'),
    ('vallejo', 'panzer-aces', 'Light Mud', '70.315', 'acrylic', '#ACA37A', 'Paint Commons · discontinued · arcturus-miniature-paints', '6afefa31-32cd-49f6-9683-c191a2e0087e'),
    ('vallejo', 'panzer-aces', 'Light Rubber', '70.305', 'acrylic', '#838381', 'Paint Commons · discontinued · arcturus-miniature-paints', '14f52a5f-093f-4a33-834a-f8534e65b93c'),
    ('vallejo', 'panzer-aces', 'Light Rust', '70.301', 'acrylic', '#87431E', 'Paint Commons · discontinued · arcturus-miniature-paints', '65841f77-6590-45de-9e4d-854ef8338b1f'),
    ('vallejo', 'panzer-aces', 'New Wood', '70.311', 'acrylic', '#896545', 'Paint Commons · discontinued · arcturus-miniature-paints', '84e95a9c-d4f4-4400-8fa6-8b546c1fde81'),
    ('vallejo', 'panzer-aces', 'Old Wood', '70.310', 'acrylic', '#AD9C70', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f16a4fc9-7721-4d2c-a57d-f79c089d41c1'),
    ('vallejo', 'panzer-aces', 'Periscopes', '70.309', 'acrylic', '#3B4D5B', 'Paint Commons · discontinued · arcturus-miniature-paints', '319930a8-4fae-4c80-85f3-782d00ad78ea'),
    ('vallejo', 'panzer-aces', 'Russian Tank Crew Highlights I', '70.329', 'acrylic', '#9BABAA', 'Paint Commons · discontinued · arcturus-miniature-paints', '9b0ee58c-b8cc-4490-955d-7459430999a8'),
    ('vallejo', 'panzer-aces', 'Russian Tank Crew Highlights II', '70.330', 'acrylic', '#717538', 'Paint Commons · discontinued · arcturus-miniature-paints', '5202588f-73bd-4cfa-b669-5e67f20f7418'),
    ('vallejo', 'panzer-aces', 'Russian Tank Crew I', '70.325', 'acrylic', '#4C5D67', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd4ab6ddb-a6ca-4845-8e96-ca208dc4b453'),
    ('vallejo', 'panzer-aces', 'Russian Tank Crew II', '70.326', 'acrylic', '#6A624F', 'Paint Commons · discontinued · arcturus-miniature-paints', '5f5180b7-a8f6-42ed-a95f-24ef88207e03'),
    ('vallejo', 'panzer-aces', 'Splinter Blotches I', '70.346', 'acrylic', '#01633C', 'Paint Commons · discontinued · arcturus-miniature-paints', '23a6da24-3fc6-4c71-92d2-2463f005f660'),
    ('vallejo', 'panzer-aces', 'Splinter Blotches II', '70.347', 'acrylic', '#3C2B24', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f803f339-2995-45b4-a15f-a3596e0bd3ce'),
    ('vallejo', 'panzer-aces', 'Splinter Camouflage Base', '70.345', 'acrylic', '#9D9E98', 'Paint Commons · discontinued · arcturus-miniature-paints', '06be2d34-6550-4f72-be89-a1f813ba1d68'),
    ('vallejo', 'panzer-aces', 'Splinter Strips', '70.348', 'acrylic', '#4F684B', 'Paint Commons · discontinued · arcturus-miniature-paints', 'df63ec1f-1c25-4785-bb48-0b2d245d87c9'),
    ('vallejo', 'panzer-aces', 'Stencil', '70.313', 'acrylic', '#E0E0D8', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ec1101a7-55d8-4265-aa38-e0e7cd7bd563'),
    ('vallejo', 'panzer-aces', 'Track Primer', '70.304', 'acrylic', '#5B5652', 'Paint Commons · discontinued · arcturus-miniature-paints', '932df9cf-7ec0-431f-8f38-b4efa0b61cfd'),
    ('vallejo', 'panzer-aces', 'US Army Tank Crew', '70.318', 'acrylic', '#79684E', 'Paint Commons · discontinued · arcturus-miniature-paints', '9ba6bdda-45f2-4215-b171-d5625fffd4aa'),
    ('vallejo', 'panzer-aces', 'US Army Tank Crew Highlights', '70.322', 'acrylic', '#A99A85', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ebb48549-c66e-4f48-8272-1e94645620cc'),
    ('vallejo', 'panzer-aces', 'USMC Tank Crew', '70.319', 'acrylic', '#1D573E', 'Paint Commons · discontinued · arcturus-miniature-paints', '898bf832-da46-492e-bfda-71b48cbd2e69'),
    ('vallejo', 'panzer-aces', 'USMC Tank Crew Highlights', '70.323', 'acrylic', '#A4B2A5', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f6e225a3-2d17-491a-8f9a-2c60843ddd61'),
    ('vallejo', 'panzer-aces', 'Yellowish Rust', '70.303', 'acrylic', '#BE8B5E', 'Paint Commons · discontinued · arcturus-miniature-paints', '402c740a-61a6-4a0d-97ae-14a56e7c5b74'),
    ('vallejo', 'premium-airbrush-color', 'Basic Blue', '62.010', 'acrylic', '#0198CD', 'Paint Commons · discontinued · arcturus-miniature-paints', '343d1f30-b123-41ac-afb9-0fa49aa61cce'),
    ('vallejo', 'premium-airbrush-color', 'Basic Green', '62.013', 'acrylic', '#006E47', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b4abdcc5-7be9-4b2e-9e8c-4e6c76cf5c7d'),
    ('vallejo', 'premium-airbrush-color', 'Basic Yellow', '62.003', 'acrylic', '#FEC303', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fc65b6a9-a63c-4ea3-bc04-f1bdefe0ef1a'),
    ('vallejo', 'premium-airbrush-color', 'Black', '62.020', 'acrylic', '#010101', 'Paint Commons · discontinued · arcturus-miniature-paints', '5e4ae9ec-9cfb-4450-8581-8b672d17e95b'),
    ('vallejo', 'premium-airbrush-color', 'Blue Green', '62.012', 'acrylic', '#017574', 'Paint Commons · discontinued · arcturus-miniature-paints', '42ac391d-a628-4a7a-9b9b-ab6f6ae1bef1'),
    ('vallejo', 'premium-airbrush-color', 'Bright Red', '62.005', 'acrylic', '#9D2723', 'Paint Commons · discontinued · arcturus-miniature-paints', '50414661-d26a-482d-8f67-bdc57e14cc2c'),
    ('vallejo', 'premium-airbrush-color', 'Candy Black', '62.079', 'acrylic', '#4C413F', 'Paint Commons · discontinued · arcturus-miniature-paints', '72d8df1e-70af-40c6-9704-34f7e3944995'),
    ('vallejo', 'premium-airbrush-color', 'Candy Brown', '62.078', 'acrylic', '#CEB6AC', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd8572ae9-a164-447d-9a46-52673fe45e2b'),
    ('vallejo', 'premium-airbrush-color', 'Candy Dark Yellow', '62.072', 'acrylic', '#F8B075', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd5adec42-4a4b-492e-88da-fcba02c55b6e'),
    ('vallejo', 'premium-airbrush-color', 'Candy Magenta', '62.075', 'acrylic', '#E17EAA', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ac8503ba-d3b8-4695-bf2e-70fc8c8e574c'),
    ('vallejo', 'premium-airbrush-color', 'Candy Orange', '62.073', 'acrylic', '#F5A975', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd978bbfc-4d69-4455-a57f-90d89f529be1'),
    ('vallejo', 'premium-airbrush-color', 'Candy Racing Blue', '62.076', 'acrylic', '#7AA6D7', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fcdbc4eb-4959-4abc-be7c-37ea3049ae6a'),
    ('vallejo', 'premium-airbrush-color', 'Candy Racing Green', '62.077', 'acrylic', '#A2D5D0', 'Paint Commons · discontinued · arcturus-miniature-paints', 'c1051de0-a905-4df6-91d5-0af9f3d165e0'),
    ('vallejo', 'premium-airbrush-color', 'Candy Red', '62.074', 'acrylic', '#E58877', 'Paint Commons · discontinued · arcturus-miniature-paints', '6bbf6013-3463-4dfc-8905-640af8e5ad56'),
    ('vallejo', 'premium-airbrush-color', 'Candy Yellow', '62.071', 'acrylic', '#FCE37E', 'Paint Commons · discontinued · arcturus-miniature-paints', '4647ddc2-6e71-4f00-8cd8-dbb43c32f59e'),
    ('vallejo', 'premium-airbrush-color', 'Carmine', '62.006', 'acrylic', '#AC2E32', 'Paint Commons · discontinued · arcturus-miniature-paints', '3b081a18-763d-4169-9812-9eebfa8ef961'),
    ('vallejo', 'premium-airbrush-color', 'Cleaner', '62.067', 'acrylic', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fb0c4f88-7f13-40cb-b069-0351f4127da1'),
    ('vallejo', 'premium-airbrush-color', 'Clear Base', '62.068', 'acrylic', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', '30ce9dc2-1715-459a-9413-57f6729b8ebc'),
    ('vallejo', 'premium-airbrush-color', 'Cobalt Blue', '62.009', 'acrylic', '#34578F', 'Paint Commons · discontinued · arcturus-miniature-paints', 'dbb238bb-951e-48cf-b48d-ff19dcb82d5f'),
    ('vallejo', 'premium-airbrush-color', 'Copper', '62.050', 'acrylic', '#E9DBD2', 'Paint Commons · discontinued · arcturus-miniature-paints', '666289a5-7129-4992-9935-1993dfd3b1c1')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'premium-airbrush-color', 'Dark Blue', '62.011', 'acrylic', '#39374F', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ab2a8c3b-79b1-4387-a567-0ece673ffa36'),
    ('vallejo', 'premium-airbrush-color', 'Dark Green', '62.014', 'acrylic', '#32433B', 'Paint Commons · discontinued · arcturus-miniature-paints', 'bb91f08d-0700-436f-bc9d-d6b4373ba19b'),
    ('vallejo', 'premium-airbrush-color', 'Dark Ochre', '62.016', 'acrylic', '#9C613F', 'Paint Commons · discontinued · arcturus-miniature-paints', '9a630a37-0f6a-4e96-bda5-01f9ad126e2b'),
    ('vallejo', 'premium-airbrush-color', 'Fluorescent Blue', '62.038', 'acrylic', '#4399D6', 'Paint Commons · discontinued · arcturus-miniature-paints', '62ac5bdc-8195-4c32-9432-aa1c34c61b6e'),
    ('vallejo', 'premium-airbrush-color', 'Fluorescent Golden Yellow', '62.032', 'acrylic', '#FBBB35', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fa0d82e0-2016-43a8-88b2-51cb7b63eb3c'),
    ('vallejo', 'premium-airbrush-color', 'Fluorescent Green', '62.039', 'acrylic', '#69B642', 'Paint Commons · discontinued · arcturus-miniature-paints', '4566154e-31d6-4303-b17d-f193d79c2d00'),
    ('vallejo', 'premium-airbrush-color', 'Fluorescent Magenta', '62.036', 'acrylic', '#D33B90', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a008a511-1396-4755-bec4-b563f4d6aeca'),
    ('vallejo', 'premium-airbrush-color', 'Fluorescent Orange', '62.033', 'acrylic', '#F17E01', 'Paint Commons · discontinued · arcturus-miniature-paints', '4bba1222-2787-489a-bf49-e0fdf1be775c'),
    ('vallejo', 'premium-airbrush-color', 'Fluorescent Rose', '62.035', 'acrylic', '#E73E8F', 'Paint Commons · discontinued · arcturus-miniature-paints', '619961c1-d60c-4091-ba59-cd69c857f244'),
    ('vallejo', 'premium-airbrush-color', 'Fluorescent Scarlet', '62.034', 'acrylic', '#EC4F60', 'Paint Commons · discontinued · arcturus-miniature-paints', 'dbbd1874-4f09-4848-a274-cc3ae9198ddd'),
    ('vallejo', 'premium-airbrush-color', 'Fluorescent Violet', '62.037', 'acrylic', '#693E76', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b3ffe33a-a2f7-42e7-867d-01d2658e33fc'),
    ('vallejo', 'premium-airbrush-color', 'Fluorescent Yellow', '62.031', 'acrylic', '#F2E500', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a2686ddc-10ca-47ae-af95-6c3370632fbd'),
    ('vallejo', 'premium-airbrush-color', 'Gloss Varnish', '62.064', 'acrylic', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', '02964cbd-6383-4fa6-881b-006d45608b13'),
    ('vallejo', 'premium-airbrush-color', 'Gold', '62.049', 'acrylic', '#F0E3D2', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a0352684-e524-4cfc-a44b-0fec20d5d51a'),
    ('vallejo', 'premium-airbrush-color', 'Grey', '62.019', 'acrylic', '#898995', 'Paint Commons · discontinued · arcturus-miniature-paints', '41a0698e-1a1e-4b44-a7eb-62c9ac37e99e'),
    ('vallejo', 'premium-airbrush-color', 'Gunmetal', '62.052', 'acrylic', '#D1CFD2', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b143ac48-7a09-4774-964b-145dc1c1b2ba'),
    ('vallejo', 'premium-airbrush-color', 'Magenta', '62.007', 'acrylic', '#A52E64', 'Paint Commons · discontinued · arcturus-miniature-paints', '7cb822ee-996e-4d7d-a603-3544b9e93ba6'),
    ('vallejo', 'premium-airbrush-color', 'Matt Varnish', '62.062', 'acrylic', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a3a09ab3-395e-4ea2-9eda-3a7f01bda465'),
    ('vallejo', 'premium-airbrush-color', 'Metallic Black', '62.053', 'acrylic', '#BEBABB', 'Paint Commons · discontinued · arcturus-miniature-paints', '8ff78aaf-1902-4679-a12c-e381e9f91cfb'),
    ('vallejo', 'premium-airbrush-color', 'Metallic Blue', '62.046', 'acrylic', '#D0D7E9', 'Paint Commons · discontinued · arcturus-miniature-paints', 'ed2bde8c-00cb-456f-bc1b-b0603aef77a1'),
    ('vallejo', 'premium-airbrush-color', 'Metallic Green', '62.047', 'acrylic', '#DBEBE1', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fc3bb37a-36a9-4bf8-9b4e-0d0a52becf37'),
    ('vallejo', 'premium-airbrush-color', 'Metallic Medium', '62.041', 'acrylic', '#FAF7F0', 'Paint Commons · discontinued · arcturus-miniature-paints', '82180620-28ce-4760-adf2-442bad1aa907'),
    ('vallejo', 'premium-airbrush-color', 'Metallic Orange', '62.043', 'acrylic', '#F6DEDA', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fc905a68-4b09-4cc5-8030-a188fbe44d6a'),
    ('vallejo', 'premium-airbrush-color', 'Metallic Red', '62.044', 'acrylic', '#F0D3D5', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b26604fb-3690-480c-a090-8fcee2b5d842'),
    ('vallejo', 'premium-airbrush-color', 'Metallic Violet', '62.045', 'acrylic', '#DBD7EE', 'Paint Commons · discontinued · arcturus-miniature-paints', '90650553-7a3f-45c7-8a98-9d240d8c5688'),
    ('vallejo', 'premium-airbrush-color', 'Metallic Yellow', '62.042', 'acrylic', '#FBEDD3', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f8977501-0c6e-42e3-8eec-72e42a268848'),
    ('vallejo', 'premium-airbrush-color', 'Orange', '62.004', 'acrylic', '#EA5B17', 'Paint Commons · discontinued · arcturus-miniature-paints', '1d6578fb-6482-49d3-bfd7-aca764613b36'),
    ('vallejo', 'premium-airbrush-color', 'Orange Pink', '62.002', 'acrylic', '#FBCB9D', 'Paint Commons · discontinued · arcturus-miniature-paints', '48a84c78-507c-4a85-b2ca-70503710fd90'),
    ('vallejo', 'premium-airbrush-color', 'Phosphorescent', '62.040', 'acrylic', '#E9EAE2', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b88fdd5a-5337-40a9-ad91-9e97ad7b144f'),
    ('vallejo', 'premium-airbrush-color', 'Raw Sienna', '62.017', 'acrylic', '#824B44', 'Paint Commons · discontinued · arcturus-miniature-paints', '542e28d2-9d21-43e7-90e7-fd66e86894e4'),
    ('vallejo', 'premium-airbrush-color', 'Reducer', '62.066', 'acrylic', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', '642a92c2-e873-4bef-afdb-6be2cff8e627'),
    ('vallejo', 'premium-airbrush-color', 'Retarder', '62.065', 'acrylic', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', '66a24e38-d898-4592-bd62-3e7f085f545c'),
    ('vallejo', 'premium-airbrush-color', 'Satin Varnish', '62.063', 'acrylic', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', 'db2e056d-2061-4b3a-acb1-7da3d2175a99'),
    ('vallejo', 'premium-airbrush-color', 'Sepia', '62.018', 'acrylic', '#503428', 'Paint Commons · discontinued · arcturus-miniature-paints', 'daba2ff9-0b21-4662-aa88-55a1c67b3c08'),
    ('vallejo', 'premium-airbrush-color', 'Silver', '62.048', 'acrylic', '#ECECEE', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f305da2e-bbad-48c6-9ed6-b64abb3fedf8'),
    ('vallejo', 'premium-airbrush-color', 'Steel', '62.051', 'acrylic', '#DFDFDF', 'Paint Commons · discontinued · arcturus-miniature-paints', '0ecc7f7c-7489-4c28-beb8-d9b758b2c0d6'),
    ('vallejo', 'premium-airbrush-color', 'Violet', '62.008', 'acrylic', '#534078', 'Paint Commons · discontinued · arcturus-miniature-paints', '63a88b88-d62b-4233-a41d-c7d2d543b246'),
    ('vallejo', 'premium-airbrush-color', 'White', '62.001', 'acrylic', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', '786f00f7-c699-4b39-863c-51386804a696'),
    ('vallejo', 'premium-airbrush-color', 'White Primer', '62.061', 'acrylic', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', '777b21a3-e62d-46d5-bedd-61d31dd4fff0'),
    ('vallejo', 'premium-airbrush-color', 'Yellow Ochre', '62.015', 'acrylic', '#C98836', 'Paint Commons · discontinued · arcturus-miniature-paints', '67fd3b1d-0dc2-46c9-9c95-18be51263bdc'),
    ('vallejo', 'squidmar-color', 'Ancient Tome', '74.237', 'acrylic', '#5B4835', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'c487f2bb-1f17-4a99-9a88-4fdf42bf1748'),
    ('vallejo', 'squidmar-color', 'Birch Leaf', '74.231', 'acrylic', '#1F583D', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '08c5ea2c-51c3-4665-bce1-f3605509fde4'),
    ('vallejo', 'squidmar-color', 'Blackwood', '74.243', 'acrylic', '#2E221D', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'ef69073e-b20d-4013-906c-ebe7c099f9ed'),
    ('vallejo', 'squidmar-color', 'Bone Dust', '74.236', 'acrylic', '#81684C', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '6adad9ed-5440-489f-85ab-4011aec42d3e'),
    ('vallejo', 'squidmar-color', 'Cauldron Green', '74.230', 'acrylic', '#65893B', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '5cc51406-a2cb-4a1a-87e9-2599cfb8fb33'),
    ('vallejo', 'squidmar-color', 'Corpse Yellow', '74.238', 'acrylic', '#927546', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '7af093df-54a3-4888-aeeb-5ff953502482'),
    ('vallejo', 'squidmar-color', 'Corrupted Emerald', '74.228', 'acrylic', '#005041', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'edbc3daf-ca7b-4471-a4c1-279e9948b097'),
    ('vallejo', 'squidmar-color', 'Cult Brown', '74.244', 'acrylic', '#4D322C', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'ec6fc19a-1818-4153-9f9b-4cb0c1cc623c'),
    ('vallejo', 'squidmar-color', 'Cursed Skin', '74.207', 'acrylic', '#6C4D45', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '713e2733-155e-44bc-9849-e11a8eb6cdc5'),
    ('vallejo', 'squidmar-color', 'Deadliest Red', '74.213', 'acrylic', '#C93B41', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'bc4087d2-a890-478c-b8e7-0608de9c8562'),
    ('vallejo', 'squidmar-color', 'Deep Blue Sea', '74.229', 'acrylic', '#112C26', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '53518af2-ea41-460a-95e6-117d79277873'),
    ('vallejo', 'squidmar-color', 'Deep Wood', '74.242', 'acrylic', '#4B372A', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '56041b70-70ab-431d-902f-9a496bd7cc3e'),
    ('vallejo', 'squidmar-color', 'Drachonzah Green', '74.232', 'acrylic', '#213F2F', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '3d5e7979-2f41-45b6-be17-498ee915659a'),
    ('vallejo', 'squidmar-color', 'Dunskär Skin', '74.205', 'acrylic', '#EC9685', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'bc964c33-7034-40be-bae5-f9a8b7f9c53e'),
    ('vallejo', 'squidmar-color', 'Final Yellow', '74.208', 'acrylic', '#FFEE86', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '4813bbfa-ca14-4747-b2ea-73165c647d05'),
    ('vallejo', 'squidmar-color-fluorescent', 'Fluorescent Fae', '74.260', 'acrylic', '#72B950', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '5b8d9963-5a98-4800-aa34-87044ea22c79'),
    ('vallejo', 'squidmar-color-fluorescent', 'Fluorescent Fire', '74.257', 'acrylic', '#E5722B', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '80719942-7efe-4f92-b2ac-a68216ab421e'),
    ('vallejo', 'squidmar-color-fluorescent', 'Fluorescent Ghost', '74.259', 'acrylic', '#009E8D', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'e4df0529-cd51-42ea-bac0-6eaa2370d9a0'),
    ('vallejo', 'squidmar-color-fluorescent', 'Fluorescent Hex', '74.258', 'acrylic', '#D9146C', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'c24af236-8450-41d1-8506-07b5d47e7361'),
    ('vallejo', 'squidmar-color-fluorescent', 'Fluorescent Sun', '74.256', 'acrylic', '#FFF101', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'cc9a4d1f-76c3-4d6d-89ee-37e34da3fcf6'),
    ('vallejo', 'squidmar-color', 'Gemstone', '74.227', 'acrylic', '#009F7A', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'ceace728-c41b-4a98-ba2a-3f229e8a16d8'),
    ('vallejo', 'squidmar-color', 'Ghastly Turquoise', '74.225', 'acrylic', '#024D61', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '3242e29c-71bf-49ba-af42-44f5fd2bc641'),
    ('vallejo', 'squidmar-color', 'Goldcoin Yellow', '74.210', 'acrylic', '#EEA331', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '6bd73163-c990-45cf-926e-330ef17e544b'),
    ('vallejo', 'squidmar-color', 'Granite Grey', '74.247', 'acrylic', '#4A493F', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '5ca86085-e12e-4e29-8300-a7f897ae88ff'),
    ('vallejo', 'squidmar-color', 'Gut Red', '74.215', 'acrylic', '#5C1521', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'eb0a7303-07b9-48d5-b716-cba753479142'),
    ('vallejo', 'squidmar-color', 'Hell Pink', '74.217', 'acrylic', '#993180', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'f26f74ac-1f16-45ae-99a2-12133b5d5540'),
    ('vallejo', 'squidmar-color', 'Holy Wight', '74.201', 'acrylic', '#F9F4F0', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '667f6ffc-27a9-4885-91d3-f55aa3bb0451'),
    ('vallejo', 'squidmar-color', 'I''m Blue', '74.222', 'acrylic', '#1F315D', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '9fa29b36-e6fb-409e-a85f-a7289acdbae6'),
    ('vallejo', 'squidmar-color', 'Infernal Purple', '74.220', 'acrylic', '#442B52', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '41c683de-7f2d-4be9-86bd-cbeef725e820'),
    ('vallejo', 'squidmar-color-ink', 'Ancient Ink', '74.270', 'ink', '#974A38', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'a12ecccb-1afe-44f7-980c-5713cf4939dc'),
    ('vallejo', 'squidmar-color-ink', 'Blood Ink', '74.263', 'ink', '#DC3C3A', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'af98f2f0-5b2c-4dff-8bd3-153cc4dbcb95'),
    ('vallejo', 'squidmar-color-ink', 'Deep Sea Ink', '74.266', 'ink', '#004053', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '0ecedeb6-e981-4c8a-ac1d-68bf92957280'),
    ('vallejo', 'squidmar-color-ink', 'Fire Ink', '74.262', 'ink', '#B13C34', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '43eca3d3-7ca1-4f5a-83e8-90849f213e97'),
    ('vallejo', 'squidmar-color-ink', 'Ghostly Ink', '74.267', 'ink', '#005B65', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '9ff014c6-5a9b-4553-be15-23ce807f3682'),
    ('vallejo', 'squidmar-color-ink', 'Leather Ink', '74.271', 'ink', '#654D2C', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '1c13bd52-6690-4759-9fa6-4c53ddb78f61'),
    ('vallejo', 'squidmar-color-ink', 'Moss Ink', '74.269', 'ink', '#6D8245', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '47806dc9-8f2c-4370-b214-a93fd8eb6288'),
    ('vallejo', 'squidmar-color-ink', 'Ork Ink', '74.268', 'ink', '#0C6040', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '556c361a-af7e-448b-900a-422733a6c782'),
    ('vallejo', 'squidmar-color-ink', 'Pitch Black Ink', '74.272', 'ink', '#282824', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'cc3ccc69-0d6c-4b49-9407-647497f8c7fc'),
    ('vallejo', 'squidmar-color-ink', 'Squid Ink', '74.264', 'ink', '#CC4188', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '32f8cdf4-ad7e-4595-8b77-1b0212aeedc9'),
    ('vallejo', 'squidmar-color-ink', 'Sun Ink', '74.261', 'ink', '#EABC29', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '6c757c05-ce81-403e-9e7a-23db7c33dfd2')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'squidmar-color-ink', 'Witch Ink', '74.265', 'ink', '#4A2C79', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '8663d55f-c449-4c95-b15f-728b2978e618'),
    ('vallejo', 'squidmar-color', 'Knights Brown', '74.245', 'acrylic', '#301E1E', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '46cda283-3e3c-4256-9942-298b6ef14ab1'),
    ('vallejo', 'squidmar-color', 'Leathery Brown', '74.241', 'acrylic', '#734632', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '679ea4cc-6547-4145-b5f4-2322e6518470'),
    ('vallejo', 'squidmar-color', 'Mehnadi Desert', '74.235', 'acrylic', '#B49064', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '95382d70-9320-4718-a87c-55e2fb62bb8d'),
    ('vallejo', 'squidmar-color-metallic', 'Dark Steel', '74.251', 'metallic', '#454C48', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '6448fe89-306e-4aa3-a0e5-96e285efcdf4'),
    ('vallejo', 'squidmar-color-metallic', 'Demon Gold', '74.253', 'metallic', '#C07E3A', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '3e2c9cd9-785c-49d7-b2d9-f5aacbf560d8'),
    ('vallejo', 'squidmar-color-metallic', 'Dragon Gold', '74.252', 'metallic', '#D7A639', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '6eab4000-070c-4302-a680-22d179466a52'),
    ('vallejo', 'squidmar-color-metallic', 'Godly Steel', '74.249', 'metallic', '#BBC0BA', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '80583857-4fb0-4eb6-a1cf-5dbe5bf11286'),
    ('vallejo', 'squidmar-color-metallic', 'Graveyard Copper', '74.254', 'metallic', '#CF6145', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '6dc808bc-2397-4798-a8e4-8ffed51383d7'),
    ('vallejo', 'squidmar-color-metallic', 'Metallic Metal', '74.250', 'metallic', '#7B817E', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '3eef9237-b7a5-469c-96ee-71ee7cea3fc6'),
    ('vallejo', 'squidmar-color-metallic', 'Ungodly Copper', '74.255', 'metallic', '#634439', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'cb2a257f-cb04-4122-a404-3f035c03b76c'),
    ('vallejo', 'squidmar-color', 'Mörk Blue', '74.223', 'acrylic', '#061729', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '701d6eb5-251f-4cc1-8804-3152d8893f04'),
    ('vallejo', 'squidmar-color', 'Mossback Green', '74.234', 'acrylic', '#4E5236', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'e28a263a-e33b-41a5-b3aa-102106c0d139'),
    ('vallejo', 'squidmar-color', 'Murdered', '74.214', 'acrylic', '#AD2026', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '01485252-4f35-48ff-bb73-ce109ab312ca'),
    ('vallejo', 'squidmar-color', 'Northern Tan', '74.203', 'acrylic', '#F2D0B8', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '0df8ab38-5851-4f25-b469-9c291043dd68'),
    ('vallejo', 'squidmar-color', 'Ocean Eyes', '74.224', 'acrylic', '#00B0B1', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '5f86514a-e3d5-443b-bb92-ced1db044092'),
    ('vallejo', 'squidmar-color', 'Old Skull', '74.202', 'acrylic', '#FBF2CC', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'b4240298-bbe9-4e40-8fd4-b20a68a42dc9'),
    ('vallejo', 'squidmar-color', 'Owl''s Eye', '74.209', 'acrylic', '#F9C85E', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '3e1b121f-426a-4d77-8198-8acbb32f0fc3'),
    ('vallejo', 'squidmar-color', 'Pitch Black', '74.248', 'acrylic', '#1B1919', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '89829c0a-9f95-4704-8eac-effed1c18d4b'),
    ('vallejo', 'squidmar-color', 'Rich Brown', '74.240', 'acrylic', '#A46647', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '811c803a-9710-44e1-b90a-0ff6168e204a'),
    ('vallejo', 'squidmar-color', 'Snow Storm', '74.221', 'acrylic', '#B8CAD8', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'ae77592d-a078-4f9b-a377-64504d67afc8'),
    ('vallejo', 'squidmar-color', 'Spearmint', '74.226', 'acrylic', '#8CC89B', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'd27d659f-0619-4a52-9640-c42bab8e7de3'),
    ('vallejo', 'squidmar-color', 'Squid Orange', '74.211', 'acrylic', '#EA8947', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '7cbe83c3-9abf-453e-ab48-b1a3e87e47e0'),
    ('vallejo', 'squidmar-color', 'Steve Flesh', '74.206', 'acrylic', '#9F7059', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'c0bdd1c7-e504-43ec-9cda-ac97e2c27935'),
    ('vallejo', 'squidmar-color', 'Sun Kissed Skin', '74.204', 'acrylic', '#EE9F74', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '5ea17e09-690a-4b17-ac3c-799ce4a9c39b'),
    ('vallejo', 'squidmar-color', 'Tentacle Pink', '74.216', 'acrylic', '#C76A9D', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'f3699550-47c9-48ad-a556-e2e6c7ec5463'),
    ('vallejo', 'squidmar-color', 'Tetanus Orange', '74.212', 'acrylic', '#E0562A', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '97fe7113-3123-4976-80db-face0cecebac'),
    ('vallejo', 'squidmar-color', 'Tulip Fever', '74.219', 'acrylic', '#977AAA', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'fb917cf4-3872-4c55-8e4b-31970203da6e'),
    ('vallejo', 'squidmar-color', 'Ume Grey', '74.246', 'acrylic', '#A8A69D', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'd4aa2a2d-0f15-4cb9-ac55-b602e13dedc9'),
    ('vallejo', 'squidmar-color', 'Undead Ochre', '74.239', 'acrylic', '#62513B', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', '06c8eee5-64c5-4bfb-9fc5-be8dc101b934'),
    ('vallejo', 'squidmar-color', 'Vomitous Green', '74.233', 'acrylic', '#8E8748', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'b2e5f146-8a6c-4c2a-89c5-ad4601d21bed'),
    ('vallejo', 'squidmar-color', 'Witches Purple', '74.218', 'acrylic', '#310D1B', 'Paint Commons · current · vallejo-squidmar-color-chart-2026', 'bb42e997-58fc-4b1e-93d5-61883da9d2fa'),
    ('vallejo', 'surface-primer', 'Black', '70.602', 'primer', '#000000', 'Paint Commons · current · vallejo-catalogue-2026', 'f51fd8d5-c061-43d4-aa5f-afd002963b22'),
    ('vallejo', 'surface-primer', 'Bloody Red', '70.632', 'primer', '#D31D1A', 'Paint Commons · current · vallejo-catalogue-2026', 'ca660cd5-dff8-4f70-a6f9-7e5209f742bb'),
    ('vallejo', 'surface-primer', 'Chainmail Silver', '70.631', 'primer', '#969CA2', 'Paint Commons · current · vallejo-catalogue-2026', '018a900c-7b22-4b35-85b5-5e6130547e74'),
    ('vallejo', 'surface-primer', 'Desert Tan', '70.613', 'primer', '#D1BE9E', 'Paint Commons · discontinued · arcturus-miniature-paints', '448c1da6-ff02-4787-ac81-904f8c180ac7'),
    ('vallejo', 'surface-primer', 'Earth Green (Early)', '70.611', 'primer', '#615837', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd192c784-b072-4555-b3f6-2cd61e762805'),
    ('vallejo', 'surface-primer', 'German Dark Yellow', '70.604', 'primer', '#897461', 'Paint Commons · discontinued · arcturus-miniature-paints', '53d72ab9-8123-4b0e-a732-022d1a321f24'),
    ('vallejo', 'surface-primer', 'German Green Brown', '70.606', 'primer', '#7C6448', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e19a2e87-5efa-4ede-9b9a-91b0841e87b7'),
    ('vallejo', 'surface-primer', 'German Panzer Grey', '70.603', 'primer', '#404042', 'Paint Commons · discontinued · arcturus-miniature-paints', '31434388-6eed-4451-a6b8-ae35ce0bced6'),
    ('vallejo', 'surface-primer', 'German Red Brown', '70.605', 'primer', '#624341', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a67f400c-7c34-4210-a7ca-76f2405b8b1e'),
    ('vallejo', 'surface-primer', 'Grey', '70.601', 'primer', '#C0C0C2', 'Paint Commons · discontinued · arcturus-miniature-paints', '857d3798-8472-47ad-9395-9684b62bdcda'),
    ('vallejo', 'surface-primer', 'IDF Israeli Sand Grey (61-73)', '70.614', 'primer', '#796E68', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e78fe799-7263-4751-b441-303c39a2ec88'),
    ('vallejo', 'surface-primer', 'Leather Brown', '70.626', 'primer', '#7C6052', 'Paint Commons · discontinued · arcturus-miniature-paints', '58a66e78-7b2d-4942-b17f-286a15c2b8e5'),
    ('vallejo', 'surface-primer', 'NATO Green', '70.612', 'primer', '#4A5545', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f089ac19-3cc3-4c49-9f05-ca9dae542150'),
    ('vallejo', 'surface-primer', 'Parched Grass (Late)', '70.610', 'primer', '#716859', 'Paint Commons · discontinued · arcturus-miniature-paints', '82d8f19d-2753-4949-8064-642714fef563'),
    ('vallejo', 'surface-primer', 'Plate Mail Metal', '70.628', 'primer', '#98999E', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b0f4674c-60e9-42ca-8093-68e84374db3e'),
    ('vallejo', 'surface-primer', 'Pure Red', '70.624', 'primer', '#C3322D', 'Paint Commons · discontinued · arcturus-miniature-paints', '1f2ea7d5-a2a1-4c70-84e0-9b5bd1ddac69'),
    ('vallejo', 'surface-primer', 'Russian Green 4BO', '70.609', 'primer', '#4B4C44', 'Paint Commons · discontinued · arcturus-miniature-paints', '97d67271-4afe-4dfa-af66-3629738c22f6'),
    ('vallejo', 'surface-primer', 'Skeleton Bone', '70.627', 'primer', '#BAA789', 'Paint Commons · discontinued · arcturus-miniature-paints', '50f04a24-f809-44ad-937b-8765f9645c4a'),
    ('vallejo', 'surface-primer', 'Steel Grey', '70.630', 'primer', '#7993A2', 'Paint Commons · current · vallejo-catalogue-2026', '9900b9e1-3566-47d1-a933-b5fdd204fe4a'),
    ('vallejo', 'surface-primer', 'Sun Yellow', '70.629', 'primer', '#F6A200', 'Paint Commons · current · vallejo-catalogue-2026', 'd7478871-3130-4c1b-ab6f-4e7fc330a93f'),
    ('vallejo', 'surface-primer', 'UK Bronze Green', '70.607', 'primer', '#3C3E3D', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e6333c1b-3083-4ff7-9927-ef23f505655d'),
    ('vallejo', 'surface-primer', 'Ultramarine Blue', '70.625', 'primer', '#373966', 'Paint Commons · current · vallejo-catalogue-2026', '37babd7c-b1be-48ee-bcc8-18c007e34bd8'),
    ('vallejo', 'surface-primer', 'USA Olive Drab', '70.608', 'primer', '#645D53', 'Paint Commons · discontinued · arcturus-miniature-paints', '57de21f1-6205-40b8-9edd-5c6c648d8599'),
    ('vallejo', 'surface-primer', 'USN Light Ghost Grey', '70.615', 'primer', '#92999F', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f6f7b366-cb93-414d-85d8-c7b55aa912a5'),
    ('vallejo', 'surface-primer', 'White', '70.600', 'primer', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', '2e3dd3e4-9d0c-4a54-95f7-9346ab69d9f4'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Aged Metal', '77.179', 'metallic', '#625832', 'Paint Commons · current · vallejo-catalogue-2026', '6a430231-acf0-4cdc-bc16-cf2bc6b7ab6c'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Amber Green', '77.175', 'metallic', '#54732E', 'Paint Commons · current · vallejo-catalogue-2026', 'effaea9d-e7b1-4c7b-9f39-443df462f2f0'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Amethyst Purple', '77.168', 'metallic', '#9F60A1', 'Paint Commons · current · vallejo-catalogue-2026', '4d3350a1-ecff-4138-9145-cb9ff9fad1e9'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Ancient Copper', '77.164', 'metallic', '#D66823', 'Paint Commons · current · vallejo-catalogue-2026', '9f66e44a-524d-4530-8a6b-a1b2987feaf1'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Arcane Gold', '77.177', 'metallic', '#97641C', 'Paint Commons · current · vallejo-catalogue-2026', 'b5470557-b2d4-4fc2-85cd-e408bfb24ffa'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Beetle Green', '77.173', 'metallic', '#008B71', 'Paint Commons · current · vallejo-catalogue-2026', 'a69c9ded-9e9c-48f5-80ac-90765145b431'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Celestial Violet', '77.169', 'metallic', '#744090', 'Paint Commons · current · vallejo-catalogue-2026', '542acd93-1424-4e4f-9ce9-f43a3f5ea4dd'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Crimson Magenta', '77.167', 'metallic', '#B64681', 'Paint Commons · current · vallejo-catalogue-2026', '6b202b5b-2ae0-4e1f-a558-049f18ffe487'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Dusken Green', '77.174', 'metallic', '#2E5A37', 'Paint Commons · current · vallejo-catalogue-2026', '2d66e3cc-fc29-4139-9143-3b70c0dcc297'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Forged Red', '77.165', 'metallic', '#CA462F', 'Paint Commons · current · vallejo-catalogue-2026', '8aa1931e-4587-4f24-a27b-495e6c2845f5'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Greenish Gold', '77.176', 'metallic', '#7E6F2F', 'Paint Commons · current · vallejo-catalogue-2026', '3be5b543-8337-47c3-9818-e2f722ad4694'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Hydra Turquoise', '77.172', 'metallic', '#007C98', 'Paint Commons · current · vallejo-catalogue-2026', '165b38c0-0e80-4c39-b326-c6a8613aa955'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Imperial Gold', '77.163', 'metallic', '#CE9056', 'Paint Commons · current · vallejo-catalogue-2026', '7c7d201e-5e91-423a-b085-29081a423a6c'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Obsidian Black', '77.180', 'metallic', '#383C3B', 'Paint Commons · current · vallejo-catalogue-2026', '3b9c221c-eeed-423e-b72f-a35a74d50585'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Radiant Yellow', '77.162', 'metallic', '#E7B509', 'Paint Commons · current · vallejo-catalogue-2026', 'cad82f50-35df-47c3-af14-ef5f56a03903'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Ruby Red', '77.166', 'metallic', '#BB1B38', 'Paint Commons · current · vallejo-catalogue-2026', '60c22772-d1df-4583-acdc-0d78dcc8f69b'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Rusty Metal', '77.178', 'metallic', '#80593E', 'Paint Commons · current · vallejo-catalogue-2026', '954d345d-826b-481b-b263-e0a6800c2ded'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Sapphire Blue', '77.171', 'metallic', '#0079A8', 'Paint Commons · current · vallejo-catalogue-2026', '8d8df21b-36c3-4deb-8667-591103ec1e28'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Sterling Silver', '77.161', 'metallic', '#BDC7CB', 'Paint Commons · current · vallejo-catalogue-2026', '890d0b1b-859f-4493-a379-318408c5337f'),
    ('vallejo', 'true-metallic-metal-airbrush', 'Ultramarine Blue', '77.170', 'metallic', '#2E5380', 'Paint Commons · current · vallejo-catalogue-2026', 'b93be979-eff6-4d51-a299-be5d5e7fddce'),
    ('vallejo', 'true-metallic-metal-base', 'Aged Metal', '77.139', 'metallic', '#625832', 'Paint Commons · current · vallejo-catalogue-2026', '5c59cef4-4641-4bae-be3e-952739fc7399'),
    ('vallejo', 'true-metallic-metal-base', 'Amber Green', '77.135', 'metallic', '#54732E', 'Paint Commons · current · vallejo-catalogue-2026', 'c4c4393a-1905-4833-8226-2c740f233913'),
    ('vallejo', 'true-metallic-metal-base', 'Amethyst Purple', '77.128', 'metallic', '#9F60A1', 'Paint Commons · current · vallejo-catalogue-2026', '30ebfb17-e3b1-4525-a9a0-02bff1f00943')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'true-metallic-metal-base', 'Ancient Copper', '77.124', 'metallic', '#D66823', 'Paint Commons · current · vallejo-catalogue-2026', '6cf87f88-ffe1-46c4-90b1-042826db1a93'),
    ('vallejo', 'true-metallic-metal-base', 'Arcane Gold', '77.137', 'metallic', '#97641C', 'Paint Commons · current · vallejo-catalogue-2026', 'a77d7b35-fb3b-4752-b6b7-b3c77a8d2269'),
    ('vallejo', 'true-metallic-metal-base', 'Beetle Green', '77.133', 'metallic', '#008B71', 'Paint Commons · current · vallejo-catalogue-2026', 'a516ab52-4bbe-45ce-9789-3003a2da507c'),
    ('vallejo', 'true-metallic-metal-base', 'Celestial Violet', '77.129', 'metallic', '#744090', 'Paint Commons · current · vallejo-catalogue-2026', 'acfadd15-f890-4fbc-8f58-e7140ee347e8'),
    ('vallejo', 'true-metallic-metal-base', 'Crimson Magenta', '77.127', 'metallic', '#B64681', 'Paint Commons · current · vallejo-catalogue-2026', '9e019954-b1e9-4d83-a1c7-4a5b406262d6'),
    ('vallejo', 'true-metallic-metal-base', 'Dusken Green', '77.134', 'metallic', '#2E5A37', 'Paint Commons · current · vallejo-catalogue-2026', '830da996-eb07-4095-ad88-fff79f5acee5'),
    ('vallejo', 'true-metallic-metal-base', 'Forged Red', '77.125', 'metallic', '#CA462F', 'Paint Commons · current · vallejo-catalogue-2026', '97dacc79-9b7c-466b-b095-8b3a7c1ce1a7'),
    ('vallejo', 'true-metallic-metal-base', 'Greenish Gold', '77.136', 'metallic', '#7E6F2F', 'Paint Commons · current · vallejo-catalogue-2026', '96f89efb-682a-4fde-8e83-24305c208ef2'),
    ('vallejo', 'true-metallic-metal-base', 'Hydra Turquoise', '77.132', 'metallic', '#007C98', 'Paint Commons · current · vallejo-catalogue-2026', '95b209ca-370f-4bf1-8299-2c452e05f8f5'),
    ('vallejo', 'true-metallic-metal-base', 'Imperial Gold', '77.123', 'metallic', '#CE9056', 'Paint Commons · current · vallejo-catalogue-2026', '9b438648-247d-4316-b987-37c08f3a8c76'),
    ('vallejo', 'true-metallic-metal-base', 'Obsidian Black', '77.140', 'metallic', '#383C3B', 'Paint Commons · current · vallejo-catalogue-2026', 'a03738b4-f9e5-4edc-a107-74a274b079c1'),
    ('vallejo', 'true-metallic-metal-base', 'Radiant Yellow', '77.122', 'metallic', '#E7B509', 'Paint Commons · current · vallejo-catalogue-2026', '55dafeab-4226-4406-b74c-c87901d64fa3'),
    ('vallejo', 'true-metallic-metal-base', 'Ruby Red', '77.126', 'metallic', '#BB1B38', 'Paint Commons · current · vallejo-catalogue-2026', '7dcf5f51-11d0-4f59-b10e-ddd85af62b9a'),
    ('vallejo', 'true-metallic-metal-base', 'Rusty Metal', '77.138', 'metallic', '#8B674C', 'Paint Commons · current · vallejo-catalogue-2026', 'd4611764-372f-4fed-95d8-5c59b475159b'),
    ('vallejo', 'true-metallic-metal-base', 'Sapphire Blue', '77.131', 'metallic', '#0079A8', 'Paint Commons · current · vallejo-catalogue-2026', '25f860cc-c9fd-4c82-8abc-b6b20d84b9b4'),
    ('vallejo', 'true-metallic-metal-base', 'Sterling Silver', '77.121', 'metallic', '#BDC7CB', 'Paint Commons · current · vallejo-catalogue-2026', '14e187c5-25e8-4724-99ff-b5cc1c0d45bc'),
    ('vallejo', 'true-metallic-metal-base', 'Ultramarine Blue', '77.130', 'metallic', '#2E5380', 'Paint Commons · current · vallejo-catalogue-2026', '0c27b5a9-aea0-44fa-b679-313b45c15ec1'),
    ('vallejo', 'true-metallic-metal-light', 'Aged Metal', '77.119', 'metallic', '#B0A169', 'Paint Commons · current · vallejo-catalogue-2026', 'fafd71d2-5507-4b0f-8c2b-fae4eab3481c'),
    ('vallejo', 'true-metallic-metal-light', 'Amber Green', '77.115', 'metallic', '#A7B16D', 'Paint Commons · current · vallejo-catalogue-2026', 'ceddc088-1be7-43b6-b30c-88aa1ce1f11d'),
    ('vallejo', 'true-metallic-metal-light', 'Amethyst Purple', '77.108', 'metallic', '#C89CC7', 'Paint Commons · current · vallejo-catalogue-2026', '043aeeb6-d54a-423b-93d0-fe9e893497d2'),
    ('vallejo', 'true-metallic-metal-light', 'Ancient Copper', '77.104', 'metallic', '#E6A27B', 'Paint Commons · current · vallejo-catalogue-2026', '9d72dda9-4365-4913-8bd9-f56854a5ceff'),
    ('vallejo', 'true-metallic-metal-light', 'Arcane Gold', '77.117', 'metallic', '#E2BC70', 'Paint Commons · current · vallejo-catalogue-2026', 'b289f720-e4ce-41c3-b60d-137864c00e4a'),
    ('vallejo', 'true-metallic-metal-light', 'Beetle Green', '77.113', 'metallic', '#94CBB1', 'Paint Commons · current · vallejo-catalogue-2026', '09834691-94ef-4bbb-a949-850e8fcd0a18'),
    ('vallejo', 'true-metallic-metal-light', 'Celestial Violet', '77.109', 'metallic', '#BBA9D2', 'Paint Commons · current · vallejo-catalogue-2026', 'c50376b8-7e54-4021-be7b-ac1dda6eeed1'),
    ('vallejo', 'true-metallic-metal-light', 'Crimson Magenta', '77.107', 'metallic', '#E69ABE', 'Paint Commons · current · vallejo-catalogue-2026', 'd2f81ea6-7870-4beb-8a2e-992fcf2e9f96'),
    ('vallejo', 'true-metallic-metal-light', 'Dusken Green', '77.114', 'metallic', '#7EB482', 'Paint Commons · current · vallejo-catalogue-2026', '83e7d5eb-ab81-4358-bc96-87e8dd715a5c'),
    ('vallejo', 'true-metallic-metal-light', 'Forged Red', '77.105', 'metallic', '#E97D31', 'Paint Commons · current · vallejo-catalogue-2026', '596938a9-896f-4690-b5f8-136eb438387d'),
    ('vallejo', 'true-metallic-metal-light', 'Greenish Gold', '77.116', 'metallic', '#EED471', 'Paint Commons · current · vallejo-catalogue-2026', '6af214a2-9850-47d8-a2f1-26ef3abb6fb3'),
    ('vallejo', 'true-metallic-metal-light', 'Hydra Turquoise', '77.112', 'metallic', '#85CCDE', 'Paint Commons · current · vallejo-catalogue-2026', 'ce25acbd-c62d-454d-9210-a38ee8240601'),
    ('vallejo', 'true-metallic-metal-light', 'Imperial Gold', '77.103', 'metallic', '#CFA15C', 'Paint Commons · current · vallejo-catalogue-2026', 'e9ec6d67-03d6-472f-a529-7387c2f5f4cc'),
    ('vallejo', 'true-metallic-metal-light', 'Obsidian Black', '77.120', 'metallic', '#999999', 'Paint Commons · current · vallejo-catalogue-2026', '9e5195f8-ef93-4b4c-89ee-7e85982cc91a'),
    ('vallejo', 'true-metallic-metal-light', 'Radiant Yellow', '77.102', 'metallic', '#E5D030', 'Paint Commons · current · vallejo-catalogue-2026', 'beee277b-db86-427a-a4f7-80fd0df1da2a'),
    ('vallejo', 'true-metallic-metal-light', 'Ruby Red', '77.106', 'metallic', '#EFA08E', 'Paint Commons · current · vallejo-catalogue-2026', '3d2ca1c7-9951-4d48-817c-64a3ceea7ecb'),
    ('vallejo', 'true-metallic-metal-light', 'Rusty Metal', '77.118', 'metallic', '#C8A38E', 'Paint Commons · current · vallejo-catalogue-2026', 'e92643cc-5db4-464b-b3f4-65c30a807ba5'),
    ('vallejo', 'true-metallic-metal-light', 'Sapphire Blue', '77.111', 'metallic', '#33A9E1', 'Paint Commons · current · vallejo-catalogue-2026', 'f3fb9206-beba-4ca7-abfd-698a685bb706'),
    ('vallejo', 'true-metallic-metal-light', 'Sterling Silver', '77.101', 'metallic', '#ECEDEC', 'Paint Commons · current · vallejo-catalogue-2026', 'b1fe7614-c0f0-4df3-a01f-d9bcddcbd635'),
    ('vallejo', 'true-metallic-metal-light', 'Ultramarine Blue', '77.110', 'metallic', '#81B2CD', 'Paint Commons · current · vallejo-catalogue-2026', '38179132-f191-4330-88a3-5805c1f04f86'),
    ('vallejo', 'true-metallic-metal-shade', 'Aged Metal', '77.159', 'metallic', '#3C3908', 'Paint Commons · current · vallejo-catalogue-2026', '21bd4fb0-ee02-4f61-837a-1eb2c561e72a'),
    ('vallejo', 'true-metallic-metal-shade', 'Amber Green', '77.155', 'metallic', '#31492E', 'Paint Commons · current · vallejo-catalogue-2026', '04074462-a1a2-46f4-82af-d1d6efca3c66'),
    ('vallejo', 'true-metallic-metal-shade', 'Amethyst Purple', '77.148', 'metallic', '#45134E', 'Paint Commons · current · vallejo-catalogue-2026', 'ee794273-b72a-4655-9103-2aa289157115'),
    ('vallejo', 'true-metallic-metal-shade', 'Ancient Copper', '77.144', 'metallic', '#8D3D0A', 'Paint Commons · current · vallejo-catalogue-2026', '46a032b9-7c50-49d6-869a-11a13b2a9810'),
    ('vallejo', 'true-metallic-metal-shade', 'Arcane Gold', '77.157', 'metallic', '#4A3319', 'Paint Commons · current · vallejo-catalogue-2026', '815f5a54-db24-4ac7-a4fe-d1eecc43ec32'),
    ('vallejo', 'true-metallic-metal-shade', 'Beetle Green', '77.153', 'metallic', '#006057', 'Paint Commons · current · vallejo-catalogue-2026', '82080ef1-31f3-4eff-87da-a6fa29f92c13'),
    ('vallejo', 'true-metallic-metal-shade', 'Celestial Violet', '77.149', 'metallic', '#311842', 'Paint Commons · current · vallejo-catalogue-2026', '9470c57f-e922-4089-b4ca-c9871be7e380'),
    ('vallejo', 'true-metallic-metal-shade', 'Crimson Magenta', '77.147', 'metallic', '#92015B', 'Paint Commons · current · vallejo-catalogue-2026', 'e833ae8f-e261-4bc6-ab43-68f71dfce892'),
    ('vallejo', 'true-metallic-metal-shade', 'Dusken Green', '77.154', 'metallic', '#003317', 'Paint Commons · current · vallejo-catalogue-2026', 'd781fa98-6c7c-46a7-972c-1e47b34f9129'),
    ('vallejo', 'true-metallic-metal-shade', 'Forged Red', '77.145', 'metallic', '#811418', 'Paint Commons · current · vallejo-catalogue-2026', 'a00eb788-d8c5-48e5-ac8e-16529a940a89'),
    ('vallejo', 'true-metallic-metal-shade', 'Greenish Gold', '77.156', 'metallic', '#2A3310', 'Paint Commons · current · vallejo-catalogue-2026', 'f48c818c-48ed-44c4-a448-692220b21dd9'),
    ('vallejo', 'true-metallic-metal-shade', 'Hydra Turquoise', '77.152', 'metallic', '#006378', 'Paint Commons · current · vallejo-catalogue-2026', '358541ed-fc94-4377-9087-31703489c099'),
    ('vallejo', 'true-metallic-metal-shade', 'Imperial Gold', '77.143', 'metallic', '#5E3B1D', 'Paint Commons · current · vallejo-catalogue-2026', 'f58788dc-ace7-4a8b-9d2e-cf2f6a8fdeea'),
    ('vallejo', 'true-metallic-metal-shade', 'Obsidian Black', '77.160', 'metallic', '#262625', 'Paint Commons · current · vallejo-catalogue-2026', '8969f522-e90e-498d-98a4-bed54caa42de'),
    ('vallejo', 'true-metallic-metal-shade', 'Radiant Yellow', '77.142', 'metallic', '#5B4118', 'Paint Commons · current · vallejo-catalogue-2026', '3400dce4-aeef-4664-bf54-a58e1632cce5'),
    ('vallejo', 'true-metallic-metal-shade', 'Ruby Red', '77.146', 'metallic', '#7C1F35', 'Paint Commons · current · vallejo-catalogue-2026', '9ad3c658-8d9d-4c30-8931-1a8ca27a4aa3'),
    ('vallejo', 'true-metallic-metal-shade', 'Rusty Metal', '77.158', 'metallic', '#453731', 'Paint Commons · current · vallejo-catalogue-2026', 'e010ce57-6f0c-43b6-b963-b43d79061fb8'),
    ('vallejo', 'true-metallic-metal-shade', 'Sapphire Blue', '77.151', 'metallic', '#003D6C', 'Paint Commons · current · vallejo-catalogue-2026', '2b7409e4-d83e-4216-a675-46a8ed133ee6'),
    ('vallejo', 'true-metallic-metal-shade', 'Sterling Silver', '77.141', 'metallic', '#373635', 'Paint Commons · current · vallejo-catalogue-2026', 'bbbba7b6-2064-49d4-8a43-a79149268e90'),
    ('vallejo', 'true-metallic-metal-shade', 'Ultramarine Blue', '77.150', 'metallic', '#003260', 'Paint Commons · current · vallejo-catalogue-2026', '78c5bb5f-c01e-4bb9-9531-54b0cb5cd2ef'),
    ('vallejo', 'varnish', 'Gloss Polyurethane Varnish', '72.650', 'varnish', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', 'ade8a2ae-7c8a-45f7-b568-0d6bdbbba49a'),
    ('vallejo', 'varnish', 'Matt Varnish', '70.520', 'varnish', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', '83f4b280-5d60-4532-b368-7036c2691877'),
    ('vallejo', 'wash-fx', 'Black', '76.518', 'wash', '#323031', 'Paint Commons · discontinued · arcturus-miniature-paints', '97cb1afa-789f-4456-b7b3-bc9730d34c97'),
    ('vallejo', 'wash-fx', 'Blue Grey', '76.524', 'wash', '#91A2A9', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b5b7add5-c98e-4cca-b416-85a1055a943c'),
    ('vallejo', 'wash-fx', 'Brown', '76.513', 'wash', '#7B5F47', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a46114d9-cdba-484e-803f-d8143225b187'),
    ('vallejo', 'wash-fx', 'Dark Brown', '76.514', 'wash', '#6D504A', 'Paint Commons · discontinued · arcturus-miniature-paints', '5ab9bc0e-14b0-45f0-b62e-380646e4255b'),
    ('vallejo', 'wash-fx', 'Dark Green', '76.512', 'wash', '#74712A', 'Paint Commons · discontinued · arcturus-miniature-paints', '62dd48fe-12d2-4b7b-a251-2d7751408a4d'),
    ('vallejo', 'wash-fx', 'Dark Grey', '76.517', 'wash', '#52514F', 'Paint Commons · discontinued · arcturus-miniature-paints', 'acab51ad-670a-40fa-a4a0-3650833e8601'),
    ('vallejo', 'wash-fx', 'Dark Khaki Green', '76.520', 'wash', '#8C724F', 'Paint Commons · discontinued · arcturus-miniature-paints', '8afe5486-6b81-4a67-9b84-11d7888e6b0f'),
    ('vallejo', 'wash-fx', 'Dark Rust', '76.507', 'wash', '#B65A45', 'Paint Commons · discontinued · arcturus-miniature-paints', '679144e0-4401-4687-9107-692986e92815'),
    ('vallejo', 'wash-fx', 'Dark Yellow', '76.503', 'wash', '#CBB126', 'Paint Commons · discontinued · arcturus-miniature-paints', 'f70fccc0-9702-4bca-a10e-e48f7409945d'),
    ('vallejo', 'wash-fx', 'Desert Dust', '76.522', 'wash', '#E3CDA4', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e94273a0-d32b-4f32-9600-91d9b5bb6a02'),
    ('vallejo', 'wash-fx', 'European Dust', '76.523', 'wash', '#8C6B4A', 'Paint Commons · discontinued · arcturus-miniature-paints', '06e847a9-8da8-49c7-83e0-60163c67fd99'),
    ('vallejo', 'wash-fx', 'Light Grey', '76.515', 'wash', '#C3C3C1', 'Paint Commons · discontinued · arcturus-miniature-paints', 'b4140d65-d410-4285-9d1d-e70f04f8d050'),
    ('vallejo', 'wash-fx', 'Light Rust', '76.505', 'wash', '#C97932', 'Paint Commons · discontinued · arcturus-miniature-paints', '874171ae-cf43-4140-9b73-c194954a53e2'),
    ('vallejo', 'wash-fx', 'Off-Grey', '76.516', 'wash', '#656563', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e345ccd2-0545-41c3-9f21-b12c13d0b368'),
    ('vallejo', 'wash-fx', 'Oiled Earth', '76.521', 'wash', '#665C53', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd94d0bcc-158d-4a0e-8abe-b8d94f3b6acd'),
    ('vallejo', 'wash-fx', 'Olive Green', '76.519', 'wash', '#455845', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a7da542b-3538-4fd7-8382-554148d6114e'),
    ('vallejo', 'wash-fx', 'Rust', '76.506', 'wash', '#D07D5B', 'Paint Commons · discontinued · arcturus-miniature-paints', 'd569e16b-8785-452b-bb46-d7ee3429f25f'),
    ('vallejo', 'wash-fx', 'White', '76.501', 'wash', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', '8268259c-c05e-4df1-a82c-fd5834a9f394'),
    ('vallejo', 'weathering-fx', 'Black Splash Mud', '73.806', 'other', '#27262B', 'Paint Commons · discontinued · arcturus-miniature-paints', 'de49eb86-3a55-43f5-9a29-ada8115f6116'),
    ('vallejo', 'weathering-fx', 'Black Thick Mud', '73.812', 'other', '#262626', 'Paint Commons · discontinued · arcturus-miniature-paints', '84651bf5-5e59-4645-b9ba-25c0773f6bd6'),
    ('vallejo', 'weathering-fx', 'Brown Engine Soot', '73.818', 'other', '#584E45', 'Paint Commons · discontinued · arcturus-miniature-paints', '1752c44d-2fca-46ef-a600-676007b219ed')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'weathering-fx', 'Brown Splash Mud', '73.805', 'other', '#342A29', 'Paint Commons · discontinued · arcturus-miniature-paints', 'bc27ffbd-353b-4bf1-92b5-bbd26b02f877'),
    ('vallejo', 'weathering-fx', 'Brown Thick Mud', '73.811', 'other', '#46413E', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fd5599ec-d63a-481d-9435-79264f8c88e8'),
    ('vallejo', 'weathering-fx', 'Crushed Grass', '73.825', 'other', '#8E906B', 'Paint Commons · discontinued · arcturus-miniature-paints', 'abf66a79-1788-4f3f-b6f7-8252c2f57f8e'),
    ('vallejo', 'weathering-fx', 'Diesel Stains', '73.816', 'other', '#A44C34', 'Paint Commons · discontinued · arcturus-miniature-paints', '67b5ecff-b674-47bc-a924-d37c3cf14d29'),
    ('vallejo', 'weathering-fx', 'Engine Grime', '73.815', 'other', '#605A5A', 'Paint Commons · discontinued · arcturus-miniature-paints', '481b3b7a-487f-47f7-b304-6f83efa6f109'),
    ('vallejo', 'weathering-fx', 'European Splash Mud', '73.801', 'other', '#563F37', 'Paint Commons · discontinued · arcturus-miniature-paints', 'e7207a68-4268-41f9-b237-5369b75a402f'),
    ('vallejo', 'weathering-fx', 'European Thick Mud', '73.807', 'other', '#423930', 'Paint Commons · discontinued · arcturus-miniature-paints', '505bf139-418f-4eec-ba0c-aae9e946ec3f'),
    ('vallejo', 'weathering-fx', 'Fuel Stains', '73.814', 'other', '#8D5D39', 'Paint Commons · discontinued · arcturus-miniature-paints', '6a02da34-b20f-49ac-bf51-d0bad4ae7f37'),
    ('vallejo', 'weathering-fx', 'Industrial Splash Mud', '73.803', 'other', '#73746E', 'Paint Commons · discontinued · arcturus-miniature-paints', 'dfe5d5d2-e7b1-4a10-8b7a-75795fab38b9'),
    ('vallejo', 'weathering-fx', 'Industrial Thick Mud', '73.809', 'other', '#53564D', 'Paint Commons · discontinued · arcturus-miniature-paints', '0dcacef6-1802-4f07-949a-6c7b9137071c'),
    ('vallejo', 'weathering-fx', 'Light Brown Mud', '73.810', 'other', '#818376', 'Paint Commons · discontinued · arcturus-miniature-paints', '4cfb1352-80fe-4dfd-ab03-154fc52c50b4'),
    ('vallejo', 'weathering-fx', 'Light Brown Splash Mud', '73.804', 'other', '#C7BBAF', 'Paint Commons · discontinued · arcturus-miniature-paints', '5d973190-6a3a-4a37-b0fb-31b7f41b7723'),
    ('vallejo', 'weathering-fx', 'Moss and Lichen', '73.827', 'other', '#BD9C3B', 'Paint Commons · discontinued · arcturus-miniature-paints', 'fa84d0cd-21eb-4f49-b538-dcfb950db696'),
    ('vallejo', 'weathering-fx', 'Mud and Grass', '73.826', 'other', '#4C4C44', 'Paint Commons · discontinued · arcturus-miniature-paints', '5019e96b-ad72-4fd1-9673-d3c597a67b59'),
    ('vallejo', 'weathering-fx', 'Oil Stains', '73.813', 'other', '#6E502E', 'Paint Commons · discontinued · arcturus-miniature-paints', '2d12fe8b-0463-4d0b-b5bf-b0750ec90d76'),
    ('vallejo', 'weathering-fx', 'Petrol Spills', '73.817', 'other', '#211F22', 'Paint Commons · discontinued · arcturus-miniature-paints', '5438cd2d-7a91-4d50-9f97-4f000c8b1941'),
    ('vallejo', 'weathering-fx', 'Rain Marks', '73.819', 'other', '#6D635A', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a4476e30-6941-46a4-9c26-9460c7917a97'),
    ('vallejo', 'weathering-fx', 'Russian Splash Mud', '73.802', 'other', '#3D3334', 'Paint Commons · discontinued · arcturus-miniature-paints', '072d2cd3-4c84-4e6c-aaca-110df038239d'),
    ('vallejo', 'weathering-fx', 'Russian Thick Mud', '73.808', 'other', '#343434', 'Paint Commons · discontinued · arcturus-miniature-paints', '842ca9d0-8a0d-4551-b906-78d9287e924e'),
    ('vallejo', 'weathering-fx', 'Rust Texture', '73.821', 'other', '#463C3A', 'Paint Commons · discontinued · arcturus-miniature-paints', 'a8547bc9-6a0b-4efc-8899-b1091f0fcea9'),
    ('vallejo', 'weathering-fx', 'Slimy Grime Dark', '73.822', 'other', '#484B3A', 'Paint Commons · discontinued · arcturus-miniature-paints', '6fef4603-a0f0-43ce-b702-6b6546c788bd'),
    ('vallejo', 'weathering-fx', 'Snow', '73.820', 'other', '#FFFFFF', 'Paint Commons · discontinued · arcturus-miniature-paints', '04e4ec7b-8102-4732-87a7-5d76fd3988bb'),
    ('vallejo', 'weathering-fx', 'Wet Effects', '73.828', 'other', '#BDBAA7', 'Paint Commons · discontinued · arcturus-miniature-paints', '1e6d5838-6f5a-430b-8678-618694c9b900'),
    ('vallejo', 'xpress-color', 'Armor Green', '72.466', 'speedpaint', '#1F3C2C', 'Paint Commons · current · vallejo-catalogue-2026', '89b52d87-f7d1-42fd-afb1-65e3e7055baa'),
    ('vallejo', 'xpress-color', 'Bag of Bones', '72.450', 'speedpaint', '#A17F4F', 'Paint Commons · current · vallejo-catalogue-2026', 'c974fbf9-4c70-429e-bf53-5ad64c8d1fd9'),
    ('vallejo', 'xpress-color', 'Battledress Brown', '72.473', 'speedpaint', '#534231', 'Paint Commons · current · vallejo-catalogue-2026', 'd1cfb3f7-067b-4c40-b963-9a14b2401a98'),
    ('vallejo', 'xpress-color', 'Black Lotus', '72.423', 'speedpaint', '#292220', 'Paint Commons · current · vallejo-catalogue-2026', 'cbfe0abd-ee36-4401-bc8c-ee64d5eb8c91'),
    ('vallejo', 'xpress-color', 'Camouﬂ age Green', '72.467', 'speedpaint', '#544E31', 'Paint Commons · current · vallejo-catalogue-2026', '11dca03b-0947-42d8-aaad-0ea20e37acab'),
    ('vallejo', 'xpress-color', 'Cardinal Purple', '72.408', 'speedpaint', '#C01B28', 'Paint Commons · current · vallejo-catalogue-2026', 'f561a975-a140-40bf-bc4d-3cf763006d39'),
    ('vallejo', 'xpress-color', 'Caribbean Turquoise', '72.414', 'speedpaint', '#004E59', 'Paint Commons · current · vallejo-catalogue-2026', '4860852c-fddf-4712-bca0-18ef0d240cc1'),
    ('vallejo', 'xpress-color', 'Chameleon Orange', '72.455', 'speedpaint', '#C05229', 'Paint Commons · current · vallejo-catalogue-2026', '1a1a3cc4-a553-4199-94b6-99b7bb20fa92'),
    ('vallejo', 'xpress-color', 'Commando Green', '72.468', 'speedpaint', '#34433C', 'Paint Commons · current · vallejo-catalogue-2026', '019bd2a8-c26b-41c5-b955-b0a49225ee57'),
    ('vallejo', 'xpress-color', 'Copper Brown', '72.421', 'speedpaint', '#4C2922', 'Paint Commons · current · vallejo-catalogue-2026', 'd69a0048-eeac-4ce5-9296-72925f65be9c'),
    ('vallejo', 'xpress-color', 'Deep Purple', '72.409', 'speedpaint', '#68293D', 'Paint Commons · current · vallejo-catalogue-2026', '60e53bc9-c421-43ac-9124-35b544892815'),
    ('vallejo', 'xpress-color', 'Demonic Skin', '72.458', 'speedpaint', '#7B4040', 'Paint Commons · current · vallejo-catalogue-2026', '61a217be-2e8c-4417-aebc-a6ffab9cd209'),
    ('vallejo', 'xpress-color', 'Desert Ochre', '72.454', 'speedpaint', '#8A5323', 'Paint Commons · current · vallejo-catalogue-2026', '052e9ac6-7bbc-4388-b5b7-288f7b008c4b'),
    ('vallejo', 'xpress-color', 'Dwarf Skin', '72.402', 'speedpaint', '#75392C', 'Paint Commons · current · vallejo-catalogue-2026', '50be2b01-1223-463e-9c27-2651cd8136ba'),
    ('vallejo', 'xpress-color', 'Fairy Skin', '72.457', 'speedpaint', '#BC7868', 'Paint Commons · current · vallejo-catalogue-2026', '60c0a314-82dc-4649-8b3f-95333aaf6784'),
    ('vallejo', 'xpress-color', 'Fluid Pink', '72.459', 'speedpaint', '#9F427A', 'Paint Commons · current · vallejo-catalogue-2026', '5ac25d2b-888e-43ba-a13a-dc4c60f50986'),
    ('vallejo', 'xpress-color', 'Forest Green', '72.465', 'speedpaint', '#16582E', 'Paint Commons · current · vallejo-catalogue-2026', 'ceb8a944-6f7e-45c9-bd2f-95537c963da6'),
    ('vallejo', 'xpress-color', 'Gloomy Violet', '72.410', 'speedpaint', '#452E57', 'Paint Commons · current · vallejo-catalogue-2026', 'e24ce082-d5c5-4539-8986-f0acd1b1fb6c'),
    ('vallejo', 'xpress-color', 'Greasy Black', '72.476', 'speedpaint', '#3B3130', 'Paint Commons · current · vallejo-catalogue-2026', '1faa944b-1705-4aa9-86ab-f694b48039ea'),
    ('vallejo', 'xpress-color', 'Iceberg Grey', '72.463', 'speedpaint', '#414F62', 'Paint Commons · current · vallejo-catalogue-2026', 'd354bc64-c3d2-4422-9246-121fa83c8c74'),
    ('vallejo', 'xpress-color', 'Imperial Yellow', '72.403', 'speedpaint', '#F39D28', 'Paint Commons · current · vallejo-catalogue-2026', 'c53076ab-7fbc-487b-88c3-23e2fa3171a6'),
    ('vallejo', 'xpress-color-intense', 'Dreadnought Yellow', '72.477', 'speedpaint', '#D48802', 'Paint Commons · current · vallejo-catalogue-2026', '61778d24-e40d-4da9-8ec7-11945758e684'),
    ('vallejo', 'xpress-color-intense', 'Heretic Turquoise', '72.481', 'speedpaint', '#07514B', 'Paint Commons · current · vallejo-catalogue-2026', 'bad0462b-d1b5-4b64-9078-eb87822d2664'),
    ('vallejo', 'xpress-color-intense', 'Hospitallier Black', '72.484', 'speedpaint', '#231F20', 'Paint Commons · current · vallejo-catalogue-2026', 'bfa6ddae-e88a-422f-800e-d00c3b920d58'),
    ('vallejo', 'xpress-color-intense', 'Legacy Blue', '72.480', 'speedpaint', '#2D285B', 'Paint Commons · current · vallejo-catalogue-2026', 'a9099558-d6dc-4aa4-99f3-d9a55ec13192'),
    ('vallejo', 'xpress-color-intense', 'Monastic Green', '72.482', 'speedpaint', '#004935', 'Paint Commons · current · vallejo-catalogue-2026', '24c01682-6517-4e3c-b15c-032aac4a5649'),
    ('vallejo', 'xpress-color-intense', 'Phoenix Orange', '72.478', 'speedpaint', '#B03911', 'Paint Commons · current · vallejo-catalogue-2026', 'd5ab91dc-7ef8-45af-b44d-c0c41e667272'),
    ('vallejo', 'xpress-color-intense', 'Seraph Red', '72.479', 'speedpaint', '#741E11', 'Paint Commons · current · vallejo-catalogue-2026', 'fa623e74-2078-4878-9364-8852b7126438'),
    ('vallejo', 'xpress-color-intense', 'Viking Grey', '72.483', 'speedpaint', '#3C4855', 'Paint Commons · current · vallejo-catalogue-2026', '8b743d17-5d34-4dd2-a187-b2d52cb04b6a'),
    ('vallejo', 'xpress-color', 'Khaki Drill', '72.451', 'speedpaint', '#A87944', 'Paint Commons · current · vallejo-catalogue-2026', '6c8e5e39-4809-42ef-8f64-5554500aa8cc'),
    ('vallejo', 'xpress-color', 'Landser Grey', '72.469', 'speedpaint', '#49443F', 'Paint Commons · current · vallejo-catalogue-2026', 'bdd28213-ffa3-46b9-8424-6c8337661a96'),
    ('vallejo', 'xpress-color', 'Lizard Green', '72.418', 'speedpaint', '#223629', 'Paint Commons · current · vallejo-catalogue-2026', '20a35b7b-bb55-48cf-88ca-c32e2621d5f7'),
    ('vallejo', 'xpress-color', 'Mahogany', '72.472', 'speedpaint', '#4F342D', 'Paint Commons · current · vallejo-catalogue-2026', '7d601ead-39f4-4ad6-8729-dfd0c02cc0f6'),
    ('vallejo', 'xpress-color', 'Martian Orange', '72.405', 'speedpaint', '#C7411A', 'Paint Commons · current · vallejo-catalogue-2026', '891e89db-3cb9-4085-8819-27f5f4fc5bf2'),
    ('vallejo', 'xpress-color', 'Military Yellow', '72.453', 'speedpaint', '#745128', 'Paint Commons · current · vallejo-catalogue-2026', 'eb7c3b1d-3a7d-496d-9b17-d447ddbd18a7'),
    ('vallejo', 'xpress-color', 'Muddy Ground', '72.475', 'speedpaint', '#3D2923', 'Paint Commons · current · vallejo-catalogue-2026', '0e596e9f-14be-4626-b6b8-5e8065a12e36'),
    ('vallejo', 'xpress-color', 'Mummy White', '72.449', 'speedpaint', '#AC9073', 'Paint Commons · current · vallejo-catalogue-2026', 'd887a18a-06e1-4304-8fa4-a82586de01f0'),
    ('vallejo', 'xpress-color', 'Mystic Blue', '72.411', 'speedpaint', '#144278', 'Paint Commons · current · vallejo-catalogue-2026', '385ffab0-8ace-4706-9615-a427cdcc7d4f'),
    ('vallejo', 'xpress-color', 'Nuclear Yellow', '72.404', 'speedpaint', '#DA8618', 'Paint Commons · current · vallejo-catalogue-2026', '25640484-aaae-4652-b060-743041826b84'),
    ('vallejo', 'xpress-color', 'Omega Blue', '72.413', 'speedpaint', '#373254', 'Paint Commons · current · vallejo-catalogue-2026', 'a364f634-6338-4be5-bdf8-34a2696321fb'),
    ('vallejo', 'xpress-color', 'Orc Skin', '72.415', 'speedpaint', '#576F30', 'Paint Commons · current · vallejo-catalogue-2026', '93541e3e-5d91-4468-a203-117f26c0e7df'),
    ('vallejo', 'xpress-color', 'Plague Green', '72.419', 'speedpaint', '#46472B', 'Paint Commons · current · vallejo-catalogue-2026', '779aad88-61a4-4a0d-a7c8-1725da81e116'),
    ('vallejo', 'xpress-color', 'Plasma Red', '72.406', 'speedpaint', '#9F2822', 'Paint Commons · current · vallejo-catalogue-2026', 'fbd4c450-a498-4519-a6cc-1574a305f001'),
    ('vallejo', 'xpress-color', 'Rotten Flesh', '72.452', 'speedpaint', '#6A592B', 'Paint Commons · current · vallejo-catalogue-2026', 'e3151527-b85b-4444-b81f-6a540478d863'),
    ('vallejo', 'xpress-color', 'Snake Green', '72.417', 'speedpaint', '#005540', 'Paint Commons · current · vallejo-catalogue-2026', 'f763d288-7753-47c1-bbb5-fde20a9e4d0e'),
    ('vallejo', 'xpress-color', 'Space Grey', '72.422', 'speedpaint', '#2F575B', 'Paint Commons · current · vallejo-catalogue-2026', 'e42aa60e-328c-4328-8202-687b1c76fc7c'),
    ('vallejo', 'xpress-color', 'Starship Steel', '72.462', 'speedpaint', '#45656B', 'Paint Commons · current · vallejo-catalogue-2026', '6d0b505d-d835-4cba-b25b-05e87f3a1b52'),
    ('vallejo', 'xpress-color', 'Storm Blue', '72.412', 'speedpaint', '#323875', 'Paint Commons · current · vallejo-catalogue-2026', '630d7a0e-90c0-4815-a37d-29e47ce13bb6'),
    ('vallejo', 'xpress-color', 'Tanned Skin', '72.471', 'speedpaint', '#703A2B', 'Paint Commons · current · vallejo-catalogue-2026', '3c7da94f-e098-4487-b8be-c21990f743bf'),
    ('vallejo', 'xpress-color', 'Templar White', '72.401', 'speedpaint', '#C0C5C4', 'Paint Commons · current · vallejo-catalogue-2026', '2a7e63dc-68f4-44a7-bc79-9823d7d73a55'),
    ('vallejo', 'xpress-color', 'Troll Green', '72.416', 'speedpaint', '#005930', 'Paint Commons · current · vallejo-catalogue-2026', '42f50f82-088a-47e9-934b-a37febd51eca'),
    ('vallejo', 'xpress-color', 'Twilight Rose', '72.460', 'speedpaint', '#653A4B', 'Paint Commons · current · vallejo-catalogue-2026', '2722dd63-44bc-4582-9ff5-6d1b7d188ca7'),
    ('vallejo', 'xpress-color', 'Vampiric Purple', '72.461', 'speedpaint', '#452754', 'Paint Commons · current · vallejo-catalogue-2026', '6958f8d9-212d-408d-855a-872434bfc759'),
    ('vallejo', 'xpress-color', 'Velvet Red', '72.407', 'speedpaint', '#762729', 'Paint Commons · current · vallejo-catalogue-2026', '79f36094-9bfa-4eee-b2e2-765eb05dfb6b'),
    ('vallejo', 'xpress-color', 'Wagram Blue', '72.464', 'speedpaint', '#0A3E57', 'Paint Commons · current · vallejo-catalogue-2026', '895b4358-9acf-4754-a0cb-45cd29678ee1'),
    ('vallejo', 'xpress-color', 'Wasteland Brown', '72.420', 'speedpaint', '#5B3D23', 'Paint Commons · current · vallejo-catalogue-2026', 'aa88b971-31cb-451e-af3b-59cba14b1efa'),
    ('vallejo', 'xpress-color', 'Wicked Purple', '72.456', 'speedpaint', '#67575B', 'Paint Commons · current · vallejo-catalogue-2026', '2250ddf0-ecd1-465d-af42-0c3704900f85')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

insert into public.paints (
  brand_id, range_id, name, reference, paint_type, hex_approx,
  source_note, is_manual, source_slug, external_id
)
select
  b.id,
  r.id,
  v.name,
  v.reference,
  v.paint_type,
  v.hex_approx,
  v.source_note,
  false,
  'paintcommons',
  v.external_id
from (
  values
    ('vallejo', 'xpress-color', 'Willow Bark', '72.474', 'speedpaint', '#3F2F27', 'Paint Commons · current · vallejo-catalogue-2026', 'a825198c-3eef-44dc-8ef4-f0721001fc5b'),
    ('vallejo', 'xpress-color', 'Xpress Medium', '72.448', 'speedpaint', '#FFFFFF', 'Paint Commons · current · vallejo-catalogue-2026', '8ec49e10-312a-4a4d-b379-011217398af8'),
    ('vallejo', 'xpress-color', 'Zombie Flesh', '72.470', 'speedpaint', '#765D51', 'Paint Commons · current · vallejo-catalogue-2026', '9933b001-fe9e-4c63-9d5b-772172df4423')
) as v(brand_slug, range_slug, name, reference, paint_type, hex_approx, source_note, external_id)
join public.paint_brands b on b.slug = v.brand_slug
left join public.paint_ranges r on r.brand_id = b.id and r.slug = v.range_slug
on conflict (source_slug, external_id) do update set
  brand_id = excluded.brand_id,
  range_id = excluded.range_id,
  name = excluded.name,
  reference = excluded.reference,
  paint_type = excluded.paint_type,
  hex_approx = excluded.hex_approx,
  source_note = excluded.source_note,
  is_manual = false;

select 2643 as imported_paints;
