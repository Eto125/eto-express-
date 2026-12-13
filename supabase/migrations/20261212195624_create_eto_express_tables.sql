/*
# Create ETO Express tables

1. New Tables
- `categories` — food categories (Chicken & Chips, Burgers, Pizza, Traditional, Snacks, Drinks).
- `sellers` — restaurants / food sellers in Kwekwe.
- `menu_items` — dishes sold by sellers, each linked to one category and one seller.
- `orders` — customer orders placed at checkout.
- `app_config` — single-row settings store (owner passcode hash + salt, exchange rate, contact info).

2. Security
- RLS enabled on every table.
- Public (anon) read access to categories, sellers, menu_items so customers can browse.
- Anyone can create orders; orders can only be read through the owner passcode flow —
  order SELECT/UPDATE/DELETE is denied to the public.
- app_config: public can read only the non-secret columns; direct full-table access denied
  except to service_role.
- Explicit grants issued for all roles involved.

3. Notes
- Sample rows are clearly marked with is_sample = true so the owner can identify and replace them.
- The owner passcode is stored as a salted SHA-256 hash in app_config, never in plain text.
*/

CREATE TABLE IF NOT EXISTS categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text NOT NULL UNIQUE,
  description text,
  image_url text,
  sort_order integer NOT NULL DEFAULT 0,
  is_sample boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS sellers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text,
  area text,
  image_url text,
  is_sample boolean NOT NULL DEFAULT true,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS menu_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text,
  price_usd numeric(10,2) NOT NULL,
  price_zwg numeric(14,2),
  image_url text,
  category_id uuid REFERENCES categories(id) ON DELETE SET NULL,
  seller_id uuid REFERENCES sellers(id) ON DELETE CASCADE,
  is_available boolean NOT NULL DEFAULT true,
  is_sample boolean NOT NULL DEFAULT true,
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_name text NOT NULL,
  customer_phone text NOT NULL,
  delivery_address text NOT NULL,
  notes text,
  items jsonb NOT NULL,
  total_usd numeric(10,2) NOT NULL,
  total_zwg numeric(14,2) NOT NULL,
  status text NOT NULL DEFAULT 'new',
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS app_config (
  id integer PRIMARY KEY DEFAULT 1 CHECK (id = 1),
  passcode_hash text,
  passcode_salt text,
  usd_to_zwg_rate numeric(12,2) NOT NULL DEFAULT 26.00,
  whatsapp_number text NOT NULL DEFAULT '0790791582',
  tagline text NOT NULL DEFAULT 'Your food. Your neighbourhood. Delivered.',
  updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE sellers ENABLE ROW LEVEL SECURITY;
ALTER TABLE menu_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE app_config ENABLE ROW LEVEL SECURITY;

GRANT SELECT ON categories, sellers, menu_items TO anon, authenticated;
GRANT INSERT ON orders TO anon, authenticated;
GRANT SELECT (id, usd_to_zwg_rate, whatsapp_number, tagline, updated_at) ON app_config TO anon, authenticated;
GRANT ALL ON app_config TO service_role;
GRANT ALL ON categories, sellers, menu_items, orders TO service_role;

DROP POLICY IF EXISTS "Public can browse categories" ON categories;
CREATE POLICY "Public can browse categories" ON categories FOR SELECT TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "Public can browse sellers" ON sellers;
CREATE POLICY "Public can browse sellers" ON sellers FOR SELECT TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "Public can browse menu" ON menu_items;
CREATE POLICY "Public can browse menu" ON menu_items FOR SELECT TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "Anyone can place an order" ON orders;
CREATE POLICY "Anyone can place an order" ON orders FOR INSERT TO anon, authenticated WITH CHECK (true);

DROP POLICY IF EXISTS "Public can read public config" ON app_config;
CREATE POLICY "Public can read public config" ON app_config FOR SELECT TO anon, authenticated
USING (true);
