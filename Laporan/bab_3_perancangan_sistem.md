# BAB III: METODOLOGI PENELITIAN DAN PERANCANGAN SISTEM

---

## 3.1 Metode Pengumpulan Data dan Objek Penelitian

Objek penelitian pada Tugas Akhir ini adalah perancangan dan pembangunan aplikasi *mobile e-commerce* inklusif **“Warung Disabilitas” (WARDIS)** berbasis Android menggunakan *framework* Flutter yang terintegrasi dengan layanan *backend* REST API (Node.js & Express), basis data relasional SQLite, serta portal Website Admin. Sistem ini diprioritaskan untuk memfasilitasi **penyandang tunanetra** (tunanetra total maupun *low vision*) sebagai penjual dan pembeli, serta masyarakat umum sebagai pembeli.

Metode pengumpulan data yang digunakan dalam penelitian ini meliputi:
1. **Studi Literatur:** Mengkaji standar aksesibilitas global *Web Content Accessibility Guidelines* (**WCAG 2.1**) beserta empat prinsip **POUR** (*Perceivable, Operable, Understandable, Robust*), dokumentasi resmi *Semantic Widgets* pada Flutter, dokumentasi pembaca layar Android *TalkBack*, metode *User-Centered Design* (UCD), serta instrumen evaluasi *System Usability Scale* (SUS) adaptasi bahasa Indonesia (Sharfina & Santoso, 2016).
2. **Observasi dan Wawancara Awal Konteks Penggunaan:** Mengidentifikasi kendala nyata yang dihadapi pengguna tunanetra saat mengoperasikan aplikasi *e-commerce* arus utama, seperti tombol tanpa label deskriptif, pengisian formulir di *keyboard* virtual yang menyulitkan, serta pembacaan nominal harga yang dieja digit per digit oleh *screen reader*.
3. **Pengujian dan Evaluasi Pengguna:** Menguji fungsionalitas sistem menggunakan *Blackbox Testing*, melakukan audit navigasi pembaca layar *TalkBack*, serta mengukur tingkat kebergunaan aplikasi bersama responden melalui wawancara observasional dan kuesioner *System Usability Scale* (SUS) terpandu.

---

## 3.2 Metodologi Penelitian (*User-Centered Design*)

Penelitian ini menerapkan metode pengembangan perangkat lunak ***User-Centered Design* (UCD)** yang berfokus secara berulang (*iteratif*) pada kebutuhan, keterbatasan interaksi, dan pengalaman pengguna akhir sejak tahap analisis hingga evaluasi. Pendekatan UCD dipilih karena aplikasi WARDIS ditujukan bagi penyandang tunanetra yang mengandalkan interaksi non-visual melalui *TalkBack* dan input suara (*Speech-to-Text*), sehingga setiap keputusan desain harus berpijak pada kemudahan pengguna tersebut.

#### Diagram Alur Metodologi *User-Centered Design* (UCD)
```mermaid
flowchart TD
    A["1. Understand Context of Use<br>(Identifikasi Karakteristik Tunanetra, Low Vision & TalkBack)"] --> B["2. Specify User Requirements<br>(Kebutuhan Fungsional & Non-Fungsional WCAG 2.1 POUR)"]
    B --> C["3. Create Design Solutions<br>(Arsitektur Flutter, REST API, Semantic Widgets & STT)"]
    C --> D["4. Evaluate Against Requirements<br>(Blackbox Testing, Audit TalkBack & Evaluasi SUS)"]
    D -->|Perlu Penyesuaian / Iterasi Desain| B
    D -->|Memenuhi Kebutuhan Pengguna & Standar| E["Sistem Siap Diimplementasikan"]
```

Tahapan metode *User-Centered Design* (UCD) dalam penelitian ini dijabarkan sebagai berikut:

### 3.2.1 *Understand Context of Use* (Memahami Konteks Penggunaan)
Pada tahap ini dilakukan identifikasi karakteristik pengguna utama, tugas yang dijalankan, serta lingkungan perangkat yang digunakan:
1. **Penjual (Penyandang Tunanetra):** Pelaku UMKM tunanetra yang ingin mendaftarkan toko, mengunggah produk, memperbarui stok/harga, dan memproses pesanan secara mandiri. Hambatan utamanya meliputi kesulitan mengetik teks panjang di layar sentuh dan mengunggah foto tanpa pendamping.
2. **Pembeli (Tunanetra Total, *Low Vision*, dan Masyarakat Umum):** Pengguna yang mencari produk, membaca rincian barang, mengelola keranjang, melakukan *checkout*, serta melacak pesanan. Pengguna tunanetra total berinteraksi menggunakan *gestur swipe* dan audio *TalkBack*, sedangkan pengguna *low vision* membutuhkan ukuran teks, ikon, serta area tombol yang lebih besar dan kontras.
3. **Admin Pengelola (Website Dashboard):** Pengelola platform yang bertugas memverifikasi akun toko tunanetra, mengelola akun pengguna, dan memantau transaksi melalui peramban web desktop.

### 3.2.2 *Specify User Requirements* (Menentukan Kebutuhan Pengguna)
Berdasarkan konteks penggunaan di atas, dirumuskan dua kelompok kebutuhan sistem:

1. **Kebutuhan Fungsional:**
   * **Modul Autentikasi & Profil:** Registrasi akun pembeli maupun penjual tunanetra (pendaftaran toko dibuat ringkas hanya 2 kolom inti dengan dukungan dikte suara), *login* berbasis token JWT, penyimpanan sesi lokal perangkat, dan pemilihan mode tampilan tunanetra.
   * **Modul Pembeli:** Katalog produk multi-toko, pencarian *hybrid* (ketik manual & rekam suara *Speech-to-Text* Bahasa Indonesia `id_ID`), detail produk dengan deskripsi audio harga, keranjang belanja, *checkout* dengan pilihan metode pembayaran (simulasi *Midtrans Sandbox* Virtual Account/E-Wallet dan *Cash on Delivery*/COD), serta pelacakan status dan nomor resi pesanan.
   * **Modul Penjual Tunanetra:** Dasbor statistik toko, tambah produk dengan dikte suara per kolom (nama, harga, deskripsi), ubah harga/stok dan hapus produk, kelola status pesanan masuk (`Diproses` $\rightarrow$ `Dikirim`), ringkasan penghasilan, serta kelola profil toko.
   * **Modul Admin (Website):** *Login* administrator, ringkasan metrik platform, verifikasi (setujui/tolak) pendaftaran toko tunanetra, manajemen status akun pengguna (aktif/blokir), dan monitoring seluruh transaksi.

2. **Kebutuhan Non-Fungsional (Standar WCAG 2.1 Prinsip POUR):**
   * ***Perceivable* (Dapat Dipersepsikan):** Seluruh komponen tombol, kartu produk, dan status dibungkus dengan widget `Semantics` agar terbaca jelas oleh *TalkBack*. Nominal angka harga diformat menjadi pelafalan alami menggunakan helper `formatHargaBaca` (misal: `"150 ribu rupiah"`). Tersedia pula mode tampilan *Low Vision* dengan ukuran ikon dan tombol yang diperbesar.
   * ***Operable* (Dapat Dioperasikan):** Menyediakan navigasi linear yang konsisten untuk *swipe* *TalkBack*, area target sentuh tombol minimal tinggi `52dp–66dp`, serta dukungan input suara (*Speech-to-Text*) untuk meminimalkan beban mengetik pada keyboard virtual.
   * ***Understandable* (Dapat Dipahami):** Penyederhanaan alur registrasi penjual tunanetra (cukup mengisi nama toko dan kota/alamat singkat; foto profil bersifat opsional), penggunaan istilah Bahasa Indonesia yang lugas, serta umpan balik pesan status yang jelas.
   * ***Robust* (Handal):** Aplikasi dibangun menggunakan *framework* Flutter dengan mekanisme *fallback offline* aman serta penyimpanan lokal `SharedPreferences`, sehingga preferensi mode aksesibilitas dan sesi pengguna tetap tersimpan saat aplikasi ditutup.

### 3.2.3 *Create Design Solutions* (Merancang Solusi Desain)
Pada tahap ini dirancang arsitektur perangkat lunak, diagram alur sistem, desain basis data relasional, dan antarmuka adaptif yang berfokus pada pengguna tunanetra:
1. **Penyediaan 3 Mode Tampilan Khusus Tunanetra:**
   * **Mode Audio *TalkBack* (Tunanetra Total):** Mengoptimalkan label `Semantics` deskriptif dan navigasi suara.
   * **Mode Ringkas (*Low Vision*):** Memperbesar ukuran ikon produk dan menyederhanakan teks padat agar lebih mudah dipindai secara visual.
   * **Mode Tombol Besar (*Low Vision*):** Memperbesar tinggi tombol (`66dp`) serta memperlebar jarak antar elemen untuk mencegah salah ketuk.
2. **Arsitektur Sistem *Client-Server*:** Aplikasi Android (Flutter) berkomunikasi secara asinkron dengan server REST API (Node.js & Express) menggunakan protokol HTTP/JSON bertoken JWT (`Authorization: Bearer`), sementara Website Admin diakses melalui peramban web dan terhubung ke basis data SQLite yang sama.

### 3.2.4 *Evaluate Against Requirements* (Mengevaluasi Desain terhadap Kebutuhan)
Evaluasi sistem dilakukan melalui tiga lapis pengujian untuk memastikan fungsionalitas dan kelayakan aksesibilitas:
1. ***Blackbox Testing*:** Pengujian fungsional terhadap seluruh skenario utama pada sisi Pembeli, Penjual Tunanetra, dan Website Admin untuk memastikan setiap masukan menghasilkan keluaran yang diharapkan tanpa kesalahan logika.
2. **Audit Aksesibilitas *TalkBack*:** Pengujian langsung menggunakan perangkat Android dengan fitur *TalkBack* aktif untuk memverifikasi bahwa seluruh elemen terbaca berurutan, tidak ada tombol tanpa label (*unlabeled button*), ejaan harga terdengar natural, dan fitur dikte suara berfungsi baik.
3. **Evaluasi *System Usability Scale* (SUS):** Pengujian tingkat kebergunaan aplikasi bersama responden tunanetra dan masyarakat umum menggunakan 10 butir pernyataan SUS adaptasi Bahasa Indonesia (skala Likert 1–5) melalui wawancara lisan terpandu agar responden tunanetra tidak terbebani mengisi formulir visual. Perhitungan skor SUS tiap responden menggunakan rumus:

$$\text{Skor SUS} = 2{,}5 \times \left(\sum_{i \in \{1,3,5,7,9\}} (R_i - 1) + \sum_{j \in \{2,4,6,8,10\}} (5 - R_j)\right)$$

Keterangan: $R_i$ adalah nilai jawaban pada nomor pernyataan ganjil (bermuatan positif) dan $R_j$ adalah nilai jawaban pada nomor pernyataan genap (bermuatan negatif). Rata-rata skor SUS seluruh responden kemudian diinterpretasikan berdasarkan kategori penerimaan (*Acceptable* jika $\ge 70$).

---

## 3.3 Alat dan Bahan Penelitian

Kebutuhan perangkat keras dan perangkat lunak yang digunakan selama proses pengembangan dan pengujian sistem meliputi:
1. **Perangkat Keras (*Hardware*):**
   * Laptop/PC pengembang (Sistem Operasi Windows 11) untuk penulisan kode aplikasi, menjalankan *server backend*, dan pengujian emulator.
   * *Smartphone* Android fisik dengan dukungan layanan aksesibilitas *Google TalkBack* dan mikrofon internal untuk pengujian audio serta *Speech-to-Text*.
2. **Perangkat Lunak (*Software*):**
   * **Mobile Front-End:** Flutter SDK & bahasa pemrograman Dart, dengan pustaka `provider`, `http`, `shared_preferences`, `speech_to_text`, dan `image_picker`.
   * **Backend & Web Admin:** Node.js v24, *framework* Express.js, *template engine* EJS + Tailwind CSS, autentikasi `jsonwebtoken` & `bcryptjs`, serta modul basis data bawaan `node:sqlite`.
   * **Tools Pendukung:** Visual Studio Code, Android SDK/Emulator, dan Git/peramban web.

---

## 3.4 Perancangan Sistem (*Use Case Diagram*)

Sistem *Marketplace* WARDIS memiliki 3 (tiga) aktor utama yang berinteraksi sesuai hak akses masing-masing:
* **Aktor 1: Admin (Website Dashboard):** Melakukan *login* portal admin, memverifikasi pendaftaran toko penjual tunanetra (setujui/tolak dengan catatan), mengelola akun pengguna (aktif/blokir), dan memantau seluruh transaksi platform.
* **Aktor 2: Penjual Tunanetra (Aplikasi Mobile):** Melakukan registrasi ringkas dan *login*, mengelola profil toko, mengelola katalog produk dengan dikte suara (*Speech-to-Text*), memproses pesanan masuk, serta melihat riwayat penghasilan toko.
* **Aktor 3: Pembeli / Umum & Tunanetra (Aplikasi Mobile):** Melakukan registrasi dan *login*, mencari produk dengan teks maupun suara, mengelola keranjang belanja, melakukan *checkout* & pembayaran (simulasi *Midtrans Sandbox* atau COD), serta melacak status dan nomor resi pesanan.

#### Diagram Use Case Sistem WARDIS
```mermaid
flowchart LR
    %% Definisi Aktor
    Admin["Admin<br>(Web Dashboard)"]
    Penjual["Penjual Tunanetra<br>(Aplikasi Mobile)"]
    Pembeli["Pembeli Tunanetra & Umum<br>(Aplikasi Mobile)"]

    %% Batasan Sistem (System Boundary)
    subgraph Sistem_Wardis["SISTEM MARKETPLACE WARDIS"]
        %% Modul Admin
        UC_A1(["Login Portal Admin"])
        UC_A2(["Verifikasi Toko Penjual Tunanetra"])
        UC_A3(["Kelola & Blokir Akun Pengguna"])
        UC_A4(["Monitoring Seluruh Transaksi"])

        %% Modul Bersama (Auth)
        UC_Auth(["Registrasi & Login Akun (JWT)"])

        %% Modul Penjual
        UC_P1(["Kelola Profil Toko"])
        UC_P2(["Kelola Produk (Dikte Suara / STT)"])
        UC_P3(["Kelola Pesanan Masuk"])
        UC_P4(["Lihat Riwayat Penghasilan"])

        %% Modul Pembeli
        UC_B1(["Pencarian Produk (Suara & Teks)"])
        UC_B2(["Kelola Keranjang Belanja"])
        UC_B3(["Checkout & Pembayaran (Midtrans / COD)"])
        UC_B4(["Lacak Status & Resi Pesanan"])
    end

    %% Relasi Admin
    Admin --- UC_A1
    Admin --- UC_A2
    Admin --- UC_A3
    Admin --- UC_A4

    %% Relasi Penjual
    Penjual --- UC_Auth
    Penjual --- UC_P1
    Penjual --- UC_P2
    Penjual --- UC_P3
    Penjual --- UC_P4

    %% Relasi Pembeli
    Pembeli --- UC_Auth
    Pembeli --- UC_B1
    Pembeli --- UC_B2
    Pembeli --- UC_B3
    Pembeli --- UC_B4
```

---

## 3.5 Perancangan Arsitektur dan Basis Data (ERD)

### 3.5.1 Arsitektur Sistem *Client-Server*
```mermaid
flowchart LR
    Mobile["Aplikasi Mobile Android<br>(Flutter + TalkBack + STT)"] <-->|"REST API (HTTP/JSON + JWT)"| API["Backend Server<br>(Node.js + Express.js)"]
    Web["Website Dashboard Admin<br>(Browser + EJS Tailwind)"] <-->|"Cookie Session / HTTP"| API
    API <-->|"SQL Query (node:sqlite)"| DB[("Basis Data SQLite<br>5 Tabel Relasional")]
```

### 3.5.2 *Entity Relationship Diagram* (ERD)
Basis data relasional dibangun menggunakan SQLite dengan 5 tabel utama yang saling berelasi melalui kunci asing (*Foreign Key*):

```mermaid
erDiagram
    USERS ||--o{ STORES : "memiliki / mengelola"
    USERS ||--o{ ORDERS : "melakukan pemesanan"
    STORES ||--o{ PRODUCTS : "menjual"
    ORDERS ||--|{ ORDER_DETAILS : "memiliki rincian"
    PRODUCTS ||--o{ ORDER_DETAILS : "tercantum dalam"

    USERS {
        string id PK "Primary Key"
        string nama "Nama lengkap pengguna"
        string email UK "Email unik login"
        string password "Password hash bcrypt"
        enum role "admin, penjual, pembeli"
        string no_hp "Nomor telepon/WA"
        enum status "aktif, diblokir"
    }

    STORES {
        string id PK "Primary Key"
        string user_id FK "Relasi ke USERS"
        string nama_toko "Nama toko/usaha"
        text alamat_toko "Alamat pengiriman toko"
        string jenis_disabilitas "Fokus: Tunanetra / Low Vision"
        string kota "Kota/kabupaten toko"
        text deskripsi_toko "Deskripsi usaha (opsional)"
        text foto_toko "Foto/logo toko (opsional)"
        integer is_verified "0: Pending, 1: Terverifikasi, -1: Ditolak"
        text catatan_verifikasi "Catatan validasi admin"
    }

    PRODUCTS {
        string id PK "Primary Key"
        string store_id FK "Relasi ke STORES"
        string nama_produk "Nama produk"
        string kategori "Kategori produk"
        integer harga "Harga satuan produk"
        text deskripsi "Deskripsi produk"
        integer stok "Jumlah ketersediaan"
        text image_url "URL gambar produk"
    }

    ORDERS {
        string id PK "Primary Key"
        string user_id FK "Relasi ke USERS"
        integer total_harga "Total tagihan transaksi"
        string status_pesanan "Menunggu Pembayaran, Diproses, Dikirim, Selesai"
        string metode_pembayaran "Midtrans Sandbox, COD, dll"
        string nomor_resi "Nomor resi pengiriman"
        text alamat_pengiriman "Alamat tujuan pembeli"
        text catatan "Catatan pembeli"
        string snap_token "Token simulasi Midtrans"
        datetime tanggal "Waktu transaksi"
    }

    ORDER_DETAILS {
        string id PK "Primary Key"
        string order_id FK "Relasi ke ORDERS"
        string product_id FK "Relasi ke PRODUCTS"
        string nama_produk "Snapshot nama produk"
        integer harga_satuan "Harga saat transaksi"
        integer jumlah "Kuantitas beli"
        integer subtotal "Total harga item"
    }
```

#### Rincian Struktur Tabel Basis Data

1. **Tabel `users`:** Menyimpan akun Administrator, Penjual Tunanetra, dan Pembeli beserta status blokir akun (`aktif`/`diblokir`).
2. **Tabel `stores`:** Menyimpan identitas toko penjual tunanetra beserta status validasi dari Website Admin (`is_verified`: `0` menunggu, `1` terverifikasi, `-1` ditolak).
3. **Tabel `products`:** Menyimpan katalog barang milik masing-masing toko beserta kategori, harga, stok, dan deskripsi produk.
4. **Tabel `orders`:** Menyimpan kepala transaksi pembelian, total tagihan, metode pembayaran, `snap_token` simulasi Midtrans, nomor resi, dan status pengiriman.
5. **Tabel `order_details`:** Menyimpan rincian item barang per pesanan beserta *snapshot* nama dan harga satuan produk saat transaksi terjadi.
