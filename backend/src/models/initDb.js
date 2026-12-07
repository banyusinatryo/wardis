const db = require('../config/database');

function initDatabase() {
  // 1. Tabel Users
  db.exec(`
    CREATE TABLE IF NOT EXISTS users (
      id TEXT PRIMARY KEY,
      nama TEXT NOT NULL,
      email TEXT UNIQUE NOT NULL,
      password TEXT NOT NULL,
      role TEXT NOT NULL CHECK(role IN ('admin', 'penjual', 'pembeli')),
      no_hp TEXT,
      status TEXT DEFAULT 'aktif' CHECK(status IN ('aktif', 'diblokir')),
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP
    );
  `);

  // 2. Tabel Stores (Toko Sahabat Disabilitas)
  db.exec(`
    CREATE TABLE IF NOT EXISTS stores (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      nama_toko TEXT NOT NULL,
      alamat_toko TEXT NOT NULL,
      jenis_disabilitas TEXT NOT NULL,
      kota TEXT NOT NULL,
      deskripsi_toko TEXT,
      foto_toko TEXT,
      is_verified INTEGER DEFAULT 0,
      catatan_verifikasi TEXT,
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
    );
  `);

  // Migrasi aman jika kolom deskripsi_toko / foto_toko belum ada di database lama
  const storeCols = db.prepare('PRAGMA table_info(stores)').all().map((c) => c.name);
  if (!storeCols.includes('deskripsi_toko')) {
    db.exec('ALTER TABLE stores ADD COLUMN deskripsi_toko TEXT;');
  }
  if (!storeCols.includes('foto_toko')) {
    db.exec('ALTER TABLE stores ADD COLUMN foto_toko TEXT;');
  }

  // 3. Tabel Products (Katalog Produk)
  db.exec(`
    CREATE TABLE IF NOT EXISTS products (
      id TEXT PRIMARY KEY,
      store_id TEXT NOT NULL,
      nama_produk TEXT NOT NULL,
      kategori TEXT NOT NULL DEFAULT 'Kerajinan Tangan',
      harga INTEGER NOT NULL,
      deskripsi TEXT,
      stok INTEGER NOT NULL DEFAULT 0,
      image_url TEXT,
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (store_id) REFERENCES stores(id) ON DELETE CASCADE
    );
  `);

  // 4. Tabel Orders (Pesanan Pembeli)
  db.exec(`
    CREATE TABLE IF NOT EXISTS orders (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      total_harga INTEGER NOT NULL,
      status_pesanan TEXT NOT NULL DEFAULT 'Menunggu Pembayaran',
      metode_pembayaran TEXT NOT NULL,
      nomor_resi TEXT,
      alamat_pengiriman TEXT,
      catatan TEXT,
      snap_token TEXT,
      tanggal DATETIME DEFAULT CURRENT_TIMESTAMP,
      created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (user_id) REFERENCES users(id)
    );
  `);

  // 5. Tabel Order Details (Rincian Item Pesanan)
  db.exec(`
    CREATE TABLE IF NOT EXISTS order_details (
      id TEXT PRIMARY KEY,
      order_id TEXT NOT NULL,
      product_id TEXT,
      nama_produk TEXT NOT NULL,
      harga_satuan INTEGER NOT NULL,
      jumlah INTEGER NOT NULL,
      subtotal INTEGER NOT NULL,
      FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
      FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL
    );
  `);

  console.log('✅ Skema 5 Tabel Relasional ERD WARDIS berhasil diinisialisasi.');
}

module.exports = { initDatabase };
