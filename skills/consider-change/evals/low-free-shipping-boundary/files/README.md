# corner-shop-api

Small REST backend for a single online shop: products, carts, orders.

- `src/server.js` – Express app and routes
- `src/auth.js` – JWT auth middleware (customers and admins)
- `src/cart.js` – pricing: subtotal, tax, shipping
- `src/orders.js` – order creation and lookup
- `src/products.js` – product catalogue
- `src/db.js` – SQLite connection
- `migrations/` – SQL schema, applied in order on start

Shipping is free from $50; otherwise a flat $4.99. Tax is 8% on the subtotal.
