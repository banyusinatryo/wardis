# Breakdown Pengembangan Proyek WARDIS (Warung Disabilitas)

Dokumen ini menjadi peta kerja (*Work Breakdown Structure*) agar seluruh tahapan pengembangan aplikasi mobile **WARDIS** terkoordinasi rapi dari tahap Slicing UI, Model Data, State Management, hingga integrasi Backend/Web Admin dan pengujian Tugas Akhir.

---

## Ringkasan Progres Fase

| Fase | Nama Fase | Status | Keterangan |
|---|---|---|---|
| **Fase 0** | Fondasi, Konfigurasi Platform & Dokumentasi Bab 3 | ✅ Selesai | Permission STT Android/iOS, perbaikan error awal, diagram Bab 3 |
| **Fase 1** | Slicing Keseluruhan UI Mobile (Dummy Data) | ✅ Selesai | 15 file UI & 2 model awal (Pembeli, Penjual, Auth, Profil) |
| **Fase 2** | Penyempurnaan Model Data (`fromJson` / `toJson`) | ✅ Selesai | 5 model lengkap (`user`, `store`, `product`, `cart_item`, `order`) + `formatters.dart` |
| **Fase 3** | State Management (`Provider`) & Adaptive UI Global | ✅ Selesai | 5 Provider aktif + 3 mode Adaptive UI bekerja di seluruh layar |
| **Fase 4** | Pembuatan Backend REST API, Database & Web Admin | ✅ Selesai | Node.js + Express + SQLite (5 tabel ERD), REST API lengkap, Web Admin Dashboard Tailwind |
| **Fase 5** | Fetching API (`http`) & Penyimpanan Lokal | ✅ Selesai | `ApiService`, `StorageService` (`shared_preferences`), auto-login & sinkronisasi Provider |
| **Fase 6** | Pengujian TA (Blackbox, TalkBack, SUS) & Build APK | ⬜ Target Berikutnya | Evaluasi ke responden disabilitas sesuai metodologi UCD |

---

## Fase 0: Fondasi, Konfigurasi & Dokumentasi ✅

- [x] Konfigurasi izin mikrofon & pengenalan suara Android 11+ (`RECORD_AUDIO`, `INTERNET`, `<queries>` `RecognitionService`) di `android/app/src/main/AndroidManifest.xml`
- [x] Konfigurasi izin mikrofon & pengenalan suara iOS (`NSMicrophoneUsageDescription`, `NSSpeechRecognitionUsageDescription`) di `ios/Runner/Info.plist`
- [x] Penyusunan diagram metodologi UCD, Use Case Diagram, dan ERD di `Laporan/bab_3_perancangan_sistem.md`
- [x] Dokumen pelengkap visual & alur sistem di `Laporan/bab_3_diagram_dan_perancangan_visual.md` dan `Laporan/spesifikasi_alur_fitur_dan_diagram.md`
- [x] Penyesuaian smoke test dasar di `test/widget_test.dart`

---

## Fase 1: Slicing Keseluruhan UI Mobile ✅

Seluruh layar aplikasi mobile sudah selesai dibuat dengan desain modern (*Material 3*) serta dibungkus `Semantics` untuk dukungan pembaca layar (*TalkBack*).

### 1.1 Halaman Utama & Navigasi
- [x] `lib/main.dart`: `HomeScreen` dengan 3 tab utama (**Katalog**, **Toko Saya**, **Akun**), bilah pencarian suara, hero banner ajakan buka toko, filter kategori horisontal, dan kartu produk multi-toko disabilitas.
- [x] `lib/views/search_view.dart`: Halaman pencarian hybrid (**Ketik Teks Manual** + **Rekam Suara `id_ID`** + *chip* saran kata kunci cepat).

### 1.2 Alur Pembeli (`lib/views/buyer/`)
- [x] `lib/views/buyer/product_detail_view.dart`: Detail lengkap produk, info toko disabilitas terverifikasi, pengatur jumlah (`+`/`-`), tombol Keranjang & Beli Sekarang.
- [x] `lib/views/buyer/cart_view.dart`: Daftar keranjang belanja (dummy preview), ubah kuantitas, hapus barang, ringkasan total harga, navigasi ke Checkout.
- [x] `lib/views/buyer/checkout_view.dart`: Ubah alamat pengiriman, rincian barang & ongkir, pilihan metode bayar (**Virtual Account Midtrans Sandbox**, **E-Wallet/QRIS Midtrans Sandbox**, **COD**), dan *bottom sheet* simulasi pembayaran berhasil.
- [x] `lib/views/buyer/orders_view.dart`: Riwayat & lacak status pesanan pembeli (`Semua`, `Menunggu Pembayaran`, `Diproses`, `Dikirim`, `Selesai`) beserta nomor resi.

### 1.3 Alur Penjual Disabilitas (`lib/views/seller/`)
- [x] `lib/views/seller/seller_landing_view.dart`: Halaman ajakan buka toko, keunggulan fitur aksesibilitas penjual, dan tombol coba demo akun penjual.
- [x] `lib/views/seller/seller_dashboard_view.dart`: Beranda toko penjual dengan kartu statistik interaktif (*Produk Aktif*, *Pesanan Baru*, *Total Saldo Penghasilan*) dan menu aksi lengkap.
- [x] `lib/views/seller/seller_store_profile_view.dart`: Pengaturan profil toko (`Nama Toko`, `Komunitas/Jenis Disabilitas`, `Alamat Toko`) dengan dukungan dikte suara di kolom nama & alamat.
- [x] `lib/views/seller/seller_products_view.dart`: Kelola katalog produk toko (lihat stok, **Ubah Harga/Stok**, **Hapus Produk** dengan dialog konfirmasi).
- [x] `lib/views/seller/add_product_view.dart`: Form tambah produk baru dengan tombol dikte suara (*Speech-to-Text*) di kolom Nama Produk, Harga, dan Deskripsi.
- [x] `lib/views/seller/seller_orders_view.dart`: Kelola pesanan masuk dengan pembaruan status (`Pesanan Baru` $\rightarrow$ `Diproses` $\rightarrow$ `Dikirim`).
- [x] `lib/views/seller/seller_earnings_view.dart`: Kartu total saldo masuk dan rincian riwayat transaksi penjualan.

### 1.4 Autentikasi & Profil (`lib/views/auth/` & `lib/views/profile/`)
- [x] `lib/views/auth/login_view.dart`: Form login email/kata sandi, validasi error, tombol demo cepat (**Demo Pembeli**, **Demo Penjual**).
- [x] `lib/views/auth/register_view.dart`: Form pendaftaran akun baru dengan pilihan peran **Pembeli** atau **Penjual (Sahabat Disabilitas)**.
- [x] `lib/views/profile/profile_view.dart`: Info profil pengguna, kartu ajakan buka toko, menu *Pesanan Saya*, panduan TalkBack, dan **UI pemilih 3 mode Adaptive UI** (*Mode Audio*, *Mode Piktogram*, *Mode Sentuh Luas*).

---

## Fase 2: Penyempurnaan Model Data ✅

Menyesuaikan semua model data agar 100% cocok dengan struktur 5 tabel ERD di `Laporan/bab_3_perancangan_sistem.md` serta siap untuk JSON serialization API:

- [x] Buat `lib/utils/formatters.dart`: Helper terpusat `formatRupiah` dan `formatHargaBaca` untuk ejaan audio TalkBack.
- [x] Perbarui `lib/models/user.dart`: Tambah `fromJson` / `toJson`, `copyWith`, dan properti `token`.
- [x] Perbarui `lib/models/product.dart`: Tambah `storeId`, `stok`, `imageUrl`, serta `fromJson` / `toJson` / `copyWith`.
- [x] Buat `lib/models/store.dart`: Representasi tabel `stores` (`id`, `userId`, `namaToko`, `alamatToko`, `jenisDisabilitas`, `kota`, `isVerified`).
- [x] Buat `lib/models/cart_item.dart`: Model item keranjang (`product`, `quantity`, `subtotal`, `toJson`).
- [x] Buat `lib/models/order.dart`: Representasi tabel `orders` dan `order_details` (`OrderStatus`, `OrderDetailModel`, `OrderModel`).

---

## Fase 3: State Management (`Provider`) & Adaptive UI Global ✅

Menggunakan package `provider` (sudah terpasang di `pubspec.yaml`) agar seluruh data di aplikasi hidup dan saling sinkron antar halaman tanpa backend terlebih dahulu:

- [x] Buat `lib/providers/accessibility_provider.dart`:
  - Mengelola 3 profil aksesibilitas sesuai Proposal TA (**Mode Audio**, **Mode Piktogram**, **Mode Sentuh Luas**).
  - **Mode Audio**: Memperkaya deskripsi `Semantics` dan fokus audio.
  - **Mode Piktogram**: Menyederhanakan teks padat di kartu produk/detail dan memperbesar ikon visual untuk disabilitas kognitif.
  - **Mode Sentuh Luas**: Memperbesar tinggi tombol (66dp), ukuran ikon, dan jarak antar elemen sentuh untuk disabilitas motorik.
- [x] Buat `lib/providers/auth_provider.dart`: Menyimpan sesi pengguna aktif (`currentUser`), fungsi `login`, `register`, `logout`, serta pembaruan profil toko.
- [x] Buat `lib/providers/product_provider.dart`: Menyimpan daftar produk global agar produk baru yang ditambah penjual lewat `AddProductView` (atau diubah harga/dihapus di `SellerProductsView`) langsung muncul/berubah di Katalog Pembeli.
- [x] Buat `lib/providers/cart_provider.dart`: Menambah item dari `ProductDetailView`, mengubah jumlah di `CartView`, menampilkan badge jumlah item real-time di ikon keranjang `HomeScreen`, dan mengosongkan keranjang setelah Checkout.
- [x] Buat `lib/providers/order_provider.dart`: Menyimpan pesanan baru dari `CheckoutView` agar langsung muncul di `OrdersView` (Pembeli) dan `SellerOrdersView` (Penjual), serta sinkronisasi status `Diproses` / `Dikirim` & penghasilan toko.
- [x] Daftarkan `MultiProvider` di `lib/main.dart` dan sambungkan ke seluruh `views/`.

---

## Fase 4: Backend API, Database & Website Admin ✅

Dikerjakan di folder `backend/` menggunakan Node.js, Express, dan basis data relasional SQLite (`node:sqlite`) yang 100% cocok dengan 5 tabel ERD Bab 3:

- [x] Setup database relasional 5 tabel ERD (`users`, `stores`, `products`, `orders`, `order_details`) dan data seeder awal di `backend/src/models/`.
- [x] Buat **Website Admin Dashboard** modern berbasis Tailwind CSS & EJS (`/admin`):
  - Halaman Login Admin (`/admin/login`) dengan kredensial default `admin@wardis.id` / `admin123`.
  - Halaman Ringkasan Metrik (`/admin/dashboard`): Total pengguna, toko disabilitas, produk, transaksi, dan total omset.
  - Halaman Verifikasi Toko Disabilitas (`/admin/stores`): Validasi pendaftaran toko binaan disabilitas, aksi 1-klik Setujui / Tolak dengan catatan.
  - Halaman Manajemen Pengguna (`/admin/users`): Filter peran, pencarian, dan tombol blokir / aktifkan akun.
  - Halaman Monitoring Transaksi (`/admin/orders`): Pemantauan seluruh pesanan, rincian barang, kurir/resi, dan status bayar Midtrans.
- [x] Sediakan endpoint REST API untuk mobile Flutter (`/api`):
  - Autentikasi (`POST /api/auth/register`, `POST /api/auth/login`, `GET /api/auth/profile`).
  - Produk (`GET /api/products`, `GET /api/products/:id`, `POST /api/products`, `PUT /api/products/:id`, `DELETE /api/products/:id`).
  - Toko (`GET /api/stores`, `GET /api/stores/:id`, `PUT /api/stores/profile`).
  - Pesanan & Checkout (`POST /api/orders`, `GET /api/orders/my-orders`, `GET /api/orders/seller-orders`, `PATCH /api/orders/:id/status`).
- [x] Integrasi simulasi Midtrans Snap Token dan generate nomor resi ekspedisi otomatis.
- [x] Dokumentasi pengujian & panduan backend di `backend/README.md`.

---

## Fase 5: Fetching API (`http`) & Local Storage ✅

Menghubungkan aplikasi Flutter dengan Backend API menggunakan package `http` dan `shared_preferences`:

- [x] Buat `lib/services/api_service.dart` (helper `GET`, `POST`, `PUT`, `PATCH`, `DELETE` dengan header token JWT, pengaturan URL kustom, & penanganan timeout/error jaringan).
- [x] Tambahkan `shared_preferences` di `pubspec.yaml` dan buat `lib/services/storage_service.dart` untuk menyimpan token login, profil toko, URL server kustom, dan pilihan mode *Adaptive UI* di memori HP.
- [x] Hubungkan `AccessibilityProvider`, `AuthProvider`, `ProductProvider`, dan `OrderProvider` ke `ApiService` & `StorageService` (lengkap dengan fallback offline aman + indikator loading & `RefreshIndicator`).
- [x] Sinkronkan pembuatan pesanan di `CheckoutView` ke endpoint `/api/orders` (generate nomor resi & simulasi token Midtrans dari backend). *(Catatan: bila diperlukan integrasi Snap WebView asli Midtrans dengan Merchant Key Sandbox Anda, dapat ditambahkan di fase berikutnya).*

---

## Fase 6: Pengujian Tugas Akhir & Rilis ⬜

Mengacu pada jadwal dan metode evaluasi di Proposal TA:

- [ ] **Widget & Unit Test**: Perluas `test/widget_test.dart` untuk alur utama (filter katalog, keranjang, perubahan mode Adaptive UI).
- [ ] **Blackbox Testing**: Uji seluruh skenario fungsional Pembeli, Penjual, dan Admin Website.
- [ ] **Audit Aksesibilitas WCAG 2.1**: Uji navigasi penuh dengan **TalkBack** aktif di perangkat Android fisik (memastikan setiap elemen terbaca jelas, tidak ada tombol tanpa label, dan area sentuh nyaman).
- [ ] **Evaluasi Pengguna (SUS)**: Pengujian ke responden penyandang disabilitas dan masyarakat umum menggunakan kuesioner *System Usability Scale* (SUS).
- [ ] **Build Rilis**: `flutter build apk --release` untuk aplikasi Android siap demo sidang.

---

## Peta Struktur Folder Target (`lib/`)

```text
lib/
├── main.dart                          # Entry point, MultiProvider, ThemeData Material 3, HomeScreen
├── utils/
│   └── formatters.dart                # ✅ Helper formatRupiah & formatHargaBaca
├── models/                            # [Fase 2] ✅ Struktur data & JSON parsing
│   ├── product.dart                   # ✅ Model Produk + fromJson/toJson
│   ├── user.dart                      # ✅ Model User + fromJson/toJson
│   ├── store.dart                     # ✅ Model Toko + fromJson/toJson
│   ├── cart_item.dart                 # ✅ Model Item Keranjang
│   └── order.dart                     # ✅ Model Pesanan & Rincian Pesanan
├── providers/                         # [Fase 3] ✅ State Management (Provider)
│   ├── accessibility_provider.dart    # ✅ 3 Mode Adaptive UI (Audio, Piktogram, Sentuh Luas)
│   ├── auth_provider.dart             # ✅ Login, Register, Logout & Profil Toko
│   ├── product_provider.dart          # ✅ Katalog, Filter, Tambah/Edit/Hapus Produk
│   ├── cart_provider.dart             # ✅ Keranjang Belanja & Total Otomatis
│   └── order_provider.dart            # ✅ Checkout, Lacak Pesanan, & Penghasilan Penjual
├── services/                          # [Fase 5] ✅ Fetching API & Storage
│   ├── api_service.dart               # ✅ Klien REST API HTTP + JWT
│   └── storage_service.dart           # ✅ Local Storage (SharedPreferences)
└── views/                             # [Fase 1] ✅ Slicing UI Selesai
    ├── search_view.dart
    ├── auth/
    │   ├── login_view.dart
    │   └── register_view.dart
    ├── buyer/
    │   ├── product_detail_view.dart
    │   ├── cart_view.dart
    │   ├── checkout_view.dart
    │   └── orders_view.dart
    ├── profile/
    │   └── profile_view.dart
    └── seller/
        ├── seller_landing_view.dart
        ├── seller_dashboard_view.dart
        ├── seller_store_profile_view.dart
        ├── seller_products_view.dart
        ├── add_product_view.dart
        ├── seller_orders_view.dart
        └── seller_earnings_view.dart
```
