-- Supermarket product index (Coles, Woolworths, Aldi, IGA). Applied 1 Dec 2026.
-- Data: Open Food Facts (ODbL), Australian products with energy per 100 g, pulled with
-- pg_net from search.openfoodfacts.org ("stores:coles" etc., 100 per page) into
-- cc_products_fetch and parsed by cc_products_ingest(). About 4,400 products.
create extension if not exists pg_trgm with schema extensions;
create table if not exists cc_products (
  code text primary key, name text not null, brand text not null default '',
  stores text[] not null default '{}', qty text not null default '',
  serving_g numeric, serving_txt text not null default '',
  kcal numeric not null, p numeric, c numeric, f numeric, na numeric, sug numeric, fib numeric,
  hits int not null default 0, updated_at timestamptz not null default now()
);
alter table cc_products enable row level security;
revoke all on cc_products from anon, authenticated;
-- RPCs (security definer, granted to anon):
--   cc_product_search(q, limit): every word must match name or brand (yoghurt = yogurt,
--     plurals trimmed, barcode = exact code), duplicates collapsed, best matches first
--   cc_product_hit(code): counts picks so popular products rise
-- To refresh: queue pages into cc_products_fetch with net.http_get, then select cc_products_ingest();
