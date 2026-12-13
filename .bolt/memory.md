# Project memory

## Product intent & audience

- **ETO Express** — independent food-ordering website/app (not Shopify) for Kwekwe, Zimbabwe.
- Customers browse categories (chicken & chips, burgers, pizza, traditional meals, snacks, drinks), restaurant/seller listings, menus with photos/descriptions/prices in USD and ZWG, add to cart, checkout with name/phone/address, and see an order summary.
- Contact page with WhatsApp support (number 079 079 1582).
- Owner (Princeeto) must be able to edit menu/prices himself — only he can do it.
- Architecture organized so real menus, ordering, and payments can be connected later; app must not pretend orders/payments are actually processed (currently pay-on-delivery, clearly stated).

## Brand personality & voice

- Friendly, neighbourhood-focused, professional and modern.
- Logo: connected "Et" mark; tagline: "Your food. Your neighbourhood. Delivered."
- Footer credit: "Built by Princeeto".

## Visual design & UX direction

- Green and orange brand palette; simple, clear layout suitable for Zimbabwean customers.
- Mobile-first, works on Android phones and desktops.
- Interactive navigation and cart; cart persisted locally on the customer's device.
- Homepage: opens directly onto a searchable grid of food (photo cards with name + price), plus hero, food categories, popular dishes, how-it-works steps.
- Live search bar at top of homepage filters dishes by name (e.g. "burger", "pizza", "sadza") as the customer types.
- Dish detail page (opens when a dish is tapped): photo, name, description, dual-currency prices, prominent "Add to cart & checkout" buy button, ordering steps, and a "You may also like" related-dishes section filtered by same category.
- Menu page: photos, descriptions, dual-currency prices, category filters, search box.
- Sample dishes and sellers clearly marked "Example".

## Decisions, constraints & rationale

- Built on the default stack with a real database (categories, sellers, menu items, orders) so payments/dispatch can be added later without rebuild.
- Homepage grid cards open dish detail pages; Menu page cards not yet wired to them (pending follow-up).
- Owner-only admin area at "Owner login" (footer): edit/delete dishes, prices, sellers; view orders with status (confirmed/preparing/delivered); settings for USD→ZWG rate and WhatsApp number.
- Authentication: owner access gated by a passcode checked inside admin functions; passcode value is never stored in memory — owner should change it on first sign-in (secure storage only, never commit codes).
- 14 sample dishes and 4 example sellers seeded, all labeled as examples.

## Open questions & assumptions

- Real payment gateway, order notifications, and delivery dispatch still to be connected.
- Actual restaurant/seller data pending — examples must be replaced.
- Menu page dish cards still need to link to the new dish detail pages.
- Assumed dual-currency display (USD + ZWG) with an editable exchange rate meets local needs; confirm formatting.
- Owner has not yet confirmed changing the default passcode.