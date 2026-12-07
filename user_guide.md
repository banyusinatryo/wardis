# Panduan Pengguna & Alur Sistem WARDIS (Warung Disabilitas)

Dokumen ini menjelaskan cara kerja, alur sistem, dan panduan penggunaan aplikasi **WARDIS** secara menyeluruh agar mudah dipahami dan dipresentasikan kepada dosen pembimbing, penguji, maupun pengguna akhir.

---

## 1. Gambaran Umum Sistem

**WARDIS (Warung Disabilitas)** adalah platform *e-commerce multi-vendor* inklusif yang mempertemukan **penjual penyandang disabilitas** dengan **pembeli (penyandang disabilitas maupun masyarakat umum)**.

### Tiga Aktor Utama dalam Sistem
1. **Pembeli (Umum & Disabilitas):** Menjelajahi katalog produk karya UMKM disabilitas, mencari barang lewat teks atau suara, berbelanja, membayar (Midtrans Sandbox / COD), dan melacak pengiriman.
2. **Penjual Disabilitas:** Membuka dan mengelola toko mandiri, menambah/mengubah produk menggunakan suara (*Speech-to-Text*), memproses pesanan masuk, dan memantau penghasilan.
3. **Admin (Website Dashboard Terpisah):** Memverifikasi keaslian akun penjual disabilitas (validasi komunitas), mengelola pengguna, dan memantau seluruh transaksi platform.

---

## 2. Mengenal 3 Profil Aksesibilitas (*Adaptive User Interface*)

Mengacu pada Proposal Tugas Akhir, WARDIS dirancang menggunakan pendekatan **Adaptive UI** dengan 3 mode aksesibilitas yang dapat dipilih melalui tab **Akun $\rightarrow$ Profil Aksesibilitas (Adaptive UI)**:

| Mode | Sasaran Pengguna | Tujuan Desain |
|---|---|---|
| **Mode Audio** *(Default)* | Penyandang Tunanetra | Mengoptimalkan `Semantics` dan `excludeSemantics` agar pembaca layar (*TalkBack* / *VoiceOver*) membaca kartu produk sebagai satu kalimat audio yang natural (termasuk ejaan harga seperti *"150 ribu rupiah"*), serta pencarian & input data berbasis suara (`id_ID`). |
| **Mode Piktogram** | Disabilitas Kognitif | Menyederhanakan kepadatan teks dan menonjolkan ikon/piktogram besar yang mudah dikenali untuk mencegah *cognitive overload*. |
| **Mode Sentuh Luas** | Disabilitas Motorik | Memperbesar ukuran tombol, ikon, dan jarak antar elemen sentuh (*touch target*) agar navigasi tetap akurat dan meminimalkan salah ketuk (*missclick*). |

*(Catatan tahap pengerjaan: Saat ini UI pemilihan 3 mode sudah tersedia di tab Akun; efek perubahan tata letak secara global di seluruh layar akan diaktifkan pada Fase 3 State Management).*

---

## 3. Alur Penggunaan untuk Pembeli

Saat aplikasi dibuka, pengguna **langsung diarahkan ke Halaman Utama (Katalog)** tanpa dipaksa login terlebih dahulu agar dapat langsung melihat produk karya sahabat disabilitas.

```mermaid
flowchart LR
    A["Buka Aplikasi<br>(Tab Katalog)"] --> B["Filter Kategori /<br>Cari (Teks atau Suara)"]
    B --> C["Detail Produk<br>(Atur Jumlah)"]
    C --> D["Keranjang Belanja"]
    D --> E["Checkout<br>(Alamat & Midtrans / COD)"]
    E --> F["Lacak Status<br>(Pesanan Saya)"]
```

### Langkah demi Langkah Pembeli:
1. **Menjelajahi Katalog (Tab `Katalog`):**
   - Di bagian atas terdapat bilah pencarian **Cari produk teman disabilitas...** dengan tombol **Suara**, banner ajakan buka toko, dan filter kategori (*Semua*, *Pakaian & Sepatu*, *Kerajinan & Tas*, *Alat Bantu*, *Kuliner UMKM*).
   - Setiap kartu produk menampilkan **Nama Toko** dengan centang biru terverifikasi, jenis komunitas disabilitas pengrajin, kota asal, rating, jumlah terjual, dan harga.
2. **Mencari Produk dengan Suara atau Teks (`SearchView`):**
   - Ketuk bilah pencarian untuk membuka halaman pencarian.
   - **Cara Teks:** Ketik nama barang atau nama toko pada kolom di bagian atas, lalu tekan ikon cari atau tombol **Tampilkan Hasil Produk**.
   - **Cara Suara:** Ketuk tombol mikrofon bulat biru di bawah, ucapkan nama produk (misalnya *"Sepatu Kets"* atau *"Tongkat Netra"*), lalu ketuk **Tampilkan Hasil Produk**.
   - Katalog akan tersaring otomatis; ketuk **Reset** untuk menampilkan semua barang kembali.
3. **Melihat Detail Produk (`ProductDetailView`):**
   - Ketuk salah satu kartu produk untuk melihat detail lengkap toko, deskripsi produk, dan pengatur jumlah beli (`-` / `+`).
   - Pilih **Keranjang** untuk memasukkan ke daftar belanja, atau **Beli Sekarang** untuk langsung menuju pembayaran.
4. **Mengelola Keranjang (`CartView`):**
   - Ketuk ikon tas belanja di pojok kanan atas halaman Katalog.
   - Anda dapat menambah/mengurangi kuantitas barang atau menghapus barang, lalu ketuk **Checkout**.
5. **Checkout & Pembayaran (`CheckoutView`):**
   - Periksa atau ubah **Alamat Pengiriman**.
   - Pilih salah satu metode pembayaran:
     - **Virtual Account Bank (Midtrans Sandbox):** BCA, BNI, BRI, atau Mandiri.
     - **E-Wallet / QRIS (Midtrans Sandbox):** GoPay, ShopeePay, OVO, DANA, atau QRIS.
     - **Bayar di Tempat (COD):** Pembayaran tunai langsung ke kurir.
   - Ketuk **Bayar Sekarang** untuk melihat konfirmasi simulasi pembayaran, lalu pilih **Lacak Pesanan Saya**.
6. **Melacak Status Pesanan (`OrdersView`):**
   - Dapat dibuka setelah checkout atau lewat tab **Akun $\rightarrow$ Pesanan Saya**.
   - Menyediakan filter status: *Semua*, *Menunggu Pembayaran*, *Diproses*, *Dikirim*, dan *Selesai* beserta nomor resi pengiriman.

---

## 4. Alur Penggunaan untuk Penjual Disabilitas

Opsi untuk menjadi penjual dapat diakses dari **3 titik masuk** agar mudah ditemukan:
1. Tombol **"Buka Toko Sendiri (Gratis)"** pada banner halaman Katalog.
2. Tab **"Toko Saya"** pada navigasi bawah.
3. Kartu **"Buka Toko Disabilitas Sendiri"** pada tab **"Akun"**.

```mermaid
flowchart LR
    A["Tab Toko Saya /<br>Daftar Penjual"] --> B["Dashboard Toko<br>(Ringkasan & Menu)"]
    B --> C1["Kelola Profil Toko<br>(Dikte Suara)"]
    B --> C2["Tambah Produk via Suara /<br>Ubah Harga & Hapus"]
    B --> C3["Pesanan Masuk<br>(Proses -> Kirim)"]
    B --> C4["Riwayat Penghasilan"]
```

### Langkah demi Langkah Penjual:
1. **Mendaftar atau Masuk sebagai Penjual:**
   - Pada halaman **Daftar Akun Baru** (`RegisterView`), isi Nama, Email, Kata Sandi, Nomor HP, lalu pilih peran **Penjual (Sahabat Disabilitas)**.
   - Atau masuk melalui halaman **Masuk ke Wardis** (`LoginView`).
2. **Dashboard Toko Penjual (`SellerDashboardView`):**
   - Menampilkan kartu identitas toko dengan lencana *Disabilitas Terverifikasi*, ringkasan **Produk Aktif**, **Pesanan Baru**, dan **Total Saldo Penghasilan**.
3. **Mengelola Profil Toko (`SellerStoreProfileView`):**
   - Ketuk ikon **Pensil (Edit)** di pojok kanan kartu profil toko berwarna biru.
   - Ubah **Nama Toko**, **Komunitas/Jenis Disabilitas**, dan **Alamat Pengiriman Toko** (mendukung tombol mikrofon di kanan kolom Nama Toko & Alamat untuk pengisian lewat suara).
4. **Menambah Produk via Suara (`AddProductView`):**
   - Ketuk tombol **Tambah Produk (Dikte Suara)**.
   - Ketuk ikon mikrofon di samping kolom **Nama Produk**, **Harga Satuan**, atau **Deskripsi Produk** untuk mendiktekan data tanpa perlu mengetik manual.
   - Pilih kategori, atur stok (`-` / `+`), lalu ketuk **Simpan & Tayangkan Produk**.
5. **Mengelola Produk — Ubah Harga/Stok & Hapus (`SellerProductsView`):**
   - Ketuk kartu statistik **Produk Aktif** atau tombol **Kelola Produk (Ubah Harga / Hapus)**.
   - Ketuk **Ubah Harga/Stok** untuk memperbarui nominal harga dan jumlah stok, atau ketuk **Hapus** untuk menghapus barang dari katalog.
6. **Mengelola Pesanan Masuk (`SellerOrdersView`):**
   - Ketuk kartu **Pesanan Baru** atau tombol **Kelola Pesanan Masuk**.
   - Untuk pesanan berstatus *Pesanan Baru*, ketuk **Terima & Proses Pesanan** (status berubah menjadi *Diproses*).
   - Untuk pesanan berstatus *Diproses*, ketuk **Kirim Pesanan Sekarang** (status berubah menjadi *Dikirim*).
7. **Melihat Riwayat Penghasilan (`SellerEarningsView`):**
   - Ketuk kartu **Total Saldo Penghasilan** untuk melihat rincian dana masuk per transaksi.

---

## 5. Panduan Demo Cepat (Untuk Pengujian & Presentasi Sidang)

Karena aplikasi saat ini berada pada akhir **Fase 1 (Slicing Keseluruhan UI)** sebelum integrasi API server, tersedia akun dan tombol demo lokal untuk menguji seluruh alur dengan cepat:

### Akun Dummy Lokal (`lib/models/user.dart`)
| Peran | Email | Kata Sandi |
|---|---|---|
| **Pembeli** | `pembeli@wardis.com` | `password123` |
| **Penjual Disabilitas** | `penjual@wardis.com` | `password123` |

### Tombol Pintasan Demo (Tanpa Ketik Password):
- **Mencoba Sisi Penjual Langsung:** Buka tab **Toko Saya** $\rightarrow$ gulir ke bawah pada kotak oranye *"Uji Coba Tampilan Toko"* $\rightarrow$ ketuk **Buka Demo** (otomatis masuk sebagai *Siti Rahma*).
- **Mencoba Halaman Login:** Buka tab **Akun** $\rightarrow$ ketuk **Masuk ke Akun** $\rightarrow$ gunakan tombol cepat **Demo Pembeli** atau **Demo Penjual** di bagian bawah halaman.

---

## 6. Panduan Uji Aksesibilitas (*TalkBack* Android)

Untuk menguji kesesuaian antarmuka dengan pengguna tunanetra saat demo:
1. Aktifkan **TalkBack** di pengaturan perangkat Android (*Setelan $\rightarrow$ Aksesibilitas $\rightarrow$ TalkBack*).
2. Gunakan gestur **geser kanan/kiri (*swipe*)** untuk berpindah fokus antar elemen:
   - Pada kartu produk di Katalog, TalkBack tidak memecah bacaan per kata kecil, melainkan membacakan **satu kalimat ringkas yang terstruktur** (*nama produk, nama toko disabilitas, kota, harga dalam ejaan rupiah, rating, dan deskripsi*).
3. Gunakan gestur **ketuk dua kali (*double tap*)** di mana saja pada layar untuk menekan elemen yang sedang difokuskan.
4. Uji fitur **Pencarian Suara** dan **Tambah Produk (Dikte Suara)** dengan izin mikrofon aktif dan pastikan koneksi internet HP menyala (layanan *Speech Recognition* Android membutuhkan akses jaringan kecuali paket bahasa `id-ID` *offline* sudah diunduh di perangkat).

---

## 7. Batasan Versi Saat Ini (Pra-State Management & Pra-API)

- Perubahan data seperti menambah barang ke keranjang, mengedit harga produk penjual, atau mengubah mode *Adaptive UI* baru bekerja secara lokal per layar (*local state*) untuk pratinjau alur UI.
- Pada **Fase 3 (`Provider`)** dan **Fase 5 (`http` Fetching API)** mendatang, seluruh aksi tersebut akan tersimpan secara sinkron antar layar dan terhubung langsung ke database serta Website Admin.
