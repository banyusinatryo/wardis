# SPESIFIKASI SISTEM, ALUR KERJA, DAN FITUR APLIKASI WARDIS
*(Warung Disabilitas - E-Commerce Inklusif Berbasis Voice Navigation)*

---

## 1. Pendahuluan & Identitas Proyek

| Parameter | Deskripsi |
| :--- | :--- |
| **Nama Proyek** | WARDIS (Warung Disabilitas) |
| **Platform** | Mobile Application (Flutter - Android & iOS) & Web Dashboard (Admin) |
| **Target Pengguna** | 1. Penyandang Tunanetra / *Low Vision* (sebagai Penjual & Pembeli)<br>2. Masyarakat Umum (sebagai Pembeli)<br>3. Admin Pengelola Platform |
| **Standar Aksesibilitas** | **WCAG 2.1** (Web Content Accessibility Guidelines) Level AA dengan 4 Prinsip **POUR** (*Perceivable, Operable, Understandable, Robust*) |
| **Pendekatan Desain** | **User-Centered Design (UCD)** sesuai ISO 9241-210 |

---

## 2. Arsitektur Sistem Keseluruhan

Diagram ini menggambarkan interaksi antara aplikasi mobile Flutter, pembaca layar bawaan OS (*Screen Reader*), *Native Speech Recognition*, *RESTful API Backend*, dan *Payment Gateway*:

```mermaid
flowchart TD
    subgraph ClientMobile["Sisi Pengguna: Smartphone (Android / iOS)"]
        UI["Antarmuka Mobile WARDIS (Flutter)"]
        SemanticsEngine["Accessibility Layer (Semantics Widget)"]
        STTEngine["Speech-to-Text Service (speech_to_text)"]
        OS_SR["Screen Reader OS (TalkBack / VoiceOver)"]
        
        UI <--> SemanticsEngine
        SemanticsEngine <--> OS_SR
        UI <--> STTEngine
    end

    subgraph BackendServices["Sisi Server & Database"]
        API["RESTful API Server (Node.js / Laravel / Go)"]
        DB[(Relational Database: PostgreSQL / MySQL)]
        API <--> DB
    end

    subgraph ThirdParty["Layanan Eksternal Pihak Ketiga"]
        Midtrans["Payment Gateway (Midtrans Core / Snap)"]
        CloudStorage["Media Storage (Foto Produk)"]
    end

    UI <-->|HTTPS / JSON Token JWT| API
    UI <-->|Snap Token / Pembayaran| Midtrans
    API <-->|Webhook HTTP Notifikasi Status Bayar| Midtrans
    API <--> CloudStorage
```

---

## 3. Rincian Fitur Utama Aplikasi

### A. Fitur Aksesibilitas & Antarmuka Inklusif (Core Accessibility)
1. **Pemandu Suara Screen Reader (TalkBack & VoiceOver)**:
   - Seluruh komponen dibungkus menggunakan `Semantics` dan `excludeSemantics`.
   - Format pembacaan harga khusus: nominal angka dibaca dengan kalimat ejaan (*"150 ribu rupiah"* bukan *"satu lima nol nol nol nol"*).
2. **Navigasi Suara (Speech-to-Text Commerce)**:
   - Menggunakan package `speech_to_text` dengan lokalisasi Bahasa Indonesia (`id_ID`).
   - Penanganan otomatis status *listening*, *timeout*, dan pelepasan memori mikrofon (`dispose`).
3. **Desain Visual Aksesibel (*High Contrast & Sizing*)**:
   - Skema warna kontras tinggi yang ramah pengguna *low vision*.
   - Ukuran elemen sentuh (*touch target*) minimal tinggi 56dp–60dp untuk mempermudah motorik kasar.

---

### B. Fitur untuk Aktor Pembeli (Buyer Module)
1. **Registrasi & Login Akun**: Otentikasi aman berbasis JWT / OAuth.
2. **Katalog Produk Aksesibel**: Menampilkan daftar barang dengan deskripsi audio komprehensif.
3. **Pencarian Produk berbasis Suara**:
   - Pengguna menekan tombol suara $\rightarrow$ berbicara kata kunci $\rightarrow$ sistem memfilter katalog produk secara dinamis.
4. **Keranjang Belanja (Shopping Cart)**: Menambah, mengubah kuantitas, dan menghitung total harga pesanan.
5. **Checkout & Pembayaran (Payment Gateway)**:
   - Terintegrasi dengan Midtrans (Bank Transfer, GoPay, ShopeePay, QRIS).
6. **Pelacakan Status Pesanan**: Mengetahui tahapan barang (Menunggu Pembayaran, Diproses, Dikirim, Selesai).

---

### C. Fitur untuk Aktor Penjual Disabilitas (Seller Module)
1. **Registrasi & Verifikasi Komunitas**: Pendaftaran toko dengan verifikasi identitas penyandang disabilitas.
2. **Manajemen Profil Toko**: Pengaturan nama toko, alamat pengiriman fisik, dan kontak toko.
3. **Manajemen Produk Inklusif (Input Suara)**:
   - Tambah produk dengan mendiktekan nama barang, harga, dan deskripsi menggunakan suara (STT).
   - Pengaturan kuantitas stok barang.
4. **Manajemen Pesanan Masuk**: Konfirmasi pesanan baru dan pengubahan status ke "Diproses" atau "Dikirim" (input nomor resi).
5. **Laporan & Riwayat Penghasilan**: Ringkasan saldo dan riwayat transaksi yang dibacakan secara audio.

---

### D. Fitur untuk Aktor Admin (Web Dashboard)
1. **Manajemen & Verifikasi Penjual**: Validasi berkas komunitas disabilitas untuk menjamin keamanan toko.
2. **Manajemen Pengguna**: Memantau, menonaktifkan, atau membuka blokir akun yang melanggar ketentuan.
3. **Monitoring Transaksi & Pembayaran**: Memantau alur transaksi keseluruhan dan rekonsiliasi Midtrans.

---

## 4. Alur Kerja Sistem (Activity Diagrams)

### Alur 1: Pencarian Produk Menggunakan Suara (Voice Search)
Diagram ini menjelaskan interaksi saat pengguna tunanetra mencari barang menggunakan fitur Speech-to-Text:

```mermaid
flowchart TD
    Start(["Mulai"]) --> BukaKatalog["Pembeli Berada di Layar Utama (Katalog)"]
    BukaKatalog --> FokusMic["TalkBack Membaca: 'Tombol Pencarian Suara'"]
    FokusMic --> TapMic["Pembeli Ketuk Dua Kali Tombol Mic"]
    TapMic --> BukaSearchView["Aplikasi Membuka Layar Pencarian Suara"]
    BukaSearchView --> TekanCariSuara["Pembeli Menekan 'Cari dengan Suara'"]
    TekanCariSuara --> InisialisasiSTT["Sistem Mengaktifkan Mikrofon (id_ID)"]
    InisialisasiSTT --> Bicara["Pembeli Mengucapkan Kata Kunci (cth: 'Sepatu Kets')"]
    
    Bicara --> DeteksiSuara{"Apakah Suara Terdeteksi?"}
    DeteksiSuara -- "Tidak / Timeout" --> ResetSTT["Sistem Reset State Mic & Umpan Balik Audio"]
    ResetSTT --> TekanCariSuara
    
    DeteksiSuara -- "Ya" --> KonversiTeks["STT Mengonversi Suara ke Teks String"]
    KonversiTeks --> TampilkanHasil["Layar Memperbarui Teks Query & Tombol Konfirmasi"]
    TampilkanHasil --> DengarHasil["TalkBack Membaca Teks Hasil Ucapan"]
    DengarHasil --> KonfirmasiCari["Pembeli Menekan 'Tampilkan Hasil Pencarian'"]
    KonfirmasiCari --> FilterData["Katalog Memfilter Produk Sesuai Kata Kunci"]
    FilterData --> PengumumanHasil["TalkBack Mengumumkan: 'Ditemukan X produk untuk kata kunci...'"]
    PengumumanHasil --> Selesai(["Selesai"])
```

---

### Alur 2: Proses Transaksi Pembelian & Pembayaran (Checkout Flow)

```mermaid
sequenceDiagram
    autonumber
    actor Pembeli
    participant App as Aplikasi WARDIS (Flutter)
    participant API as Backend Server
    participant Midtrans as Midtrans Payment Gateway

    Pembeli->>App: Masukkan Produk ke Keranjang & Tekan "Checkout"
    App->>API: POST /api/orders (Data Item, User ID, Alamat)
    API->>Midtrans: Request Snap Token Transaksi
    Midtrans-->>API: Kembalikan Snap Token & Redirect URL
    API-->>App: Respons Order ID & Snap Token
    App->>Pembeli: Tampilkan Halaman Pembayaran (Midtrans UI/Snap)
    Pembeli->>Midtrans: Pilih Metode Bayar (Transfer Bank / E-Wallet) & Selesaikan
    Midtrans-->>App: Callback Notifikasi Pembayaran Berhasil
    Midtrans->>API: Webhook HTTP POST (status: settlement/capture)
    API->>API: Perbarui Status Pesanan menjadi "Diproses"
    API-->>App: Notifikasi Real-time "Pesanan Siap Diproses Penjual"
    App->>Pembeli: TalkBack Membaca: "Pembayaran Berhasil Diverifikasi"
```

---

### Alur 3: Penjual Menambahkan Produk via Speech-to-Text

```mermaid
flowchart TD
    Start(["Mulai"]) --> BukaToko["Penjual Membuka Menu 'Kelola Produk'"]
    BukaToko --> TekanTambah["Penjual Memilih 'Tambah Produk Baru'"]
    TekanTambah --> PilihInputSuara["Penjual Mengaktifkan Mode Input Suara"]
    PilihInputSuara --> DikteNama["Mendiktekan Nama Produk via Suara"]
    DikteNama --> STT1["STT Mengisi Form Kolom 'Nama Produk'"]
    STT1 --> DikteHarga["Mendiktekan Nominal Harga via Suara"]
    DikteHarga --> STT2["STT Mengisi Form Kolom 'Harga'"]
    STT2 --> DikteDeskripsi["Mendiktekan Penjelasan Barang via Suara"]
    DikteDeskripsi --> STT3["STT Mengisi Form Kolom 'Deskripsi'"]
    STT3 --> ReviewForm["TalkBack Membacakan Rangkuman Data yang Terisi"]
    ReviewForm --> Validasi{"Data Sudah Sesuai?"}
    Validasi -- "Tidak" --> ResetField["Koreksi Kolom Tertentu via Suara"]
    ResetField --> ReviewForm
    Validasi -- "Ya" --> SimpanProduk["Penjual Menekan Tombol 'Simpan Produk'"]
    SimpanProduk --> API_Post["Sistem Mengunggah Data ke Basis Data"]
    API_Post --> Selesai(["Produk Berhasil Ditampilkan di Katalog"])
```

---

## 5. Kesinambungan dengan Rancangan Basis Data (ERD)

Struktur tabel relasional di database secara langsung mendukung seluruh aliran fitur di atas:

```mermaid
erDiagram
    USERS ||--o{ STORES : "1 Penjual memiliki 1 Toko"
    USERS ||--o{ ORDERS : "1 Pembeli melakukan N Pesanan"
    STORES ||--o{ PRODUCTS : "1 Toko mengelola N Produk"
    ORDERS ||--|{ ORDER_DETAILS : "1 Pesanan berisi 1..N Item Rincian"
    PRODUCTS ||--o{ ORDER_DETAILS : "1 Produk dapat dipesan di N Transaksi"

    USERS {
        uuid id PK
        string nama
        string email UK
        string password
        enum role "admin, penjual, pembeli"
        string no_hp
    }

    STORES {
        uuid id PK
        uuid user_id FK
        string nama_toko
        text alamat_toko
    }

    PRODUCTS {
        uuid id PK
        uuid store_id FK
        string nama_produk
        integer harga
        text deskripsi
        integer stok
    }

    ORDERS {
        uuid id PK
        uuid user_id FK
        integer total_harga
        enum status_pesanan "Menunggu, Diproses, Dikirim, Selesai"
        string metode_pembayaran
        timestamp tanggal
    }

    ORDER_DETAILS {
        uuid id PK
        uuid order_id FK
        uuid product_id FK
        integer jumlah_barang
        integer harga_satuan
    }
```

---

## 6. Struktur Kode Sumber Flutter (Implementation Mapping)

Implementasi fitur di atas dipetakan ke dalam struktur proyek Flutter:

```
lib/
├── main.dart                  # Titik masuk (Entry Point), Root Theme & Katalog Produk Utama
├── models/
│   ├── product.dart           # Model Data Produk & formatting harga audio
│   ├── user.dart              # Model Data Pengguna (Role: Pembeli, Penjual, Admin)
│   └── order.dart             # Model Data Pesanan & Rincian Transaksi
├── views/
│   ├── search_view.dart       # Layar Pencarian Suara (Speech-to-Text Controller)
│   ├── product_detail_view.dart # Layar Detail Produk Inklusif & Tombol Beli
│   ├── cart_view.dart         # Layar Keranjang Belanja & Ringkasan Checkout
│   └── seller/
│       └── add_product_view.dart # Layar Tambah Produk via Dikte Suara
└── services/
    ├── speech_service.dart    # Wrapper Service untuk mikrofon & STT
    └── api_service.dart       # Komunikasi REST API & Midtrans Snap Token
```
