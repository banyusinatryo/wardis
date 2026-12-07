const db = require('../config/database');

exports.getAllStores = (req, res) => {
  try {
    const { verified } = req.query;
    let query = `
      SELECT 
        s.id, 
        s.user_id as userId, 
        s.nama_toko as namaToko, 
        s.alamat_toko as alamatToko, 
        s.jenis_disabilitas as jenisDisabilitas, 
        s.kota, 
        s.deskripsi_toko as deskripsiToko,
        s.foto_toko as fotoToko,
        s.is_verified as isVerified,
        s.created_at as createdAt,
        u.nama as pemilikNama,
        u.email as pemilikEmail,
        u.no_hp as pemilikNoHp,
        (SELECT COUNT(*) FROM products p WHERE p.store_id = s.id) as totalProduk
      FROM stores s
      JOIN users u ON s.user_id = u.id
      WHERE 1=1
    `;
    const params = [];

    if (verified !== undefined) {
      query += ` AND s.is_verified = ?`;
      params.push(verified === '1' || verified === 'true' ? 1 : 0);
    }

    query += ` ORDER BY s.created_at DESC`;

    const stores = db.prepare(query).all(...params);

    const formatted = stores.map((item) => ({
      ...item,
      isVerified: item.isVerified === 1
    }));

    return res.json({
      success: true,
      count: formatted.length,
      data: formatted
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

exports.getStoreById = (req, res) => {
  try {
    const { id } = req.params;

    const store = db.prepare(`
      SELECT 
        s.id, 
        s.user_id as userId, 
        s.nama_toko as namaToko, 
        s.alamat_toko as alamatToko, 
        s.jenis_disabilitas as jenisDisabilitas, 
        s.kota, 
        s.deskripsi_toko as deskripsiToko,
        s.foto_toko as fotoToko,
        s.is_verified as isVerified,
        s.catatan_verifikasi as catatanVerifikasi,
        s.created_at as createdAt,
        u.nama as pemilikNama,
        u.email as pemilikEmail,
        u.no_hp as pemilikNoHp
      FROM stores s
      JOIN users u ON s.user_id = u.id
      WHERE s.id = ?
    `).get(id);

    if (!store) {
      return res.status(404).json({ success: false, message: 'Toko tidak ditemukan.' });
    }

    const products = db.prepare(`
      SELECT id, nama_produk as nama, kategori, harga, deskripsi, stok, image_url as imageUrl
      FROM products
      WHERE store_id = ?
      ORDER BY created_at DESC
    `).all(id);

    return res.json({
      success: true,
      data: {
        ...store,
        isVerified: store.isVerified === 1,
        products
      }
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

exports.updateMyStore = (req, res) => {
  try {
    const { namaToko, alamatToko, jenisDisabilitas, kota, deskripsiToko, fotoToko } = req.body;

    const existing = db.prepare('SELECT * FROM stores WHERE user_id = ?').get(req.user.id);
    if (!existing) {
      return res.status(404).json({ success: false, message: 'Toko tidak ditemukan.' });
    }

    const updatedNama = namaToko || existing.nama_toko;
    const updatedAlamat = alamatToko || existing.alamat_toko;
    const updatedJenis = jenisDisabilitas || existing.jenis_disabilitas;
    const updatedKota = kota || existing.kota;
    const updatedDeskripsi = deskripsiToko !== undefined ? deskripsiToko : (existing.deskripsi_toko || '');
    const updatedFoto = fotoToko === '' ? null : (fotoToko !== undefined ? fotoToko : existing.foto_toko);

    db.prepare(`
      UPDATE stores
      SET nama_toko = ?, alamat_toko = ?, jenis_disabilitas = ?, kota = ?, deskripsi_toko = ?, foto_toko = ?
      WHERE id = ?
    `).run(updatedNama, updatedAlamat, updatedJenis, updatedKota, updatedDeskripsi, updatedFoto, existing.id);

    return res.json({
      success: true,
      message: 'Profil toko berhasil diperbarui!',
      data: {
        id: existing.id,
        userId: existing.user_id,
        namaToko: updatedNama,
        alamatToko: updatedAlamat,
        jenisDisabilitas: updatedJenis,
        kota: updatedKota,
        deskripsiToko: updatedDeskripsi,
        fotoToko: updatedFoto,
        isVerified: existing.is_verified === 1
      }
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};
