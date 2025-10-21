require('dotenv').config(); 
const express = require('express');
const fs = require('fs');
const path = require('path');
const cors = require('cors');
const orderRoute = require('./routes/orderRoute');
const rateLimiter = require('./middlewares/ratelimiter');

const searchRoute = require('./routes/searchRoute');
const healthRoute = require('./routes/healthRoute');

const app = express();
const PORT = process.env.PORT || 3000;
const LOG_PATH = path.join(__dirname, 'logs', 'access.log');

// Middleware
app.use(express.json({ limit: '1mb' }));
app.use('/order', orderRoute);
app.use(cors());
app.use(rateLimiter);

// Simple access logger
app.use((req, res, next) => {
  const start = Date.now();
  res.on('finish', () => {
    const ms = Date.now() - start;
    const line = `${new Date().toISOString()} ${req.method} ${req.originalUrl} ${res.statusCode} ${ms}ms\n`;
    fs.appendFile(LOG_PATH, line, () => {});
  });
  next();
});

// Routes
app.use('/search', searchRoute);
app.use('/health', healthRoute);

// Root
app.get('/', (req, res) => {
  res.json({ ok: true, message: 'ScrapingBee Walmart Proxy Running' });
});

// Global error handler
app.use((err, req, res, next) => {
  console.error('Unhandled error:', err);
  res.status(500).json({ error: 'internal_server_error', message: String(err) });
});

app.listen(PORT, () => {
  console.log(`✅ ScrapingBee proxy running on http://localhost:${PORT}`);
});