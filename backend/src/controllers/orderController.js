const { randomUUID } = require('crypto');
const db = require('../config/database');

exports.createOrder = (req, res) => {
  try {
    const {
      items,
      alamatPengiriman,
      metodePembayaran = 'Virtual Account Midtrans Sandbox',
      catatan = '',
      statusPesanan
    } = req.body;

    const initialStatus = statusPesanan === 'Diproses' ? 'Diproses' : 'Menunggu Pembayaran';

    if (!items || !Array.isArray(items) || items.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Keranjang belanja kosong. Pilih produk terlebih dahulu.'
      });
    }

    if (!alamatPengiriman || alamatPengiriman.trim() === '') {
      return res.status(400).json({
        success: false,
        message: 'Alamat pengiriman wajib diisi.'
      });
    }

    // Hitung total harga & validasi produk
    let totalHarga = 0;
    const validatedItems = [];

    for (const item of items) {
      const prod = db.prepare('SELECT id, nama_produk, harga, stok FROM products WHERE id = ?').get(item.productId);
      if (!prod) {
        return res.status(404).json({
          success: false,
          message: `Produk dengan ID ${item.productId} tidak ditemukan.`
        });
      }

      const qty = parseInt(item.quantity) || 1;
      const subtotal = prod.harga * qty;
      totalHarga += subtotal;

      validatedItems.push({
        productId: prod.id,
        namaProduk: prod.nama_produk,
        hargaSatuan: prod.harga,
        jumlah: qty,
        subtotal
      });
    }

    // Tambahkan ongkir simulasi flat Rp 10.000 jika subtotal < 100.000
    const ongkir = totalHarga >= 100000 ? 0 : 10000;
    const grandTotal = totalHarga + ongkir;

    const orderId = 'ord-' + Date.now().toString().slice(-6);
    const snapToken = 'snap-token-' + randomUUID().slice(0, 8);
    const nomorResi = 'WRD-' + Math.floor(10000000 + Math.random() * 90000000);

    // Simpan ke tabel orders
    const insertOrder = db.prepare(`
      INSERT INTO orders (id, user_id, total_harga, status_pesanan, metode_pembayaran, nomor_resi, alamat_pengiriman, catatan, snap_token)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    `);

    insertOrder.run(
      orderId,
      req.user.id,
      grandTotal,
      initialStatus,
      metodePembayaran,
      nomorResi,
      alamatPengiriman,
      catatan,
      snapToken
    );

    // Simpan rincian ke tabel order_details
    const insertDetail = db.prepare(`
      INSERT INTO order_details (id, order_id, product_id, nama_produk, harga_satuan, jumlah, subtotal)
      VALUES (?, ?, ?, ?, ?, ?, ?)
    `);

    for (const vItem of validatedItems) {
      const detailId = 'od-' + randomUUID();
      insertDetail.run(
        detailId,
        orderId,
        vItem.productId,
        vItem.namaProduk,
        vItem.hargaSatuan,
        vItem.jumlah,
        vItem.subtotal
      );

      // Kurangi stok produk
      db.prepare('UPDATE products SET stok = MAX(0, stok - ?) WHERE id = ?').run(vItem.jumlah, vItem.productId);
    }

    return res.status(201).json({
      success: true,
      message: 'Pesanan berhasil dibuat!',
      data: {
        orderId,
        grandTotal,
        ongkir,
        metodePembayaran,
        statusPesanan: initialStatus,
        nomorResi,
        alamatPengiriman,
        catatan,
        snapToken,
        items: validatedItems
      }
    });
  } catch (error) {
    console.error('Error createOrder:', error);
    return res.status(500).json({ success: false, message: error.message });
  }
};

exports.getMyOrders = (req, res) => {
  try {
    const orders = db.prepare(`
      SELECT o.*, u.nama as namaPembeli
      FROM orders o
      JOIN users u ON o.user_id = u.id
      WHERE o.user_id = ?
      ORDER BY o.created_at DESC
    `).all(req.user.id);

    const result = orders.map((ord) => {
      const details = db.prepare(`
        SELECT od.*, p.image_url as imageUrl, p.store_id as storeId, s.nama_toko as namaToko
        FROM order_details od
        LEFT JOIN products p ON od.product_id = p.id
        LEFT JOIN stores s ON p.store_id = s.id
        WHERE od.order_id = ?
      `).all(ord.id);

      return {
        id: ord.id,
        userId: ord.user_id,
        namaPembeli: ord.namaPembeli || 'Pembeli',
        totalHarga: ord.total_harga,
        statusPesanan: ord.status_pesanan,
        metodePembayaran: ord.metode_pembayaran,
        nomorResi: ord.nomor_resi,
        alamatPengiriman: ord.alamat_pengiriman,
        catatan: ord.catatan,
        snapToken: ord.snap_token,
        tanggal: ord.tanggal,
        items: details
      };
    });

    return res.json({
      success: true,
      count: result.length,
      data: result
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

exports.getSellerOrders = (req, res) => {
  try {
    // Ambil store milik seller
    const store = db.prepare('SELECT id FROM stores WHERE user_id = ?').get(req.user.id);
    if (!store) {
      return res.status(403).json({ success: false, message: 'Toko tidak ditemukan.' });
    }

    // Ambil order yang memuat produk dari toko ini
    const orders = db.prepare(`
      SELECT DISTINCT 
        o.id, 
        o.user_id as userId, 
        o.total_harga as totalHarga, 
        o.status_pesanan as statusPesanan, 
        o.metode_pembayaran as metodePembayaran, 
        o.nomor_resi as nomorResi, 
        o.alamat_pengiriman as alamatPengiriman, 
        o.catatan,
        o.tanggal,
        u.nama as namaPembeli,
        u.no_hp as noHpPembeli
      FROM orders o
      JOIN order_details od ON o.id = od.order_id
      JOIN products p ON od.product_id = p.id
      JOIN users u ON o.user_id = u.id
      WHERE p.store_id = ?
      ORDER BY o.created_at DESC
    `).all(store.id);

    const result = orders.map((ord) => {
      const details = db.prepare(`
        SELECT od.*, p.image_url as imageUrl, p.store_id as storeId, s.nama_toko as namaToko
        FROM order_details od
        JOIN products p ON od.product_id = p.id
        JOIN stores s ON p.store_id = s.id
        WHERE od.order_id = ? AND p.store_id = ?
      `).all(ord.id, store.id);

      return {
        ...ord,
        items: details
      };
    });

    return res.json({
      success: true,
      count: result.length,
      data: result
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};

exports.updateOrderStatus = (req, res) => {
  try {
    const { id } = req.params;
    const { status, nomorResi } = req.body;

    const validStatuses = ['Menunggu Pembayaran', 'Diproses', 'Dikirim', 'Selesai', 'Dibatalkan'];
    if (!status || !validStatuses.includes(status)) {
      return res.status(400).json({
        success: false,
        message: `Status tidak valid. Pilihan: ${validStatuses.join(', ')}`
      });
    }

    const order = db.prepare('SELECT * FROM orders WHERE id = ?').get(id);
    if (!order) {
      return res.status(404).json({ success: false, message: 'Pesanan tidak ditemukan.' });
    }

    const resi = nomorResi || order.nomor_resi;

    db.prepare('UPDATE orders SET status_pesanan = ?, nomor_resi = ? WHERE id = ?').run(status, resi, id);

    return res.json({
      success: true,
      message: `Status pesanan #${id} berhasil diubah menjadi "${status}".`,
      data: {
        id,
        statusPesanan: status,
        nomorResi: resi
      }
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};
