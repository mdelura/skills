const test = require('node:test');
const assert = require('node:assert');
const { priceCart } = require('../src/cart');

test('charges flat shipping under threshold', () => {
  const r = priceCart([{ unitPriceCents: 1000, quantity: 2 }]);
  assert.strictEqual(r.shippingCents, 499);
});

test('free shipping over threshold', () => {
  const r = priceCart([{ unitPriceCents: 3000, quantity: 2 }]);
  assert.strictEqual(r.shippingCents, 0);
});
