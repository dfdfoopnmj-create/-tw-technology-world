# TW Admin Dashboard

The production admin dashboard should be a password-protected web panel connected to the same Supabase project.

Required admin modules:
- Products: create/edit/archive products, upload images, set price and stock.
- Orders: view orders, customer phone/address, change status (new/confirmed/shipped/delivered/cancelled).
- Inventory: low-stock alerts.
- Settings: store contact details, delivery fees by governorate, support links.

For safety, create an admin user in Supabase Auth and enforce admin-only Row Level Security policies. Do not put the Supabase service-role key in Flutter or browser code.
