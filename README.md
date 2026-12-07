# WARDIS — Warung Disabilitas (E-Commerce Inklusif Tunanetra)

Aplikasi *mobile e-commerce* inklusif berbasis **Flutter (Android)** yang dirancang dengan metodologi ***User-Centered Design* (UCD)** dan standar aksesibilitas **WCAG 2.1 (POUR)** untuk mendukung **penyandang tunanetra (tunanetra total & *low vision*)** sebagai penjual maupun pembeli, serta masyarakat umum sebagai pembeli.

Proyek ini merupakan implementasi Tugas Akhir oleh **Banyu Sinatryo Irvanditama (1152000051)** — Program Studi Teknik Informatika, Institut Teknologi Indonesia.

---

## Fitur Utama

### 1. Aplikasi Mobile Flutter (`lib/`)
* **Aksesibilitas *TalkBack* & WCAG 2.1**: Seluruh komponen dibungkus `Semantics` terstruktur dengan palet kontras AA/AAA ([app_colors.dart](lib/theme/app_colors.dart)) serta pelafalan nominal harga alami ([formatters.dart](lib/utils/formatters.dart)).
* **3 Mode Tampilan Tunanetra**: *Mode Audio TalkBack (Tunanetra Total)*, *Mode Ringkas (Low Vision)*, dan *Mode Tombol Besar (Low Vision)*.
* **Input & Pencarian Suara (*Speech-to-Text* `id_ID`)**: Pencarian produk di katalog, dikte profil toko saat pendaftaran penjual, serta dikte tambah produk (nama, harga, deskripsi).
* **Alur Pembeli & Penjual Lengkap**: Katalog multi-toko, keranjang belanja, *checkout* (simulasi *Midtrans Sandbox* & *COD*), lacak status & resi pesanan, serta dasbor penjual dan penghasilan.
* **Penyimpanan Lokal & REST API**: Terhubung ke backend via `http` + token JWT (`ApiService`) dengan *fallback offline* dan auto-login `shared_preferences` (`StorageService`).

### 2. Backend REST API & Website Admin (`backend/`)
* **Node.js + Express + SQLite (`node:sqlite`)** dengan skema 5 tabel relasional ERD (`users`, `stores`, `products`, `orders`, `order_details`).
* **Website Dashboard Admin (`/admin`)** berbasis EJS + Tailwind CSS untuk verifikasi toko penjual tunanetra, pengelolaan/blokir akun pengguna, serta monitoring transaksi.

---

## Cara Menjalankan Proyek

### 1. Menjalankan Backend & Website Admin
```bash
cd backend
npm install
npm start
```
* **API Endpoint**: `http://localhost:3000/api`
* **Website Admin**: `http://localhost:3000/admin` (`admin@wardis.id` / `admin123`)

### 2. Menjalankan Aplikasi Flutter
```bash
flutter pub get
flutter run
```
* *Pengujian unit/widget:* `flutter test`
* *Panduan lengkap & peta pengembangan:* lihat [breakdown.md](breakdown.md), [user_guide.md](user_guide.md), dan [backend/README.md](backend/README.md).
