const express = require('express');
const { migrate } = require('./db');
const { requireUser, requireAdmin } = require('./auth');
const { listProducts } = require('./products');
const { createOrder, getOrder } = require('./orders');
const { priceCart } = require('./cart');

migrate();
const app = express();
app.use(express.json());

app.get('/products', (req, res) => res.json(listProducts()));

app.post('/cart/quote', (req, res) => res.json(priceCart(req.body.items || [])));

app.post('/orders', requireUser, (req, res) => {
  try {
    res.status(201).json(createOrder(req.user.id, req.body.lines || []));
  } catch (e) {
    res.status(400).json({ error: e.message });
  }
});

app.get('/orders/:id', requireUser, (req, res) => {
  const order = getOrder(Number(req.params.id), req.user.id);
  order ? res.json(order) : res.status(404).json({ error: 'not found' });
});

app.get('/admin/orders', requireAdmin, (req, res) => {
  res.json(require('./db').db.prepare('SELECT * FROM orders ORDER BY created_at DESC').all());
});

app.listen(process.env.PORT || 3000);
