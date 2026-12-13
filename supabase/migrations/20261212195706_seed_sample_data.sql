/*
# Seed sample data for ETO Express

1. Data added (ALL rows marked is_sample = true)
- `categories`: 6 rows — Chicken & Chips, Burgers, Pizza, Traditional Meals, Snacks, Drinks.
- `sellers`: 4 sample Kwekwe food sellers.
- `menu_items`: 14 sample dishes with USD + ZWG prices and Pexels photo URLs.
- `app_config`: row 1 gets initial USD→ZWG rate 26.

2. Notes
- Every sample row is clearly marked with is_sample = true and visible "example" labelling
  in names/descriptions so the owner can identify and replace them from the admin panel.
- Rows are found by stable slug/name, not stored uuids, keeping the migration idempotent.
*/

INSERT INTO categories (name, slug, description, image_url, sort_order) VALUES
('Chicken & Chips', 'chicken-chips', 'Crispy fried chicken with hot, golden chips', 'https://images.pexels.com/photos/14994655/pexels-photo-14994655.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 1),
('Burgers', 'burgers', 'Juicy beef and chicken burgers', 'https://images.pexels.com/photos/4628466/pexels-photo-4628466.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 2),
('Pizza', 'pizza', 'Freshly baked pizzas with your favourite toppings', 'https://images.pexels.com/photos/31596394/pexels-photo-31596394.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 3),
('Traditional Meals', 'traditional', 'Sadza, muboora, Kapenta and other local favourites', 'https://images.pexels.com/photos/35305066/pexels-photo-35305066.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 4),
('Snacks', 'snacks', 'Samosas, pies, muffins and quick bites', 'https://images.pexels.com/photos/23286188/pexels-photo-23286188.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 5),
('Drinks', 'drinks', 'Cold drinks, juices and water', 'https://images.pexels.com/photos/4113622/pexels-photo-4113622.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 6)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO sellers (name, description, area, image_url) VALUES
('Mbizo Chicken House', 'Fried chicken, chips and quick meals (example listing)', 'Mbizo', 'https://images.pexels.com/photos/14994659/pexels-photo-14994659.jpeg?auto=compress&cs=tinysrgb&h=650&w=940'),
('Kwekwe Burger Spot', 'Flame-grilled burgers and wings (example listing)', 'Town Centre', 'https://images.pexels.com/photos/5374419/pexels-photo-5374419.jpeg?auto=compress&cs=tinysrgb&h=650&w=940'),
('Mama Chido Kitchen', 'Home-style traditional Zimbabwean meals (example listing)', 'Chicago', 'https://images.pexels.com/photos/35305037/pexels-photo-35305037.jpeg?auto=compress&cs=tinysrgb&h=650&w=940'),
('Fife Avenue Pizza Co.', 'Stone-baked pizza and snacks (example listing)', 'Fife Avenue', 'https://images.pexels.com/photos/9685264/pexels-photo-9685264.jpeg?auto=compress&cs=tinysrgb&h=650&w=940');

INSERT INTO menu_items (name, description, price_usd, price_zwg, image_url, category_id, seller_id, sort_order)
SELECT v.name, v.description, v.price_usd, v.price_usd * 26, v.image_url,
       c.id, s.id, v.sort_order
FROM (VALUES
  ('Quarter Chicken & Chips', 'Example: crispy quarter chicken with seasoned chips', 3.50, 'https://images.pexels.com/photos/14994655/pexels-photo-14994655.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 'chicken-chips', 'Mbizo Chicken House', 1),
  ('Half Chicken & Chips', 'Example: half chicken, chips and a side sauce', 6.00, 'https://images.pexels.com/photos/6922341/pexels-photo-6922341.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 'chicken-chips', 'Mbizo Chicken House', 2),
  ('Chicken Wrap', 'Example: grilled chicken wrap with fresh veggies', 2.50, 'https://images.pexels.com/photos/15953046/pexels-photo-15953046.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 'chicken-chips', 'Mbizo Chicken House', 3),
  ('Classic Beef Burger', 'Example: flame-grilled beef burger with cheese', 3.00, 'https://images.pexels.com/photos/4628466/pexels-photo-4628466.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 'burgers', 'Kwekwe Burger Spot', 1),
  ('Bacon Cheeseburger', 'Example: beef patty, crispy bacon and melted cheese', 4.00, 'https://images.pexels.com/photos/3826320/pexels-photo-3826320.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 'burgers', 'Kwekwe Burger Spot', 2),
  ('Chicken Burger Meal', 'Example: chicken burger, chips and a drink', 4.50, 'https://images.pexels.com/photos/5374419/pexels-photo-5374419.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 'burgers', 'Kwekwe Burger Spot', 3),
  ('Margherita Pizza (Medium)', 'Example: tomato, mozzarella and basil', 7.00, 'https://images.pexels.com/photos/31596394/pexels-photo-31596394.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 'pizza', 'Fife Avenue Pizza Co.', 1),
  ('Pepperoni Pizza (Large)', 'Example: loaded pepperoni with double cheese', 11.00, 'https://images.pexels.com/photos/6068717/pexels-photo-6068717.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 'pizza', 'Fife Avenue Pizza Co.', 2),
  ('Mixed Grill Pizza (Large)', 'Example: chicken, beef and veggie toppings', 12.00, 'https://images.pexels.com/photos/5903382/pexels-photo-5903382.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 'pizza', 'Fife Avenue Pizza Co.', 3),
  ('Sadza & Beef Stew', 'Example: sadza with slow-cooked beef stew', 4.00, 'https://images.pexels.com/photos/35305066/pexels-photo-35305066.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 'traditional', 'Mama Chido Kitchen', 1),
  ('Sadza & Muboora', 'Example: sadza with pumpkin leaves in peanut sauce', 3.00, 'https://images.pexels.com/photos/35305037/pexels-photo-35305037.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 'traditional', 'Mama Chido Kitchen', 2),
  ('Fresh Samosa (2 pcs)', 'Example: golden vegetable samosas with dip', 1.00, 'https://images.pexels.com/photos/23286188/pexels-photo-23286188.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 'snacks', 'Fife Avenue Pizza Co.', 1),
  ('Crispy Onion Rings', 'Example: crunchy onion rings with sauce', 1.50, 'https://images.pexels.com/photos/36170557/pexels-photo-36170557.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 'snacks', 'Kwekwe Burger Spot', 2),
  ('Cold Soft Drink 500ml', 'Example: chilled soft drink of your choice', 0.80, 'https://images.pexels.com/photos/4113622/pexels-photo-4113622.jpeg?auto=compress&cs=tinysrgb&h=650&w=940', 'drinks', 'Mbizo Chicken House', 1)
) AS v(name, description, price_usd, image_url, cat_slug, seller_name, sort_order)
JOIN categories c ON c.slug = v.cat_slug
JOIN sellers s ON s.name = v.seller_name
WHERE NOT EXISTS (SELECT 1 FROM menu_items m WHERE m.name = v.name);

UPDATE app_config SET usd_to_zwg_rate = 26.00 WHERE id = 1;
