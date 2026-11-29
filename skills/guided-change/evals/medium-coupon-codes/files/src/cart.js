const TAX_RATE = 0.08;
const FREE_SHIPPING_THRESHOLD_CENTS = 5000;
const FLAT_SHIPPING_CENTS = 499;

function subtotal(items) {
  return items.reduce((sum, i) => sum + i.unitPriceCents * i.quantity, 0);
}

function shipping(subtotalCents) {
  return subtotalCents > FREE_SHIPPING_THRESHOLD_CENTS ? 0 : FLAT_SHIPPING_CENTS;
}

function priceCart(items) {
  const sub = subtotal(items);
  const tax = Math.round(sub * TAX_RATE);
  const ship = shipping(sub);
  return { subtotalCents: sub, taxCents: tax, shippingCents: ship, totalCents: sub + tax + ship };
}

module.exports = { priceCart, subtotal, shipping, TAX_RATE, FREE_SHIPPING_THRESHOLD_CENTS };
