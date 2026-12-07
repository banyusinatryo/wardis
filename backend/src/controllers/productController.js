const { randomUUID } = require('crypto');
const db = require('../config/database');

exports.getAllProducts = (req, res) => {
  try {
    const { search, category, store_id } = req.query;

    let query = `
      SELECT 
        p.id, 
        p.store_id as storeId, 
        p.nama_produk as nama, 
        p.kategori, 
        p.harga, 
        p.deskripsi, 
        p.stok, 
        p.image_url as imageUrl,
        p.created_at as createdAt,
        s.nama_toko as storeName,
        s.jenis_disabilitas as storeDisability,
        s.kota as storeCity,
        s.is_verified as storeVerified
      FROM products p
      JOIN stores s ON p.store_id = s.id
      WHERE 1=1
    `;
    const params = [];

    if (search && search.trim() !== '') {
      query += ` AND (p.nama_produk LIKE ? OR p.deskripsi LIKE ? OR s.nama_toko LIKE ?)`;
      const s = `%${search.trim()}%`;
      params.push(s, s, s);
    }

    if (category && category.trim() !== '' && category.toLowerCase() !== 'semua') {
      query += ` AND p.kategori = ?`;
      params.push(category.trim());
    }

    if (store_id) {
      query += ` AND p.store_id = ?`;
      params.push(store_id);
    }

    query += ` ORDER BY p.created_at DESC`;

    const products = db.prepare(query).all(...params);

    // Format boolean isVerified
    const formatted = products.map((item) => ({
      ...item,
      storeVerified: item.storeVerified === 1
    }));

    return res.json({
      success: true,
      count: formatted.length,
      data: formatted
    });
  } catch (error) {
    console.error('Error saat getAllProducts:', error);
    return res.status(500).json({ success: false, message: error.message });
  }
};

exports.getProductById = (req, res) => {
  try {
    const { id } = req.params;
    const product = db.prepare(`
      SELECT 
        p.id, 
        p.store_id as storeId, 
        p.nama_produk as nama, 
        p.kategori, 
        p.harga, 
        p.deskripsi, 
        p.stok, 
        p.image_url as imageUrl,
        p.created_at as createdAt,
        s.nama_toko as storeName,
        s.jenis_disabilitas as storeDisability,
        s.alamat_toko as storeAddress,
        s.kota as storeCity,
        s.is_verified as storeVerified
      FROM products p
      JOIN stores s ON p.store_id = s.id
      WHERE p.id = ?
    `).get(id);

    if (!product) {
      return res.status(404).json({ success: false, message: 'Produk tidak ditemukan.' });
    }

    return res.json({
      success: true,
      data: {
        ...product,
        storeVerified: product.storeVerified === 1
      }
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

exports.createProduct = (req, res) => {
  try {
    const { nama, kategori = 'Kerajinan Tangan', harga, deskripsi, stok = 0, imageUrl } = req.body;

    if (!nama || !harga) {
      return res.status(400).json({
        success: false,
        message: 'Nama produk dan harga wajib diisi.'
      });
    }

    // Cari store_id dari user yang login
    const store = db.prepare('SELECT id FROM stores WHERE user_id = ?').get(req.user.id);
    if (!store) {
      return res.status(403).json({
        success: false,
        message: 'Anda belum memiliki toko terdaftar untuk menambahkan produk.'
      });
    }

    const productId = 'p-' + randomUUID();
    const defaultImage = imageUrl || 'https://images.unsplash.com/photo-1544816155-12df9643f363?auto=format&fit=crop&w=500&q=80';

    const insert = db.prepare(`
      INSERT INTO products (id, store_id, nama_produk, kategori, harga, deskripsi, stok, image_url)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    `);

    insert.run(productId, store.id, nama, kategori, parseInt(harga), deskripsi || '', parseInt(stok), defaultImage);

    return res.status(201).json({
      success: true,
      message: 'Produk berhasil ditambahkan ke katalog toko Anda!',
      data: {
        id: productId,
        storeId: store.id,
        nama,
        kategori,
        harga: parseInt(harga),
        deskripsi: deskripsi || '',
        stok: parseInt(stok),
        imageUrl: defaultImage
      }
    });
  } catch (error) {
    console.error('Error createProduct:', error);
    return res.status(500).json({ success: false, message: error.message });
  }
};

exports.updateProduct = (req, res) => {
  try {
    const { id } = req.params;
    const { nama, kategori, harga, deskripsi, stok, imageUrl } = req.body;

    // Verifikasi kepemilikan produk oleh user yang login
    const existing = db.prepare(`
      SELECT p.* FROM products p
      JOIN stores s ON p.store_id = s.id
      WHERE p.id = ? AND s.user_id = ?
    `).get(id, req.user.id);

    if (!existing) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan atau bukan milik toko Anda.'
      });
    }

    const updatedNama = nama !== undefined ? nama : existing.nama_produk;
    const updatedKategori = kategori !== undefined ? kategori : existing.kategori;
    const updatedHarga = harga !== undefined ? parseInt(harga) : existing.harga;
    const updatedDeskripsi = deskripsi !== undefined ? deskripsi : existing.deskripsi;
    const updatedStok = stok !== undefined ? parseInt(stok) : existing.stok;
    const updatedImage = imageUrl !== undefined ? imageUrl : existing.image_url;

    db.prepare(`
      UPDATE products 
      SET nama_produk = ?, kategori = ?, harga = ?, deskripsi = ?, stok = ?, image_url = ?
      WHERE id = ?
    `).run(updatedNama, updatedKategori, updatedHarga, updatedDeskripsi, updatedStok, updatedImage, id);

    return res.json({
      success: true,
      message: 'Data produk berhasil diperbarui!',
      data: {
        id,
        storeId: existing.store_id,
        nama: updatedNama,
        kategori: updatedKategori,
        harga: updatedHarga,
        deskripsi: updatedDeskripsi,
        stok: updatedStok,
        imageUrl: updatedImage
      }
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

exports.deleteProduct = (req, res) => {
  try {
    const { id } = req.params;

    // Cek kepemilikan
    const existing = db.prepare(`
      SELECT p.id FROM products p
      JOIN stores s ON p.store_id = s.id
      WHERE p.id = ? AND s.user_id = ?
    `).get(id, req.user.id);

    if (!existing) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan atau bukan milik toko Anda.'
      });
    }

    db.prepare('DELETE FROM products WHERE id = ?').run(id);

    return res.json({
      success: true,
      message: 'Produk berhasil dihapus dari katalog.'
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};
