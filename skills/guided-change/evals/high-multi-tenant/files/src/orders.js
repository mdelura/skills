const { db } = require('./db');
const { getProduct } = require('./products');
const { priceCart } = require('./cart');

function createOrder(userId, lines) {
  const items = lines.map(({ productId, quantity }) => {
    const p = getProduct(productId);
    if (!p) throw new Error(`Unknown product ${productId}`);
    if (p.stock < quantity) throw new Error(`Insufficient stock for ${p.sku}`);
    return { productId, quantity, unitPriceCents: p.price_cents };
  });
  const price = priceCart(items);

  const tx = db.transaction(() => {
    const { lastInsertRowid: orderId } = db.prepare(
      `INSERT INTO orders (user_id, subtotal_cents, tax_cents, shipping_cents, total_cents)
       VALUES (?, ?, ?, ?, ?)`
    ).run(userId, price.subtotalCents, price.taxCents, price.shippingCents, price.totalCents);
    const insertItem = db.prepare(
      'INSERT INTO order_items (order_id, product_id, quantity, unit_price_cents) VALUES (?, ?, ?, ?)'
    );
    const decStock = db.prepare('UPDATE products SET stock = stock - ? WHERE id = ?');
    for (const i of items) {
      insertItem.run(orderId, i.productId, i.quantity, i.unitPriceCents);
      decStock.run(i.quantity, i.productId);
    }
    return orderId;
  });
  return { id: tx(), ...price };
}

function getOrder(id, userId) {
  return db.prepare('SELECT * FROM orders WHERE id = ? AND user_id = ?').get(id, userId);
}

module.exports = { createOrder, getOrder };
