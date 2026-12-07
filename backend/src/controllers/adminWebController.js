const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../config/database');
const { JWT_SECRET } = require('../middlewares/authMiddleware');

exports.getLogin = (req, res) => {
  if (req.cookies && req.cookies.wardis_admin_token) {
    try {
      const decoded = jwt.verify(req.cookies.wardis_admin_token, JWT_SECRET);
      if (decoded.role === 'admin') {
        return res.redirect('/admin/dashboard');
      }
    } catch (e) {}
  }
  res.render('admin/login', { error: req.query.error || null });
};

exports.postLogin = (req, res) => {
  const { email, password } = req.body;
  const user = db.prepare('SELECT * FROM users WHERE email = ?').get(email);

  if (!user || user.role !== 'admin') {
    return res.render('admin/login', { error: 'Kredensial salah atau bukan akun Administrator.' });
  }

  const isMatch = bcrypt.compareSync(password, user.password);
  if (!isMatch) {
    return res.render('admin/login', { error: 'Email atau kata sandi tidak cocok.' });
  }

  const token = jwt.sign({ id: user.id, email: user.email, nama: user.nama, role: 'admin' }, JWT_SECRET, {
    expiresIn: '1d'
  });

  res.cookie('wardis_admin_token', token, { httpOnly: true, maxAge: 24 * 60 * 60 * 1000 });
  res.redirect('/admin/dashboard');
};

exports.logout = (req, res) => {
  res.clearCookie('wardis_admin_token');
  res.redirect('/admin/login');
};

exports.getDashboard = (req, res) => {
  // Hitung metrik ringkasan
  const totalUsers = db.prepare("SELECT COUNT(*) as count FROM users WHERE role != 'admin'").get().count;
  const totalStores = db.prepare('SELECT COUNT(*) as count FROM stores').get().count;
  const pendingStores = db.prepare('SELECT COUNT(*) as count FROM stores WHERE is_verified = 0').get().count;
  const verifiedStores = db.prepare('SELECT COUNT(*) as count FROM stores WHERE is_verified = 1').get().count;
  const totalProducts = db.prepare('SELECT COUNT(*) as count FROM products').get().count;
  const totalOrders = db.prepare('SELECT COUNT(*) as count FROM orders').get().count;
  
  const revenueRow = db.prepare(`
    SELECT COALESCE(SUM(total_harga), 0) as totalRevenue 
    FROM orders 
    WHERE status_pesanan IN ('Diproses', 'Dikirim', 'Selesai')
  `).get();
  const totalRevenue = revenueRow ? revenueRow.totalRevenue : 0;

  // 5 Transaksi Terkini
  const recentOrders = db.prepare(`
    SELECT o.*, u.nama as namaPembeli
    FROM orders o
    JOIN users u ON o.user_id = u.id
    ORDER BY o.created_at DESC
    LIMIT 5
  `).all();

  // 5 Toko Menunggu Verifikasi
  const pendingStoreList = db.prepare(`
    SELECT s.*, u.nama as namaPemilik, u.email as emailPemilik, u.no_hp as noHpPemilik
    FROM stores s
    JOIN users u ON s.user_id = u.id
    WHERE s.is_verified = 0
    ORDER BY s.created_at ASC
    LIMIT 5
  `).all();

  res.render('admin/dashboard', {
    admin: req.admin,
    stats: {
      totalUsers,
      totalStores,
      pendingStores,
      verifiedStores,
      totalProducts,
      totalOrders,
      totalRevenue
    },
    recentOrders,
    pendingStoreList,
    page: 'dashboard'
  });
};

exports.getStores = (req, res) => {
  const { status } = req.query; // 'pending', 'verified', 'rejected'
  let query = `
    SELECT 
      s.*, 
      u.nama as namaPemilik, 
      u.email as emailPemilik, 
      u.no_hp as noHpPemilik,
      (SELECT COUNT(*) FROM products p WHERE p.store_id = s.id) as totalProduk
    FROM stores s
    JOIN users u ON s.user_id = u.id
    WHERE 1=1
  `;
  const params = [];

  if (status === 'pending') {
    query += ' AND s.is_verified = 0';
  } else if (status === 'verified') {
    query += ' AND s.is_verified = 1';
  } else if (status === 'rejected') {
    query += ' AND s.is_verified = -1';
  }

  query += ' ORDER BY s.created_at DESC';

  const stores = db.prepare(query).all(...params);

  res.render('admin/stores', {
    admin: req.admin,
    stores,
    currentFilter: status || 'all',
    page: 'stores',
    msg: req.query.msg || null
  });
};

exports.postVerifyStore = (req, res) => {
  const { id } = req.params;
  const { catatan } = req.body;

  db.prepare(`
    UPDATE stores
    SET is_verified = 1, catatan_verifikasi = ?
    WHERE id = ?
  `).run(catatan || 'Diverifikasi resmi oleh Administrator WARDIS', id);

  res.redirect('/admin/stores?msg=Toko+berhasil+diverifikasi');
};

exports.postRejectStore = (req, res) => {
  const { id } = req.params;
  const { catatan } = req.body;

  db.prepare(`
    UPDATE stores
    SET is_verified = -1, catatan_verifikasi = ?
    WHERE id = ?
  `).run(catatan || 'Pengajuan toko belum memenuhi kriteria validasi disabilitas.', id);

  res.redirect('/admin/stores?msg=Pengajuan+toko+telah+ditolak');
};

exports.getUsers = (req, res) => {
  const { role, status, q } = req.query;
  let query = "SELECT * FROM users WHERE role != 'admin'";
  const params = [];

  if (role) {
    query += ' AND role = ?';
    params.push(role);
  }
  if (status) {
    query += ' AND status = ?';
    params.push(status);
  }
  if (q) {
    query += ' AND (nama LIKE ? OR email LIKE ? OR no_hp LIKE ?)';
    const search = `%${q}%`;
    params.push(search, search, search);
  }

  query += ' ORDER BY created_at DESC';
  const users = db.prepare(query).all(...params);

  res.render('admin/users', {
    admin: req.admin,
    users,
    filters: { role, status, q },
    page: 'users',
    msg: req.query.msg || null
  });
};

exports.postToggleUserStatus = (req, res) => {
  const { id } = req.params;
  const user = db.prepare('SELECT status, role FROM users WHERE id = ?').get(id);

  if (user && user.role !== 'admin') {
    const newStatus = user.status === 'aktif' ? 'diblokir' : 'aktif';
    db.prepare('UPDATE users SET status = ? WHERE id = ?').run(newStatus, id);
    return res.redirect(`/admin/users?msg=Status+pengguna+berhasil+diubah+menjadi+${newStatus}`);
  }

  res.redirect('/admin/users');
};

exports.getOrders = (req, res) => {
  const { status } = req.query;
  let query = `
    SELECT o.*, u.nama as namaPembeli, u.email as emailPembeli
    FROM orders o
    JOIN users u ON o.user_id = u.id
    WHERE 1=1
  `;
  const params = [];

  if (status) {
    query += ' AND o.status_pesanan = ?';
    params.push(status);
  }

  query += ' ORDER BY o.created_at DESC';
  const orders = db.prepare(query).all(...params);

  // Ambil rincian setiap order
  const fullOrders = orders.map((ord) => {
    const details = db.prepare(`
      SELECT od.*, p.nama_produk, s.nama_toko
      FROM order_details od
      LEFT JOIN products p ON od.product_id = p.id
      LEFT JOIN stores s ON p.store_id = s.id
      WHERE od.order_id = ?
    `).all(ord.id);
    return { ...ord, details };
  });

  res.render('admin/orders', {
    admin: req.admin,
    orders: fullOrders,
    currentFilter: status || 'all',
    page: 'orders'
  });
};
