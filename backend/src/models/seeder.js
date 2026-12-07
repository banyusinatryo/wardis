const bcrypt = require('bcryptjs');
const db = require('../config/database');

function seedDatabase() {
  const userCount = db.prepare('SELECT COUNT(*) as count FROM users').get().count;
  if (userCount > 0) {
    console.log('ℹ️ Basis data WARDIS sudah memiliki data. Melewati proses seeding.');
    return;
  }

  console.log('🌱 Menjalankan Seeding data awal WARDIS...');

  const salt = bcrypt.genSaltSync(10);
  const hashAdmin = bcrypt.hashSync('admin123', salt);
  const hashPenjual = bcrypt.hashSync('penjual123', salt);
  const hashPembeli = bcrypt.hashSync('pembeli123', salt);

  // 1. Insert Users
  const insertUser = db.prepare(`
    INSERT INTO users (id, nama, email, password, role, no_hp, status)
    VALUES (?, ?, ?, ?, ?, ?, ?)
  `);

  insertUser.run('u-admin-1', 'Administrator WARDIS', 'admin@wardis.id', hashAdmin, 'admin', '081299990001', 'aktif');
  insertUser.run('u-seller-1', 'Budi Hartono (Netra)', 'budi@disabilitas.id', hashPenjual, 'penjual', '081234567890', 'aktif');
  insertUser.run('u-seller-2', 'Siti Rahma (Tuli)', 'siti@disabilitas.id', hashPenjual, 'penjual', '081345678901', 'aktif');
  insertUser.run('u-seller-3', 'Joko Susilo (Daksa)', 'joko@disabilitas.id', hashPenjual, 'penjual', '081456789012', 'aktif');
  insertUser.run('u-buyer-1', 'Banyu Sinatryo', 'pembeli@wardis.id', hashPembeli, 'pembeli', '081567890123', 'aktif');

  // 2. Insert Stores
  const insertStore = db.prepare(`
    INSERT INTO stores (id, user_id, nama_toko, alamat_toko, jenis_disabilitas, kota, is_verified, catatan_verifikasi)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
  `);

  insertStore.run(
    's-store-1',
    'u-seller-1',
    'Karya Netra Mandiri',
    'Jl. Anggrek No. 12, Sukajadi',
    'Tunanetra',
    'Bandung',
    1,
    'Terverifikasi resmi melalui SLB Negeri A Bandung'
  );

  insertStore.run(
    's-store-2',
    'u-seller-2',
    'Batik Tuli Berdaya',
    'Jl. Kauman No. 45',
    'Tunarungu / Tuli',
    'Pekalongan',
    1,
    'Terverifikasi melalui Komunitas GERKATIN Pekalongan'
  );

  insertStore.run(
    's-store-3',
    'u-seller-3',
    'Kue Kering Kasih',
    'Jl. Dharmawangsa No. 88',
    'Daksa / Fisik',
    'Surabaya',
    0,
    'Menunggu review kartu tanda disabilitas oleh Admin'
  );

  // 3. Insert Products
  const insertProduct = db.prepare(`
    INSERT INTO products (id, store_id, nama_produk, kategori, harga, deskripsi, stok, image_url)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
  `);

  insertProduct.run(
    'p-1',
    's-store-1',
    'Anyaman Bambu Ramah Lingkungan',
    'Kerajinan Tangan',
    45000,
    'Kerajinan anyaman bambu multifungsi ramah lingkungan dibuat dengan ketelitian sentuhan tangan tunanetra.',
    20,
    'https://images.unsplash.com/photo-1544816155-12df9643f363?auto=format&fit=crop&w=500&q=80'
  );

  insertProduct.run(
    'p-2',
    's-store-1',
    'Keset Kaki Tenun Tangan',
    'Kerajinan Tangan',
    25000,
    'Keset kaki lembut terbuat dari serat perca pilihan, nyaman di telapak kaki dan tahan lama.',
    35,
    'https://images.unsplash.com/photo-1600185365483-26d7a4cc7519?auto=format&fit=crop&w=500&q=80'
  );

  insertProduct.run(
    'p-3',
    's-store-1',
    'Tas Tote Kanvas Lukis Netra',
    'Aksesoris',
    75000,
    'Tas kanvas tebal dengan motif abstrak tekstur taktil yang unik dan bernilai estetika tinggi.',
    15,
    'https://images.unsplash.com/photo-1544816155-12df9643f363?auto=format&fit=crop&w=500&q=80'
  );

  insertProduct.run(
    'p-4',
    's-store-2',
    'Kain Batik Tulis Motif Truntum',
    'Pakaian',
    180000,
    'Kain batik tulis halus karya pembatik tuli dengan pewarna alam ramah lingkungan.',
    8,
    'https://images.unsplash.com/photo-1584917865442-de89df76afd3?auto=format&fit=crop&w=500&q=80'
  );

  insertProduct.run(
    'p-5',
    's-store-2',
    'Dompet Batik Perca Nusantara',
    'Aksesoris',
    35000,
    'Dompet koin dan kartu berdesain etnik nusantara dengan resleting kuat dan jahitan rapi.',
    50,
    'https://images.unsplash.com/photo-1600185365483-26d7a4cc7519?auto=format&fit=crop&w=500&q=80'
  );

  insertProduct.run(
    'p-6',
    's-store-3',
    'Kue Kering Nastar Wisman Keju',
    'Makanan',
    65000,
    'Nastar lezat dengan selai nanas asli buatan rumahan dan taburan keju edam gurih.',
    25,
    'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=500&q=80'
  );

  // 4. Insert Initial Sample Order
  const insertOrder = db.prepare(`
    INSERT INTO orders (id, user_id, total_harga, status_pesanan, metode_pembayaran, nomor_resi, alamat_pengiriman, catatan, snap_token)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
  `);

  insertOrder.run(
    'ord-1001',
    'u-buyer-1',
    70000,
    'Diproses',
    'Virtual Account Midtrans Sandbox',
    'WRD-EXP-202611-001',
    'Jl. Ir. H. Djuanda No. 100, Tangerang Selatan',
    'Tolong dibungkus bubble wrap yang tebal ya kak.',
    'snap-token-sim-1001'
  );

  // 5. Insert Order Details
  const insertDetail = db.prepare(`
    INSERT INTO order_details (id, order_id, product_id, nama_produk, harga_satuan, jumlah, subtotal)
    VALUES (?, ?, ?, ?, ?, ?, ?)
  `);

  insertDetail.run('od-1', 'ord-1001', 'p-1', 'Anyaman Bambu Ramah Lingkungan', 45000, 1, 45000);
  insertDetail.run('od-2', 'ord-1001', 'p-2', 'Keset Kaki Tenun Tangan', 25000, 1, 25000);

  console.log('✅ Seeding berhasil! Data toko disabilitas, produk, dan transaksi siap digunakan.');
}

module.exports = { seedDatabase };
