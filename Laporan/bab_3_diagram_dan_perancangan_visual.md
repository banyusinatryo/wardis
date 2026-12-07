# BAB III: VISUALISASI DIAGRAM PERANCANGAN SISTEM (WARDIS)

Dokumen ini merupakan pelengkap visual dari rancangan sistem pada dokumen `bab_3_perancangan_sistem.md`.

---

## 1. Diagram Metodologi User-Centered Design (UCD)

Proses pengembangan perangkat lunak dengan pendekatan iteratif yang mengutamakan kebutuhan pengguna disabilitas:

```mermaid
flowchart TD
    A["1. Specify Context of Use<br>(Identifikasi Pengguna Tunanetra & TalkBack)"] --> B["2. Specify Requirements<br>(Kebutuhan Aksesibilitas WCAG 2.1 & POUR)"]
    B --> C["3. Create Design Solutions<br>(Pengembangan Flutter & Semantic Widgets)"]
    C --> D["4. Evaluate Design<br>(Pengujian Blackbox & System Usability Scale)"]
    D -->|Evaluasi Belum Memenuhi Kebutuhan| B
    D -->|Evaluasi Sukses & Memenuhi Standar| E["Sistem Siap Diimplementasikan"]
```

---

## 2. Use Case Diagram

Interaksi antara 3 Aktor Utama (Admin, Penjual Tunanetra, dan Pembeli) dengan modul fungsional:

```mermaid
flowchart LR
    subgraph Aktor["Aktor Sistem"]
        Admin["Admin (Web Dashboard)"]
        Penjual["Penjual Disabilitas (Mobile App)"]
        Pembeli["Pembeli Umum & Tunanetra (Mobile App)"]
    end

    subgraph ModulAdmin["Modul Admin"]
        UC_A1["Login Dashboard"]
        UC_A2["Verifikasi Pendaftaran Penjual"]
        UC_A3["Kelola Akun Pengguna"]
        UC_A4["Monitoring Seluruh Transaksi"]
    end

    subgraph ModulPenjual["Modul Penjual"]
        UC_P1["Registrasi & Login"]
        UC_P2["Kelola Profil Toko"]
        UC_P3["Kelola Produk (Input Suara / STT)"]
        UC_P4["Kelola Pesanan Masuk"]
        UC_P5["Melihat Riwayat Penghasilan"]
    end

    subgraph ModulPembeli["Modul Pembeli"]
        UC_B1["Registrasi & Login"]
        UC_B2["Pencarian Produk (Suara & Teks)"]
        UC_B3["Kelola Keranjang Belanja"]
        UC_B4["Checkout & Pembayaran Midtrans"]
        UC_B5["Lacak Status Pengiriman"]
    end

    Admin --> UC_A1
    Admin --> UC_A2
    Admin --> UC_A3
    Admin --> UC_A4

    Penjual --> UC_P1
    Penjual --> UC_P2
    Penjual --> UC_P3
    Penjual --> UC_P4
    Penjual --> UC_P5

    Pembeli --> UC_B1
    Pembeli --> UC_B2
    Pembeli --> UC_B3
    Pembeli --> UC_B4
    Pembeli --> UC_B5
```

---

## 3. Entity Relationship Diagram (ERD)

Relasi antar entitas basis data untuk platform *multi-vendor marketplace*:

```mermaid
erDiagram
    USERS ||--o{ STORES : "memiliki / mengelola"
    USERS ||--o{ ORDERS : "melakukan pemesanan"
    STORES ||--o{ PRODUCTS : "menjual"
    ORDERS ||--|{ ORDER_DETAILS : "memiliki rincian"
    PRODUCTS ||--o{ ORDER_DETAILS : "tercantum dalam"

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
        enum status_pesanan "Menunggu Pembayaran, Diproses, Dikirim, Selesai"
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

## 4. Flowchart Alur Pencarian Suara Aksesibel

Alur interaksi audio dan konversi ucapan ke teks (*Speech-to-Text*) pada aplikasi WARDIS:

```mermaid
flowchart TD
    Start(["Mulai"]) --> OpenCatalog["Pengguna Berada di Katalog Produk"]
    OpenCatalog --> HearSemantics["Screen Reader (TalkBack) Membaca Semantics Tombol Mic"]
    HearSemantics --> TapMic["Pengguna Ketuk Tombol 'Cari dengan Suara'"]
    TapMic --> InitSTT["Aplikasi Inisialisasi Speech-to-Text"]
    InitSTT --> Listen["Mikrofon Aktif (Mendengarkan Suara - id_ID)"]
    Listen --> Result{"Apakah Suara Terdeteksi?"}
    Result -- "Ya" --> ConvertText["Konversi Suara ke Teks String"]
    Result -- "Tidak / Timeout" --> ResetMic["Reset Status Mikrofon & Umpan Balik Audio"]
    ResetMic --> OpenCatalog
    ConvertText --> UpdateQuery["Perbarui State Pencarian"]
    UpdateQuery --> Announce["Screen Reader Mengumumkan Hasil Teks yang Dikenali"]
    Announce --> FilterList["Filter Daftar Produk Sesuai Kata Kunci"]
    FilterList --> ReadCards["Screen Reader Membaca Ringkasan Kartu Produk Terpilih"]
    ReadCards --> End(["Selesai"])
```

