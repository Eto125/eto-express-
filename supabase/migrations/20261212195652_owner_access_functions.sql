/*
# Owner access: passcode verification and admin management functions

1. New Functions (all SECURITY DEFINER, all gated by passcode check)
- `verify_owner_passcode(secret_passcode text)` — returns true if the salted SHA-256 hash
  matches. Seeds app_config + default passcode 'eto-admin-2026' on first run.
- `admin_change_passcode(current, new, secret)` — owner changes passcode (6+ chars).
- `admin_upsert_menu_item(...)` / `admin_delete_menu_item(...)` — manage menu items.
- `admin_upsert_seller(...)` / `admin_delete_seller(...)` — manage seller cards.
- `admin_get_orders(secret)` — list all orders (owner only).
- `admin_update_order_status(id, status, secret)` — update order status.
- `admin_set_rate(current, rate, secret)` — set USD→ZWG rate.
- `admin_set_whatsapp(current, number, secret)` — set WhatsApp number.

2. Security
- Every admin_* function raises 'not authorized' unless passcode verifies.
- EXECUTE granted to anon + authenticated (admin page calls these with anon key);
  the in-function passcode check is the real gate. No anon table-write grants exist.

3. Notes
- Default passcode: 'eto-admin-2026'. Owner is prompted to change it in the admin panel.
*/

CREATE EXTENSION IF NOT EXISTS pgcrypto;

INSERT INTO app_config (id) VALUES (1) ON CONFLICT (id) DO NOTHING;

CREATE OR REPLACE FUNCTION verify_owner_passcode(secret_passcode text)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  stored_hash text;
  stored_salt text;
BEGIN
  SELECT passcode_hash, passcode_salt INTO stored_hash, stored_salt
  FROM app_config WHERE id = 1;

  IF stored_hash IS NULL OR stored_salt IS NULL THEN
    stored_salt := encode(gen_random_bytes(16), 'hex');
    UPDATE app_config
    SET passcode_salt = stored_salt,
        passcode_hash = encode(digest('eto-admin-2026' || stored_salt, 'sha256'), 'hex')
    WHERE id = 1;
    SELECT passcode_hash INTO stored_hash FROM app_config WHERE id = 1;
  END IF;

  RETURN encode(digest(secret_passcode || stored_salt, 'sha256'), 'hex') = stored_hash;
END;
$$;

CREATE OR REPLACE FUNCTION admin_change_passcode(current_passcode text, new_passcode text, secret_passcode text)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  new_salt text;
BEGIN
  IF NOT verify_owner_passcode(secret_passcode) THEN
    RAISE EXCEPTION 'not authorized';
  END IF;
  IF NOT verify_owner_passcode(current_passcode) THEN
    RAISE EXCEPTION 'current passcode is incorrect';
  END IF;
  IF new_passcode IS NULL OR length(new_passcode) < 6 THEN
    RAISE EXCEPTION 'new passcode must be at least 6 characters';
  END IF;
  new_salt := encode(gen_random_bytes(16), 'hex');
  UPDATE app_config
  SET passcode_salt = new_salt,
      passcode_hash = encode(digest(new_passcode || new_salt, 'sha256'), 'hex'),
      updated_at = now()
  WHERE id = 1;
  RETURN true;
END;
$$;

CREATE OR REPLACE FUNCTION admin_upsert_menu_item(
  p_id uuid, p_name text, p_description text, p_price_usd numeric,
  p_price_zwg numeric, p_image_url text, p_category_id uuid,
  p_seller_id uuid, p_is_available boolean, p_sort_order integer,
  secret_passcode text
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  new_id uuid;
BEGIN
  IF NOT verify_owner_passcode(secret_passcode) THEN
    RAISE EXCEPTION 'not authorized';
  END IF;
  IF p_name IS NULL OR trim(p_name) = '' THEN
    RAISE EXCEPTION 'name is required';
  END IF;
  IF p_price_usd is null OR p_price_usd < 0 THEN
    RAISE EXCEPTION 'price must be zero or more';
  END IF;

  IF p_id IS NULL THEN
    INSERT INTO menu_items (name, description, price_usd, price_zwg, image_url, category_id, seller_id, is_available, is_sample, sort_order)
    VALUES (p_name, p_description, p_price_usd, p_price_zwg, p_image_url, p_category_id, p_seller_id, coalesce(p_is_available, true), false, coalesce(p_sort_order, 0))
    RETURNING id INTO new_id;
  ELSE
    UPDATE menu_items SET
      name = p_name, description = p_description, price_usd = p_price_usd,
      price_zwg = p_price_zwg, image_url = p_image_url, category_id = p_category_id,
      seller_id = p_seller_id, is_available = coalesce(p_is_available, true),
      is_sample = false, sort_order = coalesce(p_sort_order, 0)
    WHERE id = p_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'menu item not found'; END IF;
    new_id := p_id;
  END IF;
  RETURN new_id;
END;
$$;

CREATE OR REPLACE FUNCTION admin_delete_menu_item(p_id uuid, secret_passcode text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
BEGIN
  IF NOT verify_owner_passcode(secret_passcode) THEN
    RAISE EXCEPTION 'not authorized';
  END IF;
  DELETE FROM menu_items WHERE id = p_id;
END;
$$;

CREATE OR REPLACE FUNCTION admin_upsert_seller(
  p_id uuid, p_name text, p_description text, p_area text, p_image_url text,
  p_is_active boolean, secret_passcode text
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  new_id uuid;
BEGIN
  IF NOT verify_owner_passcode(secret_passcode) THEN
    RAISE EXCEPTION 'not authorized';
  END IF;
  IF p_name IS NULL OR trim(p_name) = '' THEN
    RAISE EXCEPTION 'name is required';
  END IF;

  IF p_id IS NULL THEN
    INSERT INTO sellers (name, description, area, image_url, is_sample, is_active)
    VALUES (p_name, p_description, p_area, p_image_url, false, coalesce(p_is_active, true))
    RETURNING id INTO new_id;
  ELSE
    UPDATE sellers SET
      name = p_name, description = p_description, area = p_area, image_url = p_image_url,
      is_sample = false, is_active = coalesce(p_is_active, true)
    WHERE id = p_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'seller not found'; END IF;
    new_id := p_id;
  END IF;
  RETURN new_id;
END;
$$;

CREATE OR REPLACE FUNCTION admin_delete_seller(p_id uuid, secret_passcode text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
BEGIN
  IF NOT verify_owner_passcode(secret_passcode) THEN
    RAISE EXCEPTION 'not authorized';
  END IF;
  DELETE FROM sellers WHERE id = p_id;
END;
$$;

CREATE OR REPLACE FUNCTION admin_get_orders(secret_passcode text)
RETURNS TABLE (
  id uuid, customer_name text, customer_phone text, delivery_address text,
  notes text, items jsonb, total_usd numeric, total_zwg numeric,
  status text, created_at timestamptz
)
LANGUAGE sql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
  SELECT id, customer_name, customer_phone, delivery_address, notes, items,
         total_usd, total_zwg, status, created_at
  FROM orders
  WHERE verify_owner_passcode(secret_passcode)
$$;

CREATE OR REPLACE FUNCTION admin_update_order_status(p_id uuid, p_status text, secret_passcode text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
BEGIN
  IF NOT verify_owner_passcode(secret_passcode) THEN
    RAISE EXCEPTION 'not authorized';
  END IF;
  IF p_status NOT IN ('new', 'confirmed', 'preparing', 'out_for_delivery', 'delivered', 'cancelled') THEN
    RAISE EXCEPTION 'invalid status';
  END IF;
  UPDATE orders SET status = p_status WHERE id = p_id;
END;
$$;

CREATE OR REPLACE FUNCTION admin_set_rate(current_passcode text, p_rate numeric, secret_passcode text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
BEGIN
  IF NOT verify_owner_passcode(secret_passcode) THEN
    RAISE EXCEPTION 'not authorized';
  END IF;
  IF NOT verify_owner_passcode(current_passcode) THEN
    RAISE EXCEPTION 'current passcode is incorrect';
  END IF;
  IF p_rate IS NULL OR p_rate <= 0 THEN
    RAISE EXCEPTION 'rate must be greater than zero';
  END IF;
  UPDATE app_config SET usd_to_zwg_rate = p_rate, updated_at = now() WHERE id = 1;
END;
$$;

CREATE OR REPLACE FUNCTION admin_set_whatsapp(current_passcode text, p_number text, secret_passcode text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
BEGIN
  IF NOT verify_owner_passcode(secret_passcode) THEN
    RAISE EXCEPTION 'not authorized';
  END IF;
  IF NOT verify_owner_passcode(current_passcode) THEN
    RAISE EXCEPTION 'current passcode is incorrect';
  END IF;
  UPDATE app_config SET whatsapp_number = p_number, updated_at = now() WHERE id = 1;
END;
$$;

REVOKE EXECUTE ON FUNCTION admin_get_orders(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION admin_get_orders(text) TO anon, authenticated;
