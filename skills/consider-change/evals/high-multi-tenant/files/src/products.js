const { db } = require('./db');

function listProducts() {
  return db.prepare('SELECT id, sku, name, price_cents, stock FROM products').all();
}

function getProduct(id) {
  return db.prepare('SELECT * FROM products WHERE id = ?').get(id);
}

module.exports = { listProducts, getProduct };
