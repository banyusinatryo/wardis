require('dotenv').config();
const express = require('express');
const cors = require('cors');
const cookieParser = require('cookie-parser');
const path = require('node:path');

const { initDatabase } = require('./src/models/initDb');
const { seedDatabase } = require('./src/models/seeder');
const apiRoutes = require('./src/routes/apiRoutes');
const adminRoutes = require('./src/routes/adminRoutes');

const app = express();
const PORT = process.env.PORT || 3000;

// 1. Inisialisasi Database Relasional ERD & Seeding Data Awal
initDatabase();
seedDatabase();

// 2. Middleware Global
app.use(cors());
app.use(express.json({ limit: '5mb' }));
app.use(express.urlencoded({ extended: true, limit: '5mb' }));
app.use(cookieParser());

// 3. Konfigurasi View Engine EJS untuk Website Admin Dashboard
app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'src', 'views'));

// 4. Mount Routes
// REST API untuk Mobile Flutter
app.use('/api', apiRoutes);

// Website Admin Dashboard
app.use('/admin', adminRoutes);

// Redirect Halaman Root ke Admin Dashboard
app.get('/', (req, res) => {
  res.redirect('/admin');
});

// 404 Handler untuk API (Express v5 fallback)
app.use('/api', (req, res) => {
  res.status(404).json({
    success: false,
    message: 'Endpoint API tidak ditemukan.'
  });
});

// Start Server jika dijalankan langsung
let server = null;
if (require.main === module) {
  server = app.listen(PORT, '0.0.0.0', () => {
    console.log(`=======================================================`);
    console.log(`🚀 WARDIS Backend Server & Web Admin Berjalan!`);
    console.log(`📡 URL API Mobile : http://localhost:${PORT}/api`);
    console.log(`💻 Web Dashboard  : http://localhost:${PORT}/admin`);
    console.log(`👤 Admin Default  : admin@wardis.id (password: admin123)`);
    console.log(`=======================================================`);
  });
}

module.exports = { app, server };
