const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { randomUUID } = require('crypto');
const db = require('../config/database');
const { JWT_SECRET } = require('../middlewares/authMiddleware');

function formatStore(store) {
  if (!store) return null;
  return {
    id: store.id,
    userId: store.user_id,
    namaToko: store.nama_toko,
    alamatToko: store.alamat_toko,
    jenisDisabilitas: store.jenis_disabilitas,
    kota: store.kota,
    deskripsiToko: store.deskripsi_toko || '',
    fotoToko: store.foto_toko || null,
    isVerified: store.is_verified === 1,
    catatanVerifikasi: store.catatan_verifikasi || null
  };
}

exports.register = (req, res) => {
  try {
    const {
      nama,
      email,
      password,
      role = 'pembeli',
      no_hp,
      nama_toko,
      namaToko,
      jenis_disabilitas,
      jenisDisabilitas,
      alamat_toko,
      alamatToko,
      kota,
      deskripsi_toko,
      deskripsiToko,
      foto_toko,
      fotoToko
    } = req.body;

    if (!nama || !email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Nama, email, dan password wajib diisi.'
      });
    }

    if (!['pembeli', 'penjual'].includes(role)) {
      return res.status(400).json({
        success: false,
        message: 'Role yang diizinkan hanya pembeli atau penjual.'
      });
    }

    // Cek apakah email sudah terdaftar
    const existing = db.prepare('SELECT id FROM users WHERE email = ?').get(email);
    if (existing) {
      return res.status(409).json({
        success: false,
        message: 'Email sudah terdaftar. Silakan gunakan email lain atau login.'
      });
    }

    const salt = bcrypt.genSaltSync(10);
    const hashedPassword = bcrypt.hashSync(password, salt);
    const userId = 'u-' + randomUUID();

    // Simpan User
    const insertUser = db.prepare(`
      INSERT INTO users (id, nama, email, password, role, no_hp, status)
      VALUES (?, ?, ?, ?, ?, ?, 'aktif')
    `);
    insertUser.run(userId, nama, email, hashedPassword, role, no_hp || '');

    let storeData = null;
    // Jika mendaftar sebagai penjual, buat data toko (status pending verifikasi)
    if (role === 'penjual') {
      const storeId = 's-' + randomUUID();
      const resolvedNamaToko = (nama_toko || namaToko || `Toko ${nama}`).trim();
      const resolvedAlamat = (alamat_toko || alamatToko || 'Alamat belum diatur').trim();
      const resolvedJenis = (jenis_disabilitas || jenisDisabilitas || 'Tunanetra').trim();
      const resolvedKota = (kota || 'Indonesia').trim();
      const resolvedDeskripsi = (deskripsi_toko || deskripsiToko || '').trim();
      const resolvedFoto = foto_toko || fotoToko || null;

      const insertStore = db.prepare(`
        INSERT INTO stores (id, user_id, nama_toko, alamat_toko, jenis_disabilitas, kota, deskripsi_toko, foto_toko, is_verified)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, 0)
      `);
      insertStore.run(
        storeId,
        userId,
        resolvedNamaToko,
        resolvedAlamat,
        resolvedJenis,
        resolvedKota,
        resolvedDeskripsi,
        resolvedFoto
      );

      storeData = {
        id: storeId,
        userId,
        namaToko: resolvedNamaToko,
        alamatToko: resolvedAlamat,
        jenisDisabilitas: resolvedJenis,
        kota: resolvedKota,
        deskripsiToko: resolvedDeskripsi,
        fotoToko: resolvedFoto,
        isVerified: false
      };
    }

    // Generate JWT token
    const token = jwt.sign({ id: userId, email, role }, JWT_SECRET, { expiresIn: '7d' });

    return res.status(201).json({
      success: true,
      message: 'Registrasi akun berhasil!',
      data: {
        token,
        user: {
          id: userId,
          nama,
          email,
          role,
          noHp: no_hp || ''
        },
        store: storeData
      }
    });
  } catch (error) {
    console.error('Error saat register:', error);
    return res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan pada server saat pendaftaran: ' + error.message
    });
  }
};

exports.login = (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email dan password wajib diisi.'
      });
    }

    const user = db.prepare('SELECT * FROM users WHERE email = ?').get(email);
    if (!user) {
      return res.status(401).json({
        success: false,
        message: 'Email atau kata sandi tidak sesuai.'
      });
    }

    if (user.status === 'diblokir') {
      return res.status(403).json({
        success: false,
        message: 'Akun Anda dinonaktifkan oleh administrator. Hubungi pengelola WARDIS.'
      });
    }

    const isMatch = bcrypt.compareSync(password, user.password);
    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: 'Email atau kata sandi tidak sesuai.'
      });
    }

    // Ambil data toko jika penjual
    let storeData = null;
    if (user.role === 'penjual') {
      const store = db.prepare('SELECT * FROM stores WHERE user_id = ?').get(user.id);
      storeData = formatStore(store);
    }

    const token = jwt.sign({ id: user.id, email: user.email, role: user.role }, JWT_SECRET, {
      expiresIn: '7d'
    });

    return res.json({
      success: true,
      message: 'Login berhasil!',
      data: {
        token,
        user: {
          id: user.id,
          nama: user.nama,
          email: user.email,
          role: user.role,
          noHp: user.no_hp || ''
        },
        store: storeData
      }
    });
  } catch (error) {
    console.error('Error saat login:', error);
    return res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan pada server saat login: ' + error.message
    });
  }
};

exports.getProfile = (req, res) => {
  try {
    const user = db.prepare('SELECT id, nama, email, role, no_hp, status, created_at FROM users WHERE id = ?').get(req.user.id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User tidak ditemukan.' });
    }

    let storeData = null;
    if (user.role === 'penjual') {
      const store = db.prepare('SELECT * FROM stores WHERE user_id = ?').get(user.id);
      storeData = formatStore(store);
    }

    return res.json({
      success: true,
      data: {
        user,
        store: storeData
      }
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};
