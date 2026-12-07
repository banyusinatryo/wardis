# PANDUAN LENGKAP & NASKAH PRESENTASI MONEV TUGAS AKHIR
**Aplikasi Mobile E-Commerce Inklusif "Warung Disabilitas" (WARDIS) untuk Penyandang Tunanetra**

---

## 📌 1. INFORMASI & IDENTITAS PRESENTASI
* **Nama Mahasiswa:** Banyu Sinatryo Irvanditama
* **NIM:** 1152000051
* **Program Studi:** Teknik Informatika
* **Perguruan Tinggi:** Institut Teknologi Indonesia (ITI)
* **Semester Akademik:** Ganjil 2026/2027
* **Agenda:** Monitoring dan Evaluasi (MONEV) Tugas Akhir
* **Judul Tugas Akhir:**  
  *Rancang Bangun Aplikasi Mobile E-Commerce Inklusif “Warung Disabilitas” (WARDIS) untuk Penyandang Tunanetra Menggunakan Metode User-Centered Design (UCD)*

---

## ⚡ 2. CHEATSHEET KILAT SEBELUM MASUK RUANGAN
1. **Inti Masalah:** E-commerce saat ini murni visual; elemen tombol/foto tidak berlabel audio, keyboard layar sentuh menyulitkan tunanetra, dan harga dibaca mengeja digit satu per satu oleh *TalkBack*.
2. **Solusi WARDIS:** Aplikasi mobile Flutter ramah pembaca layar (*Semantic Widgets*), pencarian barang berbasis suara (*Speech-to-Text id_ID*), dan harga diformat percakapan natural (`harga_baca: "150 ribu rupiah"`).
3. **Kondisi Nyata Aplikasi Saat Ini (Jujur & Aman Dipertanggungjawabkan):**
   * Perancangan sistem (Use Case dengan include/extend & ERD 11 tabel): **Selesai**.
   * Struktur kode Flutter: **Sudah modular** (`main.dart`, `search_view.dart`, `product.dart`).
   * Data produk: **Masih data contoh (dummy)**, siap dihubungkan ke backend database.
   * Pencarian suara: **Input suara sudah berhasil ditangkap ke teks**, integrasi filter katalog otomatis dan pengumuman suara otomatis masuk ke tahap pengerjaan berikutnya.
4. **Metode Pengujian:** Wawancara lisan observasional langsung + panduan kuesioner baku *System Usability Scale* (SUS), responden **tidak perlu melihat layar HP sama sekali**.

---

## 🖥️ 3. PANDUAN SLIDE-BY-SLIDE & NASKAH PEMBICARA (TOTAL 11 SLIDE)

---

### SLIDE 1: JUDUL & IDENTITAS MAHASISWA
* **Tampilan Visual:** 
  * Badge: MONITORING & EVALUASI TUGAS AKHIR
  * Judul: Rancang Bangun Aplikasi Mobile E-Commerce Inklusif “Warung Disabilitas” (WARDIS) untuk Penyandang Tunanetra
  * Subjudul: Penerapan Metode User-Centered Design (UCD) dan Optimasi Aksesibilitas Screen Reader Berbasis Standar WCAG 2.1 pada Framework Flutter
  * Data Mahasiswa: Banyu Sinatryo Irvanditama (1152000051) | Teknik Informatika ITI
* **Naskah Pembicara:**
  > *"Selamat pagi Bapak dan Ibu Dosen Penguji serta Dosen Pembimbing yang saya hormati. Terima kasih atas waktu dan kesempatan yang diberikan kepada saya pagi ini.*
  > 
  > *Perkenalkan, saya Banyu Sinatryo Irvanditama, NIM 1152000051 dari Program Studi Teknik Informatika ITI. Hari ini saya akan memaparkan perkembangan penelitian Tugas Akhir saya yang berjudul 'Rancang Bangun Aplikasi Mobile E-Commerce Inklusif Warung Disabilitas (WARDIS) untuk Penyandang Tunanetra Menggunakan Metode User-Centered Design'.*
  > 
  > *Riset ini berfokus langsung pada rekan-rekan penyandang disabilitas netra (tunanetra), agar mereka dapat berbelanja maupun mengelola usaha toko secara mandiri."*

---

### SLIDE 2: LATAR BELAKANG & TANTANGAN TUNANETRA
* **Tampilan Visual:**
  * **Kartu 1 - Kebutuhan Kemandirian:** Tunanetra memiliki hak dan potensi ekonomi yang setara, namun akses belanja digital saat ini masih sangat terbatas.
  * **Kartu 2 - Kendala E-Commerce Mainstream:** Mayoritas aplikasi belanja dirancang murni visual. Tombol dan gambar tanpa label teks alternatif, membuat pembaca layar (*TalkBack*) gagal membaca fungsi elemen.
  * **Kartu 3 - Hambatan Ketik & Baca:** Mengetik di keyboard virtual layar sentuh sangat menyulitkan; angka nominal harga dibaca kaku mengeja per digit.
  * **Box Solusi:** Platform WARDIS berbasis Flutter dengan navigasi penuh *TalkBack*, *Speech-to-Text* bahasa Indonesia, dan deskripsi suara alami.
* **Naskah Pembicara:**
  > *"Bapak dan Ibu sekalian, latar belakang riset ini berawal dari kendala nyata yang dialami rekan-rekan tunanetra saat berbelanja online.*
  > 
  > *Hampir seluruh e-commerce saat ini dirancang murni untuk orang yang berpenglihatan awas. Ketika teman tunanetra mengaktifkan TalkBack di ponsel Android, sistem hanya membaca 'tombol tanpa label' atau deretan angka acak karena tidak ada text alternative sesuai pedoman WCAG 2.1. Selain itu, mengetik di layar sentuh sangat tidak praktis bagi mereka.*
  > 
  > *Oleh karena itu, WARDIS dibangun untuk menghadirkan pengalaman belanja inklusif yang dinavigasikan lewat pendengaran dan perintah suara bahasa Indonesia."*

---

### SLIDE 3: RUMUSAN MASALAH & TUJUAN PENELITIAN
* **Tampilan Visual:**
  * **Rumusan Masalah:**
    1. Bagaimana merancang UI mobile e-commerce ramah tunanetra menggunakan *Semantic Widgets* Flutter berpedoman WCAG 2.1?
    2. Bagaimana menerapkan tahapan UCD agar alur suara dan interaksi audio sesuai dengan kebutuhan nyata tunanetra?
  * **Tujuan Penelitian:**
    1. Membangun purwarupa aplikasi WARDIS yang responsif terhadap *TalkBack* dan perintah suara (*Speech-to-Text id_ID*).
    2. Menguji kegunaan aplikasi bersama pengguna tunanetra melalui wawancara lisan observasional dan kuesioner terpandu *System Usability Scale* (SUS).
* **Naskah Pembicara:**
  > *"Fokus penelitian ini menjawab dua hal: pertama, bagaimana mengimplementasikan standar WCAG 2.1 pada Flutter agar aplikasi komunikatif saat didengar lewat pembaca layar. Kedua, bagaimana menerapkan siklus UCD agar antarmuka benar-benar sesuai dengan kebiasaan tunanetra.*
  > 
  > *Tujuannya adalah menghasilkan prototipe aplikasi mobile yang siap pakai serta menguji kelayakannya melalui wawancara lisan observasional langsung dan pengukuran skor usability yang terukur."*

---

### SLIDE 4: RUANG LINGKUP & FITUR AKSESIBILITAS TUNANETRA
* **Tampilan Visual:**
  * **Pilar 1 - Navigasi TalkBack & Semantics:** Pembungkusan elemen UI dengan `Semantics` dan `excludeSemantics: true` agar dibaca satu kalimat utuh.
  * **Pilar 2 - Pencarian Suara (STT):** Integrasi perintah suara bahasa Indonesia tanpa perlu mengetik manual di keyboard layar sentuh.
  * **Pilar 3 - Deskripsi Harga Alami:** Variabel `harga_baca` mengubah nominal Rp 150000 menjadi ucapan "150 ribu rupiah".
  * **Pilar 4 - Marketplace Multi-Vendor Inklusif:** Android Flutter, mewadahi penjual khusus tunanetra dan pembeli (tunanetra & umum), terintegrasi Midtrans Sandbox & COD.
* **Naskah Pembicara:**
  > *"Ruang lingkup penelitian ini difokuskan secara spesifik: seluruh elemen UI dioptimalkan dengan Semantic Widgets Flutter agar TalkBack tidak membaca elemen acak. Kami menyematkan fitur Speech-to-Text bahasa Indonesia agar pengguna cukup berbicara saat mencari barang, memformat pembacaan harga menjadi kalimat percakapan natural seperti '150 ribu rupiah', serta transaksi multi-vendor via Midtrans Sandbox dan opsi COD."*

---

### SLIDE 5: METODOLOGI RISET (USER-CENTERED DESIGN)
* **Tampilan Visual:**
  * **Fase 1 - Specify Context of Use:** Identifikasi karakteristik tunanetra & TalkBack. `[SELESAI]`
  * **Fase 2 - Specify Requirements:** Spesifikasi fungsional & standar POUR WCAG 2.1. `[SELESAI]`
  * **Fase 3 - Create Design Solutions:** Pengkodean modul semantik Flutter & suara. `[SEDANG BERJALAN - PROGRESS]`
  * **Fase 4 - Evaluate Against Requirements:** Wawancara observasi langsung & Guided SUS. `[TAHAP BERIKUTNYA]`
* **Naskah Pembicara:**
  > *"Metodologi yang digunakan adalah User-Centered Design (UCD). Fase 1 dan 2 terkait pemahaman konteks tunanetra serta analisis kebutuhan WCAG 2.1 telah selesai. Saat ini pengerjaan berada di Fase 3, yaitu mewujudkan solusi ke dalam kode Flutter.*
  > 
  > *Nantinya pada Fase 4, evaluasi akan dilakukan melalui wawancara lisan observasional langsung agar responden tunanetra dapat memberikan masukan secara nyaman tanpa terbebani membuka form di layar ponsel."*

---

### SLIDE 6: PERANCANGAN SISTEM (USE CASE DIAGRAM)
* **Tampilan Visual:**
  * Sisi Kiri: Gambar diagram Use Case WARDIS (lengkap dengan 3 aktor pengguna, 2 sistem eksternal, relasi `«include»` checkout $\rightarrow$ pembayaran, dan relasi `«extend»` fitur suara).
  * Sisi Kanan: Kartu ringkasan peran (Admin Sistem, Pemilik Warung Tunanetra, Pelanggan Umum & Tunanetra, serta Sistem Eksternal STT/TTS API & Midtrans).
* **Naskah Pembicara:**
  > *"Ini adalah Use Case Diagram dari sistem WARDIS. Terdapat 3 aktor pengguna dan 2 sistem eksternal:*
  > *1. Admin Sistem: mengelola user, memverifikasi akun pemilik warung tunanetra, dan memantau transaksi.*
  > *2. Pemilik Warung (Tunanetra): mengelola produk dan pesanan masuk yang didukung fitur suara, serta melihat riwayat pendapatan.*
  > *3. Pelanggan (Umum maupun Tunanetra): mencari barang, mengelola keranjang, checkout yang wajib menyertakan pemilihan metode bayar (relasi include), melacak pesanan, dan memberi ulasan.*
  > 
  > *Fitur suara digambarkan dengan relasi extend karena sifatnya alternatif: pengguna bebas memilih mencari atau menambah barang lewat suara maupun cara biasa."*

---

### SLIDE 7: PERANCANGAN BASIS DATA (ERD MULTI-VENDOR)
* **Tampilan Visual:**
  * Sisi Kiri: Gambar diagram ERD lengkap (11 tabel: `users`, `locations`, `seller_profiles`, `categories`, `products`, `carts`, `cart_items`, `transactions`, `transaction_details`, `reviews`, `voice_search_logs`).
  * Sisi Kanan: Kotak sorotan fitur khusus tunanetra (`voice_search_logs`, `voice_greeting`, `audio_description`, `description_audio`).
* **Naskah Pembicara:**
  > *"Ini adalah skema Entity Relationship Diagram (ERD) dari sistem WARDIS. Yang membedakan database ini dari e-commerce biasa adalah dukungan native terhadap interaksi audio:*
  > *1. Tabel `voice_search_logs`: mencatat teks ucapan hasil Speech-to-Text untuk mengevaluasi tingkat akurasi pengenalan suara.*
  > *2. Atribut `voice_greeting` di `seller_profiles`: salam sapaan audio saat pembeli membuka lapak toko.*
  > *3. Atribut `audio_description` pada kategori dan `description_audio` pada produk: menyimpan rekaman audio rincian barang sebagai pendamping teks visual.*
  > 
  > *Relasi multi-vendor juga telah lengkap mulai dari pemisahan lokasi, keranjang belanja, hingga penguncian harga satuan saat transaksi."*

---

### SLIDE 8: RANCANGAN ALUR INTERAKSI SUARA & STATUS IMPLEMENTASI
* **Tampilan Visual:** Status Alur 5 Langkah:
  * **Langkah 1 [SUDAH]:** Eksplorasi katalog, TalkBack membaca label semantik tombol mic.
  * **Langkah 2 [SUDAH]:** Ketuk dua kali mic, library `speech_to_text` aktif (`id_ID`).
  * **Langkah 3 [SUDAH]:** Pengguna berbicara, suara dikonversi ke string teks secara real-time.
  * **Langkah 4 [SEBAGIAN]:** Teks hasil pencarian sudah dibungkus Semantics agar terbaca TalkBack. Pengumuman suara otomatis (*announce*) akan dilengkapi.
  * **Langkah 5 [RENCANA]:** Daftar katalog otomatis terfilter sesuai kata kunci suara.
* **Naskah Pembicara:**
  > *"Slide ini memperlihatkan alur interaksi pencarian suara dan status implementasinya: Langkah 1 sampai 3 sudah berjalan di aplikasi kita. Tombol mic berlabel semantik, dan modul speech-to-text sudah berhasil mengubah ucapan bahasa Indonesia menjadi teks secara real-time.*
  > 
  > *Langkah 4 baru sebagian: teks hasil suara sudah bisa dibaca TalkBack, dan pengumuman suara otomatisnya akan ditambahkan. Sedangkan Langkah 5, yaitu penyaringan produk otomatis berdasarkan kata kunci suara, akan diselesaikan pada tahap berikutnya."*

---

### SLIDE 9: PROGRESS CAPAIAN KODE FLUTTER (DEMO PROGRESS)
* **Tampilan Visual:**
  * **Pemisahan Kode:** Struktur `main.dart` (katalog), `search_view.dart` (suara), dan `product.dart` (model data). Data produk saat ini berupa data contoh (dummy) yang siap dihubungkan ke database.
  * **Semantics TalkBack (`main.dart`):** Penggunaan `excludeSemantics: true` dan label kalimat utuh informatif + properti `harga_baca`.
  * **Modul Suara (`search_view.dart`):** Pengenalan ucapan `id_ID` real-time dan feedback perubahan status mic (warna tombol dan label suara TalkBack).
* **Naskah Pembicara:**
  > *"Pada slide ini saya menunjukkan implementasi kode Flutter yang telah berjalan: Pertama, kode sudah dipisahkan antara model data, halaman katalog, dan halaman pencarian suara. Data produk saat ini masih berupa data contoh dan siap dihubungkan ke backend.*
  > 
  > *Kedua, pada file `main.dart`, kami menerapkan widget `Semantics` dengan `excludeSemantics: true`. Hasilnya, TalkBack membaca satu kalimat deskripsi produk yang utuh dan wajar, bukan potongan teks terpisah. Kami juga menambahkan properti `harga_baca` agar nominal dibaca '150 ribu rupiah'.*
  > 
  > *Ketiga, pada `search_view.dart`, modul Speech-to-Text sudah aktif mendeteksi suara dengan perubahan status yang komunikatif."*

---

### SLIDE 10: EVALUASI TEKNIS (KENDALA & SOLUSI)
* **Tampilan Visual:** 3 Kendala Teknis & Solusinya:
  * **Kendala 1 (Pelafalan Angka):** TalkBack mengeja angka per digit. $\rightarrow$ **Solusi:** Atribut `harga_baca` yang menghasilkan kalimat alami. Rencana berikutnya: fungsi konversi angka-ke-kata otomatis.
  * **Kendala 2 (Status Mic):** Pengguna tunanetra tidak melihat kondisi mikrofon. $\rightarrow$ **Solusi:** Label tombol berubah sesuai status ('Sedang mendengarkan...'). Rencana berikutnya: konfirmasi suara otomatis atas hasil ucapan.
  * **Kendala 3 (Metode Evaluasi Disabilitas):** Tunanetra tidak bisa mengisi kuesioner form sendiri di layar HP. $\rightarrow$ **Solusi:** Evaluasi dilakukan secara lisan melalui wawancara observasional langsung dan pencatatan skor SUS dibacakan oleh peneliti.
* **Naskah Pembicara:**
  > *"Selama proses pengerjaan, ada 3 kendala penting yang telah kami temukan solusinya: Pertama, pelafalan angka kaku di TalkBack diatasi dengan field harga_baca, dan nantinya akan dilengkapi fungsi otomatis.*
  > 
  > *Kedua, status mikrofon disampaikan lewat label suara yang dinamis sehingga TalkBack memberi tahu apakah mic sedang merekam atau standby.*
  > 
  > *Ketiga, pengujian kegunaan di lapangan tidak akan membebani tunanetra mengisi form sendiri di ponsel, melainkan dilakukan secara lisan lewat wawancara observasional langsung di mana saya yang mencatat respons skornya."*

---

### SLIDE 11: RENCANA TINDAK LANJUT & PENUTUP
* **Tampilan Visual:** 4 Langkah Pengembangan Berikutnya:
  1. *Melengkapi Fitur Pencarian Suara:* Menyelesaikan filter otomatis produk dan pengumuman hasil suara.
  2. *Membangun Backend & Database Sesuai ERD:* Mengganti data dummy dengan database relasional, termasuk menu pemilik warung tunanetra.
  3. *Integrasi Pembayaran Midtrans Sandbox & COD:* Menyelesaikan checkout dengan pembacaan ringkasan tagihan audio sebelum pembayaran.
  4. *Pengujian Responden Tunanetra & Laporan:* Wawancara observasi, evaluasi skor SUS lisan, serta penyusunan Bab 4 dan 5.
* **Naskah Pembicara:**
  > *"Sebagai penutup, ada empat langkah kerja yang akan saya selesaikan berikutnya: Pertama, melengkapi fitur pencarian suara dengan penyaringan katalog otomatis. Kedua, membangun backend database sesuai skema ERD agar tidak lagi memakai data contoh. Ketiga, integrasi pembayaran Midtrans Sandbox dan COD. Dan keempat, pengujian langsung bersama rekan-rekan tunanetra melalui wawancara observasional dan SUS terpandu, lalu merampungkan penulisan laporan Bab 4 dan 5.*
  > 
  > *Demikian paparan Monev Tugas Akhir saya. Terima kasih yang sebesar-besarnya kepada Bapak dan Ibu Dosen. Saya sangat mengharapkan masukan dan arahan konstruktif. Waktu saya kembalikan kepada Bapak/Ibu Dewan Penguji. Terima kasih."*

---
*Semoga sukses presentasi Monev-nya, Banyu! Kamu sudah memegang materi yang jujur, kuat, dan siap dipertanggungjawabkan.*
