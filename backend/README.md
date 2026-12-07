# WARDIS Backend REST API & Web Admin Dashboard

Backend server dan website portal administrator untuk aplikasi **WARDIS (Warung Disabilitas)**, dibangun dengan Node.js, Express, dan basis data relasional SQLite sesuai 5 tabel ERD Bab 3 Tugas Akhir.

---

## 🚀 Cara Menjalankan Server

1. Buka terminal di folder backend:
   ```bash
   cd d:\WARDIS\backend
   ```
2. Jalankan server:
   ```bash
   npm start
   ```
   *(Atau untuk mode auto-reload pengembang: `npm run dev`)*

3. Akses sistem di browser:
   * **Web Admin Portal**: [http://localhost:3000/admin](http://localhost:3000/admin)
   * **API Base URL**: [http://localhost:3000/api](http://localhost:3000/api)
   * **API Health Check**: [http://localhost:3000/api/health](http://localhost:3000/api/health)

---

## 👤 Akun Bawaan (Default Seeder)

| Peran (Role) | Email | Kata Sandi | Keterangan |
|---|---|---|---|
| **Administrator** | `admin@wardis.id` | `admin123` | Akses penuh Web Admin Dashboard |
| **Penjual (Netra)** | `budi@disabilitas.id` | `penjual123` | Pemilik toko *Karya Netra Mandiri* (Terverifikasi) |
| **Penjual (Tuli)** | `siti@disabilitas.id` | `penjual123` | Pemilik toko *Batik Tuli Berdaya* (Terverifikasi) |
| **Penjual (Daksa)** | `joko@disabilitas.id` | `penjual123` | Pemilik toko *Kue Kering Kasih* (Menunggu Verifikasi) |
| **Pembeli** | `pembeli@wardis.id` | `pembeli123` | Akun pembeli umum / disabilitas |

---

## 💻 Fitur Website Dashboard Admin (`/admin`)

1. **Dashboard Utama (`/admin/dashboard`)**:
   * Ringkasan metrik real-time: Total Pengguna, Toko Disabilitas, Toko Menunggu Verifikasi, Katalog Produk, Total Pesanan, dan Total Omset Platform.
   * Notifikasi cepat pengajuan toko disabilitas baru yang perlu divalidasi.
   * Riwayat 5 transaksi terkini di platform.

2. **Verifikasi Toko Sahabat Disabilitas (`/admin/stores`)**:
   * Filter status: *Semua*, *Menunggu Verifikasi*, *Terverifikasi*, *Ditolak*.
   * Validasi komunitas/ragam disabilitas (*Tunanetra*, *Tunarungu*, *Daksa*, dll.).
   * Tombol 1-klik **Setujui** atau **Tolak** dengan catatan verifikasi resmi.

3. **Manajemen Pengguna (`/admin/users`)**:
   * Daftar seluruh pengguna (Pembeli & Penjual).
   * Pencarian berdasarkan nama, email, atau nomor HP.
   * Filter berdasarkan peran (*pembeli* / *penjual*) dan status (*aktif* / *diblokir*).
   * Tombol blokir / aktifkan status akun pengguna.

4. **Monitoring Transaksi (`/admin/orders`)**:
   * Seluruh riwayat transaksi pesanan platform secara menyeluruh.
   * Rincian produk yang dipesan, nama toko disabilitas, nomor resi, metode pembayaran, dan status pesanan.

---

## 📡 Dokumentasi Endpoint REST API Mobile (`/api`)

### 1. Autentikasi (`/api/auth`)
* `POST /api/auth/register`: Mendaftar akun baru (`nama`, `email`, `password`, `role`: `pembeli`/`penjual`, `no_hp`, data toko jika penjual).
* `POST /api/auth/login`: Masuk akun dan menghasilkan token JWT (`email`, `password`).
* `GET /api/auth/profile`: Mengambil profil pengguna aktif (Header: `Authorization: Bearer <token>`).

### 2. Produk (`/api/products`)
* `GET /api/products`: Mengambil katalog produk (Query: `?search=...`, `?category=...`, `?store_id=...`).
* `GET /api/products/:id`: Detail produk lengkap beserta info toko disabilitas.
* `POST /api/products`: Tambah produk baru (Khusus penjual login).
* `PUT /api/products/:id`: Ubah data/harga/stok produk (Khusus penjual pemilik).
* `DELETE /api/products/:id`: Hapus produk dari katalog (Khusus penjual pemilik).

### 3. Toko Disabilitas (`/api/stores`)
* `GET /api/stores`: Daftar seluruh toko binaan disabilitas (`?verified=1` untuk hanya terverifikasi).
* `GET /api/stores/:id`: Profil toko beserta seluruh katalog produknya.
* `PUT /api/stores/profile`: Pembaruan profil toko (Nama toko, alamat, kota, jenis disabilitas).

### 4. Pesanan & Checkout (`/api/orders`)
* `POST /api/orders`: Membuat pesanan baru (`items: [{ productId, quantity }]`, `alamatPengiriman`, `metodePembayaran`, `catatan`). Menghasilkan `snap_token` Midtrans simulasi dan nomor resi otomatis.
* `GET /api/orders/my-orders`: Riwayat pesanan milik pembeli yang sedang login.
* `GET /api/orders/seller-orders`: Daftar pesanan masuk yang harus diproses oleh toko penjual yang login.
* `PATCH /api/orders/:id/status`: Memperbarui status pesanan (`Diproses`, `Dikirim`, `Selesai`, `Dibatalkan`).

---

## 🗄️ Skema Database Relasional (5 Tabel ERD Bab 3)

Basis data disimpan di file lokal `d:\WARDIS\backend\data\wardis.db` menggunakan modul bawaan `node:sqlite`:
1. `users`: Identitas pengguna (admin, penjual, pembeli), status aktif/blokir, password terenkripsi bcrypt.
2. `stores`: Toko sahabat disabilitas, ragam disabilitas, status verifikasi admin (`0` pending, `1` approved, `-1` rejected).
3. `products`: Katalog karya produk disabilitas, kategori, harga, stok, gambar.
4. `orders`: Transaksi pemesanan, total tagihan, alamat, resi, status pesanan, Midtrans token.
5. `order_details`: Item barang dalam setiap pesanan, kuantitas, harga satuan, dan subtotal.
