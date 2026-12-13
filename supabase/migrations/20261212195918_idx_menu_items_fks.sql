/*
# Add indexes on menu_items foreign keys

1. Changes
- Index `menu_items.category_id` and `menu_items.seller_id` for faster menu queries.

2. Security: none (indexes only).
*/

CREATE INDEX IF NOT EXISTS idx_menu_items_category ON menu_items (category_id);
CREATE INDEX IF NOT EXISTS idx_menu_items_seller ON menu_items (seller_id);
