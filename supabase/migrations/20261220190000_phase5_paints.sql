-- MiniatureLab fase 5: inventario personal de pinturas.
-- No importa catálogos de Vallejo, Citadel ni Army Painter.
-- No siembra nombres, referencias ni colores.

alter table public.user_paints
  add column if not exists manual_hex text;

alter table public.user_paints
  drop constraint if exists user_paints_manual_hex_format;

alter table public.user_paints
  add constraint user_paints_manual_hex_format
  check (manual_hex is null or manual_hex ~ '^#[0-9A-Fa-f]{6}$');
