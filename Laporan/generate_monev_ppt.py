import os
import pptx
from pptx.util import Inches, Pt
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE

def create_presentation():
    prs = pptx.Presentation()
    prs.slide_width = Inches(13.333)
    prs.slide_height = Inches(7.5)
    blank_layout = prs.slide_layouts[6]

    # Palet Warna Modern & Aksesibel
    NAVY_DARK = RGBColor(15, 30, 54)        # #0F1E36 (Dark Navy)
    NAVY_CARD = RGBColor(24, 43, 73)        # #182B49 (Card pada background gelap)
    BLUE_PRIMARY = RGBColor(25, 118, 210)   # #1976D2 (Material Blue)
    BLUE_LIGHT = RGBColor(235, 243, 253)    # #EBF3FD
    TEAL_ACCENT = RGBColor(0, 168, 150)     # #00A896 (Teal / Cyan)
    TEAL_LIGHT = RGBColor(230, 247, 245)    # #E6F7F5
    ORANGE_ACCENT = RGBColor(230, 81, 0)    # #E65100
    GREEN_SUCCESS = RGBColor(46, 125, 50)   # #2E7D32
    GREEN_LIGHT = RGBColor(232, 245, 233)   # #E8F5E9
    YELLOW_WARN = RGBColor(245, 124, 0)     # #F57C00
    YELLOW_LIGHT = RGBColor(255, 243, 224)  # #FFF3E0
    BG_LIGHT = RGBColor(248, 250, 252)      # #F8FAFC (Soft Light Grey)
    CARD_BG = RGBColor(255, 255, 255)       # Putih bersih
    CARD_BORDER = RGBColor(226, 232, 240)   # #E2E8F0 (Border halus)
    TEXT_DARK = RGBColor(30, 41, 59)        # Slate 800 (Teks utama)
    TEXT_MUTED = RGBColor(100, 116, 139)    # Slate 500 (Teks sekunder)
    WHITE = RGBColor(255, 255, 255)

    FONT_MAIN = "Segoe UI"

    def add_bg(slide, color):
        rect = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, 0, 0, Inches(13.333), Inches(7.5))
        rect.fill.solid()
        rect.fill.fore_color.rgb = color
        rect.line.fill.background()
        return rect

    def add_header(slide, category, title, dark=False):
        badge = slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8), Inches(0.42), Inches(3.2), Inches(0.35))
        badge.fill.solid()
        badge.fill.fore_color.rgb = TEAL_LIGHT if not dark else NAVY_CARD
        badge.line.color.rgb = TEAL_ACCENT
        badge.line.width = Pt(1)
        tf_b = badge.text_frame
        tf_b.word_wrap = False
        tf_b.vertical_anchor = MSO_ANCHOR.MIDDLE
        p_b = tf_b.paragraphs[0]
        p_b.text = category.upper()
        p_b.font.name = FONT_MAIN
        p_b.font.size = Pt(9.5)
        p_b.font.bold = True
        p_b.font.color.rgb = TEAL_ACCENT
        p_b.alignment = PP_ALIGN.CENTER

        tb = slide.shapes.add_textbox(Inches(0.8), Inches(0.82), Inches(11.7), Inches(0.68))
        tf = tb.text_frame
        tf.word_wrap = True
        tf.vertical_anchor = MSO_ANCHOR.TOP
        p = tf.paragraphs[0]
        p.text = title
        p.font.name = FONT_MAIN
        p.font.size = Pt(21)
        p.font.bold = True
        p.font.color.rgb = TEXT_DARK if not dark else WHITE

    def set_notes(slide, notes_text):
        notes_slide = slide.notes_slide
        tf = notes_slide.notes_text_frame
        tf.text = notes_text

    # =========================================================================
    # SLIDE 1: COVER / TITLE SLIDE
    # =========================================================================
    s1 = prs.slides.add_slide(blank_layout)
    add_bg(s1, NAVY_DARK)

    top_bar = s1.shapes.add_shape(MSO_SHAPE.RECTANGLE, 0, 0, Inches(13.333), Inches(0.12))
    top_bar.fill.solid()
    top_bar.fill.fore_color.rgb = TEAL_ACCENT
    top_bar.line.fill.background()

    pill1 = s1.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(1.0), Inches(0.95), Inches(4.5), Inches(0.42))
    pill1.fill.solid()
    pill1.fill.fore_color.rgb = NAVY_CARD
    pill1.line.color.rgb = TEAL_ACCENT
    pill1.line.width = Pt(1.5)
    tf1 = pill1.text_frame
    tf1.vertical_anchor = MSO_ANCHOR.MIDDLE
    p = tf1.paragraphs[0]
    p.text = "MONITORING & EVALUASI (MONEV) TUGAS AKHIR"
    p.font.name = FONT_MAIN
    p.font.size = Pt(11)
    p.font.bold = True
    p.font.color.rgb = TEAL_ACCENT
    p.alignment = PP_ALIGN.CENTER

    title_box = s1.shapes.add_textbox(Inches(1.0), Inches(1.55), Inches(11.3), Inches(2.5))
    tf_title = title_box.text_frame
    tf_title.word_wrap = True
    p1 = tf_title.paragraphs[0]
    p1.text = "Rancang Bangun Aplikasi Mobile E-Commerce Inklusif\n“Warung Disabilitas” (WARDIS) untuk Penyandang Tunanetra"
    p1.font.name = FONT_MAIN
    p1.font.size = Pt(26)
    p1.font.bold = True
    p1.font.color.rgb = WHITE
    p1.space_after = Pt(10)

    p2 = tf_title.add_paragraph()
    p2.text = "Penerapan Metode User-Centered Design (UCD) dan Optimasi Aksesibilitas Screen Reader Berbasis Standar WCAG 2.1 pada Framework Flutter"
    p2.font.name = FONT_MAIN
    p2.font.size = Pt(14)
    p2.font.color.rgb = RGBColor(148, 163, 184)

    card_info = s1.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(1.0), Inches(4.3), Inches(11.3), Inches(2.4))
    card_info.fill.solid()
    card_info.fill.fore_color.rgb = NAVY_CARD
    card_info.line.color.rgb = RGBColor(39, 65, 107)
    card_info.line.width = Pt(1)

    info_box = s1.shapes.add_textbox(Inches(1.3), Inches(4.45), Inches(10.7), Inches(2.1))
    tf_info = info_box.text_frame
    tf_info.word_wrap = True

    def add_meta_line(tf, label, val, is_first=False):
        p = tf.paragraphs[0] if is_first else tf.add_paragraph()
        p.space_after = Pt(6)
        r1 = p.add_run()
        r1.text = f"{label:<22}: "
        r1.font.name = FONT_MAIN
        r1.font.bold = True
        r1.font.size = Pt(13)
        r1.font.color.rgb = TEAL_ACCENT
        r2 = p.add_run()
        r2.text = val
        r2.font.name = FONT_MAIN
        r2.font.size = Pt(13)
        r2.font.color.rgb = WHITE

    add_meta_line(tf_info, "Nama Mahasiswa", "Banyu Sinatryo Irvanditama", is_first=True)
    add_meta_line(tf_info, "NIM", "1152000051")
    add_meta_line(tf_info, "Program Studi", "Teknik Informatika - Institut Teknologi Indonesia (ITI)")
    add_meta_line(tf_info, "Periode Akademik", "Semester Ganjil 2026/2027")

    set_notes(s1, """PANDUAN PEMBICARA (SLIDE 1):
"Selamat pagi Bapak dan Ibu Dosen Penguji serta Dosen Pembimbing yang saya hormati.
Terima kasih banyak atas waktu dan kesempatan yang diberikan kepada saya pagi ini.

Perkenalkan, saya Banyu Sinatryo Irvanditama, NIM 1152000051 dari Program Studi Teknik Informatika Institut Teknologi Indonesia.
Hari ini saya ingin memaparkan perkembangan dan capaian penelitian Tugas Akhir saya yang berjudul:
'Rancang Bangun Aplikasi Mobile E-Commerce Inklusif Warung Disabilitas (WARDIS) untuk Penyandang Tunanetra Menggunakan Metode User-Centered Design'.

Riset ini berfokus langsung pada satu target pengguna utama, yaitu teman-teman penyandang disabilitas netra (tunanetra), agar mereka bisa berbelanja maupun mengelola toko secara mandiri tanpa harus selalu bergantung pada bantuan orang lain."
""")

    # =========================================================================
    # SLIDE 2: LATAR BELAKANG & TANTANGAN TUNANETRA
    # =========================================================================
    s2 = prs.slides.add_slide(blank_layout)
    add_bg(s2, BG_LIGHT)
    add_header(s2, "Latar Belakang", "Tantangan Nyata Penyandang Tunanetra di E-Commerce")

    cards_data = [
        ("Kebutuhan Kemandirian",
         "Penyandang tunanetra memiliki kebutuhan berbelanja dan potensi berwirausaha digital yang sama besarnya, namun ruang digital saat ini belum ramah aksesibilitas.",
         BLUE_PRIMARY, BLUE_LIGHT),
        ("Aplikasi Arus Utama Sulit Diakses",
         "Aplikasi belanja populer dirancang murni visual. Elemen tombol dan foto tidak memiliki label teks alternatif, sehingga fitur TalkBack gagal mendeskripsikan fungsinya.",
         ORANGE_ACCENT, YELLOW_LIGHT),
        ("Kendala Mengetik & Membaca Angka",
         "Mengetik di keyboard virtual layar sentuh sangat melelahkan bagi tunanetra. Selain itu, pembacaan harga numerik sering dieja per digit sehingga membingungkan.",
         TEAL_ACCENT, TEAL_LIGHT),
    ]

    left_pos = [Inches(0.8), Inches(4.8), Inches(8.8)]
    card_w = Inches(3.73)

    for i, (title, desc, color, bg_col) in enumerate(cards_data):
        c_shape = s2.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, left_pos[i], Inches(1.65), card_w, Inches(3.2))
        c_shape.fill.solid()
        c_shape.fill.fore_color.rgb = CARD_BG
        c_shape.line.color.rgb = CARD_BORDER
        c_shape.line.width = Pt(1.2)

        h_shape = s2.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, left_pos[i] + Inches(0.2), Inches(1.85), card_w - Inches(0.4), Inches(0.7))
        h_shape.fill.solid()
        h_shape.fill.fore_color.rgb = bg_col
        h_shape.line.fill.background()
        tf_h = h_shape.text_frame
        tf_h.vertical_anchor = MSO_ANCHOR.MIDDLE
        p = tf_h.paragraphs[0]
        p.text = title
        p.font.name = FONT_MAIN
        p.font.size = Pt(13)
        p.font.bold = True
        p.font.color.rgb = color
        p.alignment = PP_ALIGN.CENTER

        tb = s2.shapes.add_textbox(left_pos[i] + Inches(0.25), Inches(2.7), card_w - Inches(0.5), Inches(2.0))
        tf_b = tb.text_frame
        tf_b.word_wrap = True
        p = tf_b.paragraphs[0]
        p.text = desc
        p.font.name = FONT_MAIN
        p.font.size = Pt(11.5)
        p.font.color.rgb = TEXT_DARK
        p.line_spacing = 1.25

    sol_shape = s2.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8), Inches(5.1), Inches(11.73), Inches(1.75))
    sol_shape.fill.solid()
    sol_shape.fill.fore_color.rgb = NAVY_CARD
    sol_shape.line.color.rgb = TEAL_ACCENT
    sol_shape.line.width = Pt(1.5)

    sol_tb = s2.shapes.add_textbox(Inches(1.1), Inches(5.25), Inches(11.1), Inches(1.45))
    tf_sol = sol_tb.text_frame
    tf_sol.word_wrap = True
    p1 = tf_sol.paragraphs[0]
    p1.text = "SOLUSI YANG DIKEMBANGKAN: PLATFORM WARDIS UNTUK TUNANETRA"
    p1.font.name = FONT_MAIN
    p1.font.size = Pt(12)
    p1.font.bold = True
    p1.font.color.rgb = TEAL_ACCENT
    p1.space_after = Pt(4)

    p2 = tf_sol.add_paragraph()
    p2.text = "Aplikasi mobile e-commerce berbasis Flutter yang dioptimalkan secara spesifik untuk penyandang tunanetra: interaksi penuh pembaca layar (TalkBack) dengan Semantic Widgets, pencarian barang menggunakan suara (Speech-to-Text bahasa Indonesia), serta deskripsi audio harga yang ramah didengar."
    p2.font.name = FONT_MAIN
    p2.font.size = Pt(11.5)
    p2.font.color.rgb = WHITE
    p2.line_spacing = 1.2

    set_notes(s2, """PANDUAN PEMBICARA (SLIDE 2):
"Bapak dan Ibu sekalian, alasan utama saya mengambil topik ini adalah karena melihat langsung kesulitan yang dihadapi rekan-rekan tunanetra saat berbelanja online.

Sebagian besar e-commerce saat ini dirancang murni untuk orang yang melihat visual. Ketika teman tunanetra mengaktifkan Screen Reader atau TalkBack di Android mereka, aplikasi belanja sering kali hanya membacakan 'tombol tanpa label' atau deretan angka acak. Tombol beli dan gambar produk tidak memiliki deskripsi suara sama sekali.
Selain itu, mengetik kata kunci pencarian menggunakan keyboard layar sentuh sangat menyulitkan mereka.

Oleh karena itu, aplikasi WARDIS dibangun dengan satu misi jelas: menghadirkan e-commerce yang ramah tunanetra dari akarnya—dapat dinavigasikan penuh lewat pendengaran (TalkBack) dan perintah suara bahasa Indonesia."
""")

    # =========================================================================
    # SLIDE 3: RUMUSAN MASALAH & TUJUAN PENELITIAN
    # =========================================================================
    s3 = prs.slides.add_slide(blank_layout)
    add_bg(s3, BG_LIGHT)
    add_header(s3, "Fokus Penelitian", "Rumusan Masalah & Tujuan Penelitian")

    c_left = s3.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8), Inches(1.65), Inches(5.66), Inches(5.2))
    c_left.fill.solid()
    c_left.fill.fore_color.rgb = CARD_BG
    c_left.line.color.rgb = CARD_BORDER
    c_left.line.width = Pt(1.2)

    h_left = s3.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(1.0), Inches(1.85), Inches(5.26), Inches(0.6))
    h_left.fill.solid()
    h_left.fill.fore_color.rgb = YELLOW_LIGHT
    h_left.line.fill.background()
    tf = h_left.text_frame
    tf.vertical_anchor = MSO_ANCHOR.MIDDLE
    p = tf.paragraphs[0]
    p.text = "RUMUSAN MASALAH"
    p.font.name = FONT_MAIN
    p.font.size = Pt(13)
    p.font.bold = True
    p.font.color.rgb = ORANGE_ACCENT
    p.alignment = PP_ALIGN.CENTER

    tb_left = s3.shapes.add_textbox(Inches(1.1), Inches(2.65), Inches(5.06), Inches(4.0))
    tf_l = tb_left.text_frame
    tf_l.word_wrap = True

    p = tf_l.paragraphs[0]
    p.text = "1. Aksesibilitas Pembaca Layar & Standar WCAG 2.1"
    p.font.name = FONT_MAIN
    p.font.size = Pt(13)
    p.font.bold = True
    p.font.color.rgb = TEXT_DARK
    p.space_after = Pt(4)

    p_sub = tf_l.add_paragraph()
    p_sub.text = "Bagaimana merancang dan membangun antarmuka aplikasi mobile 'Warung Disabilitas' yang sepenuhnya ramah bagi penyandang tunanetra dengan memanfaatkan Semantic Widgets Flutter sesuai pedoman WCAG 2.1?"
    p_sub.font.name = FONT_MAIN
    p_sub.font.size = Pt(11.5)
    p_sub.font.color.rgb = TEXT_MUTED
    p_sub.space_after = Pt(16)
    p_sub.line_spacing = 1.2

    p = tf_l.add_paragraph()
    p.text = "2. Penerapan Metode User-Centered Design (UCD)"
    p.font.name = FONT_MAIN
    p.font.size = Pt(13)
    p.font.bold = True
    p.font.color.rgb = TEXT_DARK
    p.space_after = Pt(4)

    p_sub = tf_l.add_paragraph()
    p_sub.text = "Bagaimana mengimplementasikan metode User-Centered Design (UCD) dalam proses pengembangan aplikasi agar alur navigasi suara dan audio feedback benar-benar sesuai dengan kebiasaan pengguna tunanetra?"
    p_sub.font.name = FONT_MAIN
    p_sub.font.size = Pt(11.5)
    p_sub.font.color.rgb = TEXT_MUTED
    p_sub.line_spacing = 1.2

    c_right = s3.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(6.86), Inches(1.65), Inches(5.66), Inches(5.2))
    c_right.fill.solid()
    c_right.fill.fore_color.rgb = CARD_BG
    c_right.line.color.rgb = CARD_BORDER
    c_right.line.width = Pt(1.2)

    h_right = s3.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(7.06), Inches(1.85), Inches(5.26), Inches(0.6))
    h_right.fill.solid()
    h_right.fill.fore_color.rgb = TEAL_LIGHT
    h_right.line.fill.background()
    tf = h_right.text_frame
    tf.vertical_anchor = MSO_ANCHOR.MIDDLE
    p = tf.paragraphs[0]
    p.text = "TUJUAN PENELITIAN"
    p.font.name = FONT_MAIN
    p.font.size = Pt(13)
    p.font.bold = True
    p.font.color.rgb = TEAL_ACCENT
    p.alignment = PP_ALIGN.CENTER

    tb_right = s3.shapes.add_textbox(Inches(7.16), Inches(2.65), Inches(5.06), Inches(4.0))
    tf_r = tb_right.text_frame
    tf_r.word_wrap = True

    p = tf_r.paragraphs[0]
    p.text = "1. Membangun Prototype Mobile Berbasis Suara & Audio"
    p.font.name = FONT_MAIN
    p.font.size = Pt(13)
    p.font.bold = True
    p.font.color.rgb = TEXT_DARK
    p.space_after = Pt(4)

    p_sub = tf_r.add_paragraph()
    p_sub.text = "Menghasilkan purwarupa aplikasi mobile Flutter yang mendukung pembaca layar TalkBack secara optimal dan menyediakan fitur pencarian produk melalui suara (Speech-to-Text bahasa Indonesia)."
    p_sub.font.name = FONT_MAIN
    p_sub.font.size = Pt(11.5)
    p_sub.font.color.rgb = TEXT_MUTED
    p_sub.space_after = Pt(16)
    p_sub.line_spacing = 1.2

    p = tf_r.add_paragraph()
    p.text = "2. Evaluasi Wawancara Lisan & Uji Usability Terpandu"
    p.font.name = FONT_MAIN
    p.font.size = Pt(13)
    p.font.bold = True
    p.font.color.rgb = TEXT_DARK
    p.space_after = Pt(4)

    p_sub = tf_r.add_paragraph()
    p_sub.text = "Menerapkan tahapan siklus UCD secara iteratif dan menguji tingkat kemudahan aplikasi bersama responden tunanetra melalui wawancara lisan langsung dan kuesioner terpandu System Usability Scale (SUS)."
    p_sub.font.name = FONT_MAIN
    p_sub.font.size = Pt(11.5)
    p_sub.font.color.rgb = TEXT_MUTED
    p_sub.line_spacing = 1.2

    set_notes(s3, """PANDUAN PEMBICARA (SLIDE 3):
"Fokus penelitian ini saya rangkum ke dalam 2 rumusan masalah utama:
Pertama: Bagaimana mengimplementasikan standar aksesibilitas WCAG 2.1 pada Flutter agar aplikasi dapat 'dibaca' dan 'didengar' dengan sangat jelas oleh pembaca layar.
Kedua: Bagaimana menerapkan metode User-Centered Design agar antarmuka yang dibuat benar-benar pas dengan alur berpikir pengguna tunanetra, bukan sekadar asumsi kita yang memiliki penglihatan normal.

Tujuannya sangat terarah:
1. Menghasilkan prototype aplikasi WARDIS yang responsif terhadap audio dan perintah suara.
2. Menguji kegunaannya langsung bersama teman-teman tunanetra melalui metode wawancara lisan observasional dan pengukuran skor usability terpandu."
""")

    # =========================================================================
    # SLIDE 4: RUANG LINGKUP & FITUR AKSESIBILITAS TUNANETRA
    # =========================================================================
    s4 = prs.slides.add_slide(blank_layout)
    add_bg(s4, BG_LIGHT)
    add_header(s4, "Batasan Sistem", "Ruang Lingkup & Fitur Unggulan untuk Tunanetra")

    grid_coords = [
        (Inches(0.8), Inches(1.65), Inches(5.66), Inches(2.55)),
        (Inches(6.86), Inches(1.65), Inches(5.66), Inches(2.55)),
        (Inches(0.8), Inches(4.35), Inches(5.66), Inches(2.55)),
        (Inches(6.86), Inches(4.35), Inches(5.66), Inches(2.55)),
    ]

    features = [
        ("NAVIGASI TALKBACK & SEMANTIC WIDGETS",
         "• Seluruh tombol dan kartu dibungkus komponen Semantics khusus.\n• Menggabungkan judul, harga, dan fungsi tombol menjadi satu kalimat deskripsi utuh tanpa elemen visual acak.\n• Mematuhi prinsip Perceivable & Operable pada WCAG 2.1.",
         BLUE_PRIMARY, BLUE_LIGHT),
        ("PENCARIAN PRODUK BERBASIS SUARA (STT)",
         "• Integrasi Speech-to-Text bahasa Indonesia (id_ID).\n• Pengguna tidak perlu mengetik; cukup ketuk mikrofon dan ucapkan nama barang dagangan yang dicari.\n• Hasil pengenalan suara dibacakan ulang sebagai konfirmasi audio.",
         TEAL_ACCENT, TEAL_LIGHT),
        ("DESKRIPSI HARGA & KONTEN ALAMI",
         "• Mengubah nominal angka menjadi kata percakapan alami melalui atribut 'harga_baca' (contoh: '150 ribu rupiah').\n• Mencegah TalkBack mengeja digit angka satu per satu yang membingungkan pendengaran.",
         ORANGE_ACCENT, YELLOW_LIGHT),
        ("PLATFORM MULTI-VENDOR & TRANSAKSI AMAN",
         "• Platform mobile Android menggunakan Flutter & bahasa Dart.\n• Mewadahi tunanetra baik sebagai pembeli maupun penjual produk.\n• Pembayaran terintegrasi simulasi Midtrans Sandbox (Virtual Account, QRIS) serta Bayar di Tempat (COD).",
         GREEN_SUCCESS, GREEN_LIGHT),
    ]

    for i, (f_title, f_desc, color, bg_col) in enumerate(features):
        x, y, w, h = grid_coords[i]
        card = s4.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, x, y, w, h)
        card.fill.solid()
        card.fill.fore_color.rgb = CARD_BG
        card.line.color.rgb = CARD_BORDER
        card.line.width = Pt(1.2)

        strip = s4.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, x + Inches(0.15), y + Inches(0.15), w - Inches(0.3), Inches(0.48))
        strip.fill.solid()
        strip.fill.fore_color.rgb = bg_col
        strip.line.fill.background()
        tf = strip.text_frame
        tf.vertical_anchor = MSO_ANCHOR.MIDDLE
        p = tf.paragraphs[0]
        p.text = f_title
        p.font.name = FONT_MAIN
        p.font.size = Pt(11)
        p.font.bold = True
        p.font.color.rgb = color
        p.alignment = PP_ALIGN.CENTER

        tb = s4.shapes.add_textbox(x + Inches(0.2), y + Inches(0.7), w - Inches(0.4), h - Inches(0.8))
        tf = tb.text_frame
        tf.word_wrap = True
        p = tf.paragraphs[0]
        p.text = f_desc
        p.font.name = FONT_MAIN
        p.font.size = Pt(11)
        p.font.color.rgb = TEXT_DARK
        p.line_spacing = 1.25

    set_notes(s4, """PANDUAN PEMBICARA (SLIDE 4):
"Bapak/Ibu, ruang lingkup penelitian ini difokuskan secara tajam pada kebutuhan aksesibilitas tunanetra:
1. Kami mengoptimalkan Semantic Widgets di Flutter agar TalkBack bisa menavigasi setiap elemen secara runut.
2. Kami menyematkan fitur Speech-to-Text bahasa Indonesia agar teman tunanetra tidak perlu bersusah payah mengetik di layar kaca.
3. Kami memformat teks harga menjadi kata-kata percakapan alami, misalnya '150 ribu rupiah', bukan sekadar angka yang dibaca kaku.
4. Aplikasi ini tetap merupakan marketplace fungsional dengan transaksi aman menggunakan simulasi Midtrans Sandbox dan sistem COD."
""")

    # =========================================================================
    # SLIDE 5: METODOLOGI PENELITIAN (USER-CENTERED DESIGN)
    # =========================================================================
    s5 = prs.slides.add_slide(blank_layout)
    add_bg(s5, BG_LIGHT)
    add_header(s5, "Metodologi Riset", "Tahapan User-Centered Design (UCD) Bersama Tunanetra")

    ucd_steps = [
        ("FASE 1", "Specify Context of Use",
         "Mengidentifikasi perilaku interaksi tunanetra: navigasi sapuan jari (swipe), ketukan ganda, dan ketergantungan mutlak pada audio TalkBack.",
         BLUE_PRIMARY, BLUE_LIGHT, "[SELESAI]"),
        ("FASE 2", "Specify Requirements",
         "Merumuskan kebutuhan sistem: kemudahan pencarian suara dan kepatuhan WCAG 2.1 (prinsip Perceivable, Operable, Understandable, Robust).",
         TEAL_ACCENT, TEAL_LIGHT, "[SELESAI]"),
        ("FASE 3", "Create Design Solutions",
         "Pengembangan kode Flutter menggunakan Semantics widget, integrasi library Speech-to-Text, dan perancangan database relasional.",
         ORANGE_ACCENT, YELLOW_LIGHT, "[SEDANG BERJALAN - PROGRESS]"),
        ("FASE 4", "Evaluate Against Reqs",
         "Wawancara observasional langsung dan evaluasi usability terpandu (Guided Oral SUS) bersama responden tunanetra.",
         GREEN_SUCCESS, GREEN_LIGHT, "[TAHAP BERIKUTNYA]"),
    ]

    col_w = Inches(2.78)
    col_gap = Inches(0.2)
    start_x = Inches(0.8)

    for i, (phase, name, desc, col, bg_col, status) in enumerate(ucd_steps):
        x = start_x + i * (col_w + col_gap)
        card = s5.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, x, Inches(1.65), col_w, Inches(4.5))
        card.fill.solid()
        card.fill.fore_color.rgb = CARD_BG
        card.line.color.rgb = CARD_BORDER
        card.line.width = Pt(1.2)

        b = s5.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, x + Inches(0.15), Inches(1.85), col_w - Inches(0.3), Inches(0.45))
        b.fill.solid()
        b.fill.fore_color.rgb = bg_col
        b.line.fill.background()
        tf = b.text_frame
        tf.vertical_anchor = MSO_ANCHOR.MIDDLE
        p = tf.paragraphs[0]
        p.text = phase
        p.font.name = FONT_MAIN
        p.font.size = Pt(11)
        p.font.bold = True
        p.font.color.rgb = col
        p.alignment = PP_ALIGN.CENTER

        stag = s5.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, x + Inches(0.2), Inches(2.4), col_w - Inches(0.4), Inches(0.35))
        stag.fill.solid()
        stag.fill.fore_color.rgb = GREEN_LIGHT if "SELESAI" in status else (YELLOW_LIGHT if "PROGRESS" in status else BLUE_LIGHT)
        stag.line.fill.background()
        tf_s = stag.text_frame
        tf_s.vertical_anchor = MSO_ANCHOR.MIDDLE
        p = tf_s.paragraphs[0]
        p.text = status
        p.font.name = FONT_MAIN
        p.font.size = Pt(9.5)
        p.font.bold = True
        p.font.color.rgb = GREEN_SUCCESS if "SELESAI" in status else (YELLOW_WARN if "PROGRESS" in status else BLUE_PRIMARY)
        p.alignment = PP_ALIGN.CENTER

        tb = s5.shapes.add_textbox(x + Inches(0.15), Inches(2.9), col_w - Inches(0.3), Inches(3.1))
        tf = tb.text_frame
        tf.word_wrap = True
        p = tf.paragraphs[0]
        p.text = name
        p.font.name = FONT_MAIN
        p.font.size = Pt(13)
        p.font.bold = True
        p.font.color.rgb = TEXT_DARK
        p.space_after = Pt(8)

        p2 = tf.add_paragraph()
        p2.text = desc
        p2.font.name = FONT_MAIN
        p2.font.size = Pt(11)
        p2.font.color.rgb = TEXT_MUTED
        p2.line_spacing = 1.25

    note_box = s5.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8), Inches(6.3), Inches(11.73), Inches(0.65))
    note_box.fill.solid()
    note_box.fill.fore_color.rgb = NAVY_CARD
    note_box.line.fill.background()
    tf_n = note_box.text_frame
    tf_n.vertical_anchor = MSO_ANCHOR.MIDDLE
    p = tf_n.paragraphs[0]
    p.text = "SIFAT ITERATIF UCD: Masukan wawancara langsung dari tunanetra akan menjadi umpan balik perbaikan sebelum sistem dirilis final."
    p.font.name = FONT_MAIN
    p.font.size = Pt(10.5)
    p.font.bold = True
    p.font.color.rgb = WHITE
    p.alignment = PP_ALIGN.CENTER

    set_notes(s5, """PANDUAN PEMBICARA (SLIDE 5):
"Mengapa penelitian ini memilih metodologi User-Centered Design (UCD)?
Karena bagi pengguna tunanetra, kita tidak bisa menebak-nebak kebutuhan mereka hanya dari sudut pandang kita yang berpenglihatan awas.
Pada Fase 1 dan 2, saya mendalami bagaimana teman tunanetra mengoperasikan smartphone dengan TalkBack, lalu menyusun spesifikasi kebutuhan berbasis standar POUR WCAG 2.1 (keduanya telah selesai).
Saat ini saya berada di Fase 3, yaitu mewujudkan solusi desain tersebut ke dalam baris kode program Flutter (sedang berjalan).
Nantinya pada Fase 4, evaluasi tidak membebani responden mengisi form di layar, melainkan dilakukan melalui wawancara lisan observasional dan dipandu secara terstruktur."
""")

    # =========================================================================
    # SLIDE 6: PERANCANGAN SISTEM: USE CASE & 3 AKTOR
    # =========================================================================
    s6 = prs.slides.add_slide(blank_layout)
    add_bg(s6, BG_LIGHT)
    add_header(s6, "Perancangan Fungsional", "Use Case Diagram Sistem WARDIS")

    # Kiri: gambar Use Case Diagram
    uc_card = s6.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8), Inches(1.65), Inches(6.6), Inches(5.24))
    uc_card.fill.solid()
    uc_card.fill.fore_color.rgb = RGBColor(17, 17, 17)
    uc_card.line.color.rgb = TEAL_ACCENT
    uc_card.line.width = Pt(1.5)
    uc_img = r"D:\WARDIS\Laporan\usecase_wardis.jpg"
    if os.path.exists(uc_img):
        s6.shapes.add_picture(uc_img, Inches(0.95), Inches(1.78), Inches(6.3), Inches(5.07))

    # Kanan: ringkasan peran aktor
    actors = [
        ("ADMIN SISTEM", "Kelola pengguna, verifikasi akun pemilik warung, pantau seluruh transaksi.", ORANGE_ACCENT),
        ("PEMILIK WARUNG (TUNANETRA)", "Kelola produk (bisa via suara), kelola & dengar pesanan masuk via suara, lihat riwayat penghasilan.", TEAL_ACCENT),
        ("PELANGGAN (UMUM & TUNANETRA)", "Cari produk (bisa via suara), keranjang, checkout + pilih metode bayar, lacak pesanan, beri ulasan.", BLUE_PRIMARY),
        ("SISTEM EKSTERNAL", "STT/TTS API untuk fitur suara; Payment Gateway Midtrans untuk pembayaran.", GREEN_SUCCESS),
    ]
    for i, (title, desc, color) in enumerate(actors):
        y = Inches(1.65) + i * Inches(1.33)
        card = s6.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(7.6), y, Inches(4.93), Inches(1.2))
        card.fill.solid()
        card.fill.fore_color.rgb = CARD_BG
        card.line.color.rgb = CARD_BORDER
        card.line.width = Pt(1.2)
        tb = s6.shapes.add_textbox(Inches(7.75), y + Inches(0.08), Inches(4.63), Inches(1.05))
        tf = tb.text_frame
        tf.word_wrap = True
        p = tf.paragraphs[0]
        p.text = title
        p.font.name = FONT_MAIN
        p.font.size = Pt(11)
        p.font.bold = True
        p.font.color.rgb = color
        p.space_after = Pt(3)
        p2 = tf.add_paragraph()
        p2.text = desc
        p2.font.name = FONT_MAIN
        p2.font.size = Pt(10)
        p2.font.color.rgb = TEXT_DARK
        p2.line_spacing = 1.15

    set_notes(s6, """PANDUAN PEMBICARA (SLIDE 6):
"Ini Use Case Diagram sistem WARDIS. Ada 3 aktor utama dan 2 sistem eksternal (STT/TTS API dan Midtrans):
1. Admin melalui Web Dashboard: bertugas memvalidasi bahwa penjual yang mendaftar benar-benar rekan disabilitas netra melalui verifikasi surat keterangan atau komunitas resmi.
2. Penjual Tunanetra: aplikasi ini memberi ruang bagi mereka untuk mengunggah produk dengan bantuan Speech-to-Text, memproses pesanan, dan mengecek pemasukan secara mandiri.
3. Pelanggan (masyarakat umum maupun tunanetra): dapat mencari barang dengan suara, checkout yang wajib menyertakan pemilihan metode bayar (include), melacak pesanan, dan memberi ulasan.
Fitur suara digambarkan sebagai extend, karena sifatnya alternatif: pengguna boleh memakai suara atau cara biasa."
""")

    # =========================================================================
    # SLIDE 7: STRUKTUR BASIS DATA RELASIONAL (ERD) - DIAGRAM & CALLOUT
    # =========================================================================
    s7 = prs.slides.add_slide(blank_layout)
    add_bg(s7, BG_LIGHT)
    add_header(s7, "Perancangan Basis Data", "Entity Relationship Diagram (ERD) & Optimasi Aksesibilitas Suara")

    # Left: Frame container for ERD Image
    img_card = s7.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.8), Inches(1.65), Inches(6.6), Inches(5.24))
    img_card.fill.solid()
    img_card.fill.fore_color.rgb = RGBColor(15, 23, 42)
    img_card.line.color.rgb = TEAL_ACCENT
    img_card.line.width = Pt(1.5)

    erd_img_path = r"D:\WARDIS\Laporan\erd_wardis.jpg"
    if os.path.exists(erd_img_path):
        s7.shapes.add_picture(erd_img_path, Inches(0.9), Inches(1.75), Inches(6.4), Inches(5.04))

    # Right: Callout card highlighting Accessibility Features in the ERD
    right_card = s7.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(7.6), Inches(1.65), Inches(4.93), Inches(5.24))
    right_card.fill.solid()
    right_card.fill.fore_color.rgb = CARD_BG
    right_card.line.color.rgb = CARD_BORDER
    right_card.line.width = Pt(1.2)

    rh = s7.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(7.75), Inches(1.8), Inches(4.63), Inches(0.55))
    rh.fill.solid()
    rh.fill.fore_color.rgb = TEAL_LIGHT
    rh.line.fill.background()
    tf_rh = rh.text_frame
    tf_rh.vertical_anchor = MSO_ANCHOR.MIDDLE
    p = tf_rh.paragraphs[0]
    p.text = "FITUR AKSESIBILITAS KHUSUS TUNANETRA"
    p.font.name = FONT_MAIN
    p.font.size = Pt(10.5)
    p.font.bold = True
    p.font.color.rgb = TEAL_ACCENT
    p.alignment = PP_ALIGN.CENTER

    tb_r = s7.shapes.add_textbox(Inches(7.75), Inches(2.45), Inches(4.63), Inches(4.3))
    tf_r = tb_r.text_frame
    tf_r.word_wrap = True

    erd_highlights = [
        ("1. Tabel voice_search_logs", "Mencatat teks ucapan (recognized_text) hasil Speech-to-Text untuk mengevaluasi dan melatih akurasi pencarian suara tunanetra."),
        ("2. Atribut voice_greeting (seller_profiles)", "Menyimpan salam sapaan audio toko saat pembeli tunanetra membuka profil lapak penjual disabilitas."),
        ("3. Atribut audio_description (categories)", "Narasi audio pengelompokan jenis produk yang dibacakan TalkBack secara jelas tanpa membebani kognitif."),
        ("4. Atribut description_audio (products)", "File audio deskripsi spesifikasi barang sebagai pendamping teks bagi pengguna tunanetra total."),
        ("5. Relasi Transaksi Lengkap & Aman", "Pemisahan entitas locations, carts, cart_items, transactions, transaction_details, dan reviews menjaga integritas e-commerce multi-vendor."),
    ]

    for k, (htit, hdesc) in enumerate(erd_highlights):
        p = tf_r.paragraphs[0] if k == 0 else tf_r.add_paragraph()
        r1 = p.add_run()
        r1.text = htit + "\n"
        r1.font.name = FONT_MAIN
        r1.font.bold = True
        r1.font.size = Pt(10)
        r1.font.color.rgb = BLUE_PRIMARY

        r2 = p.add_run()
        r2.text = hdesc + "\n"
        r2.font.name = FONT_MAIN
        r2.font.size = Pt(9)
        r2.font.color.rgb = TEXT_DARK
        p.space_after = Pt(3)
        p.line_spacing = 1.15

    set_notes(s7, """PANDUAN PEMBICARA (SLIDE 7):
"Bapak dan Ibu Dosen yang saya hormati, pada slide ini saya menampilkan diagram Entity Relationship Diagram (ERD) lengkap dari sistem WARDIS.
Yang menjadi keunggulan utama dari rancangan database ini adalah integrasi atribut aksesibilitas suara secara native:
1. Tabel voice_search_logs: mencatat riwayat hasil input suara pengguna untuk memonitor tingkat akurasi Speech-to-Text.
2. Atribut voice_greeting pada profil penjual: salam sapaan audio saat pembeli tunanetra membuka toko.
3. Atribut audio_description pada kategori dan description_audio pada produk: menyimpan rekaman audio deskripsi barang pelengkap teks visual bagi tunanetra total.
Skema relasional ini juga lengkap mendukung transaksi e-commerce multi-vendor dengan pemisahan tabel locations, carts, transactions, dan reviews."
""")

    # =========================================================================
    # SLIDE 8: ALUR FITUR PENCARIAN SUARA & AUDIO FEEDBACK
    # =========================================================================
    s8 = prs.slides.add_slide(blank_layout)
    add_bg(s8, BG_LIGHT)
    add_header(s8, "Rancangan Alur Interaksi Suara", "Alur Pencarian Produk via Suara & Status Implementasinya")

    flow_steps = [
        ("LANGKAH 1 · SUDAH", "Eksplorasi Katalog", "Pengguna bernavigasi dengan sapuan jari; TalkBack membacakan label semantik 'Tombol pencarian suara'."),
        ("LANGKAH 2 · SUDAH", "Aktifkan Mikrofon", "Ketuk dua kali tombol mic; modul speech_to_text aktif dengan bahasa Indonesia (id_ID)."),
        ("LANGKAH 3 · SUDAH", "Input Suara Pengguna", "Pengguna mengucapkan nama barang (misal: 'sepatu kets'); ucapan diubah menjadi teks secara real-time."),
        ("LANGKAH 4 · SEBAGIAN", "Konfirmasi Audio", "Teks hasil suara sudah diberi label Semantics sehingga bisa dibaca TalkBack. Pengumuman otomatis (announce) akan ditambahkan."),
        ("LANGKAH 5 · RENCANA", "Penyajian Hasil", "Daftar produk disaring sesuai kata kunci dan TalkBack membacakan ringkasan barang yang ditemukan."),
    ]

    s8_w = Inches(2.18)
    s8_gap = Inches(0.2)
    s8_start_x = Inches(0.8)

    for i, (step_num, step_title, step_desc) in enumerate(flow_steps):
        x = s8_start_x + i * (s8_w + s8_gap)
        card = s8.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, x, Inches(1.8), s8_w, Inches(4.8))
        card.fill.solid()
        card.fill.fore_color.rgb = CARD_BG
        card.line.color.rgb = CARD_BORDER
        card.line.width = Pt(1.2)

        sh = s8.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, x + Inches(0.12), Inches(1.95), s8_w - Inches(0.24), Inches(0.45))
        sh.fill.solid()
        sh.fill.fore_color.rgb = TEAL_LIGHT
        sh.line.fill.background()
        tf = sh.text_frame
        tf.vertical_anchor = MSO_ANCHOR.MIDDLE
        p = tf.paragraphs[0]
        p.text = step_num
        p.font.name = FONT_MAIN
        p.font.size = Pt(10)
        p.font.bold = True
        p.font.color.rgb = TEAL_ACCENT
        p.alignment = PP_ALIGN.CENTER

        tb = s8.shapes.add_textbox(x + Inches(0.12), Inches(2.55), s8_w - Inches(0.24), Inches(3.9))
        tf = tb.text_frame
        tf.word_wrap = True
        p = tf.paragraphs[0]
        p.text = step_title
        p.font.name = FONT_MAIN
        p.font.size = Pt(12)
        p.font.bold = True
        p.font.color.rgb = TEXT_DARK
        p.space_after = Pt(8)

        p2 = tf.add_paragraph()
        p2.text = step_desc
        p2.font.name = FONT_MAIN
        p2.font.size = Pt(10.5)
        p2.font.color.rgb = TEXT_MUTED
        p2.line_spacing = 1.25

    set_notes(s8, """PANDUAN PEMBICARA (SLIDE 8):
"Bapak/Ibu, alur pada slide ini menggambarkan bagaimana interaksi suara bekerja:
Pengguna tunanetra tidak perlu mengetik. Cukup mengetuk tombol mikrofon berlabel suara, lalu berbicara dalam bahasa Indonesia.
Langkah 1 sampai 3 sudah berjalan di aplikasi. Langkah 4 baru sebagian: teks hasil suara sudah bisa dibaca TalkBack, tetapi pengumuman otomatisnya belum. Langkah 5, yaitu penyaringan produk berdasarkan kata kunci suara, akan saya kerjakan pada tahap berikutnya."
""")

    # =========================================================================
    # SLIDE 9: PROGRESS CAPAIAN KODE FLUTTER (BUKTI NYATA IMPLEMENTASI)
    # =========================================================================
    s9 = prs.slides.add_slide(blank_layout)
    add_bg(s9, BG_LIGHT)
    add_header(s9, "Progres Implementasi", "Capaian Nyata Pengkodean Aplikasi (Flutter & Dart)")

    prog_cards = [
        ("STRUKTUR KODE MODULAR",
         "Pondasi Aplikasi Bersih",
         [
             "Struktur kode: lib/main.dart (katalog), lib/views/search_view.dart (pencarian suara), lib/models/product.dart (model produk).",
             "Dependensi aktif: speech_to_text ^6.6.1, provider ^6.1.2, http ^1.2.0.",
             "Data produk saat ini masih data contoh (dummy), siap dihubungkan ke backend."
         ],
         BLUE_PRIMARY, BLUE_LIGHT),
        ("WIDGET SEMANTIK TALKBACK",
         "Deskripsi Suara Alami",
         [
             "Penerapan Semantics(excludeSemantics: true) pada kartu produk.",
             "Mengemas informasi visual menjadi satu kalimat rapi: 'Produk: ..., Harga: ..., Deskripsi: ...'.",
             "Field 'harga_baca' ('150 ribu rupiah') mengatasi kelemahan TalkBack yang mengeja digit satu per satu."
         ],
         TEAL_ACCENT, TEAL_LIGHT),
        ("MODUL SPEECH-TO-TEXT",
         "Pencarian Suara Bahasa Indonesia",
         [
             "Komponen SearchView stateful dengan kontrol mikrofon interaktif.",
             "Pengaturan locale eksplisit 'id_ID' untuk ketepatan dialek lokal.",
             "Status mic disampaikan lewat warna (merah/biru) dan label suara: 'Sedang mendengarkan suara Anda'."
         ],
         ORANGE_ACCENT, YELLOW_LIGHT),
    ]

    for i, (title, sub, items, col, bg_col) in enumerate(prog_cards):
        x = Inches(0.8) + i * Inches(4.0)
        card = s9.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, x, Inches(1.65), Inches(3.73), Inches(5.2))
        card.fill.solid()
        card.fill.fore_color.rgb = CARD_BG
        card.line.color.rgb = CARD_BORDER
        card.line.width = Pt(1.2)

        badge = s9.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, x + Inches(0.15), Inches(1.85), Inches(3.43), Inches(0.75))
        badge.fill.solid()
        badge.fill.fore_color.rgb = bg_col
        badge.line.fill.background()
        tf = badge.text_frame
        tf.word_wrap = True
        tf.vertical_anchor = MSO_ANCHOR.MIDDLE
        p = tf.paragraphs[0]
        p.text = title
        p.font.name = FONT_MAIN
        p.font.size = Pt(11)
        p.font.bold = True
        p.font.color.rgb = col
        p.alignment = PP_ALIGN.CENTER
        p2 = tf.add_paragraph()
        p2.text = sub
        p2.font.name = FONT_MAIN
        p2.font.size = Pt(9.5)
        p2.font.color.rgb = TEXT_MUTED
        p2.alignment = PP_ALIGN.CENTER

        tb = s9.shapes.add_textbox(x + Inches(0.2), Inches(2.75), Inches(3.33), Inches(3.9))
        tf = tb.text_frame
        tf.word_wrap = True
        for j, it in enumerate(items):
            p = tf.paragraphs[0] if j == 0 else tf.add_paragraph()
            p.text = f"✔ {it}"
            p.font.name = FONT_MAIN
            p.font.size = Pt(11)
            p.font.color.rgb = TEXT_DARK
            p.space_after = Pt(12)
            p.line_spacing = 1.25

    set_notes(s9, """PANDUAN PEMBICARA (SLIDE 9):
"Pada slide ini saya menunjukkan bukti konkret hasil koding yang telah dicapai di project Flutter:
Pertama, kode sudah dipisah antara model, halaman katalog, dan halaman pencarian suara. Data produknya saat ini masih data contoh dan akan dihubungkan ke backend pada tahap berikutnya.
Kedua, pada file main.dart, kami menerapkan inovasi penting: widget Semantics dengan properti excludeSemantics: true. Tanpa ini, TalkBack akan membaca potongan gambar dan teks secara acak. Dengan properti ini, TalkBack membaca satu kalimat deskripsi yang utuh dan alami.
Kami juga menambahkan variabel harga_baca agar nominal dibaca '150 ribu rupiah', bukan angka mentah.
Ketiga, modul pencarian suara di search_view.dart telah berhasil menangkap suara bahasa Indonesia dengan status tombol yang dinamis."
""")

    # =========================================================================
    # SLIDE 11: KENDALA YANG DIHADAPI & SOLUSI
    # =========================================================================
    s11 = prs.slides.add_slide(blank_layout)
    add_bg(s11, BG_LIGHT)
    add_header(s11, "Evaluasi Teknis", "Kendala yang Ditemukan & Solusi Pemecahannya")

    challenges = [
        ("KENDALA 1: PELAFALAN ANGKA DI TALKBACK",
         "TalkBack secara default membaca nominal harga '150000' sebagai deretan digit terpisah ('satu-lima-nol-nol-nol-nol') yang melelahkan bagi pendengaran tunanetra.",
         "SOLUSI KODING:",
         "Menambahkan atribut 'harga_baca' berisi harga dalam kalimat natural ('150 ribu rupiah') yang dipakai sebagai label Semantics. Berikutnya: fungsi konversi angka-ke-kata otomatis.",
         ORANGE_ACCENT, YELLOW_LIGHT),
        ("KENDALA 2: KEBISINGAN SAAT REKAM SUARA",
         "Pengguna tunanetra tidak melihat apakah mikrofon masih aktif mendengarkan atau sudah selesai, terutama bila berada di ruangan dengan noise.",
         "SOLUSI KODING:",
         "Sudah: locale 'id_ID' dan label suara tombol yang berubah sesuai status mic. Berikutnya: hasil pengenalan suara diumumkan otomatis lewat TalkBack.",
         BLUE_PRIMARY, BLUE_LIGHT),
        ("KENDALA 3: METODE EVALUASI RAMAH TUNANETRA",
         "Penyandang tunanetra tidak memungkinkan mengisi kuesioner form di layar HP karena justru menambah beban kognitif dan interaksi.",
         "SOLUSI RISET (WAWANCARA TERPANDU):",
         "Evaluasi dilakukan 100% lisan: observasi langsung saat mereka mencoba tugas di aplikasi, dilanjutkan wawancara feedback bebas dan pengisian skor SUS dipandu peneliti.",
         TEAL_ACCENT, TEAL_LIGHT),
    ]

    for i, (title, prob, sol_head, sol, col, bg_col) in enumerate(challenges):
        x = Inches(0.8) + i * Inches(4.0)
        card = s11.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, x, Inches(1.65), Inches(3.73), Inches(5.2))
        card.fill.solid()
        card.fill.fore_color.rgb = CARD_BG
        card.line.color.rgb = CARD_BORDER
        card.line.width = Pt(1.2)

        hb = s11.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, x + Inches(0.15), Inches(1.85), Inches(3.43), Inches(0.65))
        hb.fill.solid()
        hb.fill.fore_color.rgb = bg_col
        hb.line.fill.background()
        tf = hb.text_frame
        tf.word_wrap = True
        tf.vertical_anchor = MSO_ANCHOR.MIDDLE
        p = tf.paragraphs[0]
        p.text = title
        p.font.name = FONT_MAIN
        p.font.size = Pt(10.5)
        p.font.bold = True
        p.font.color.rgb = col
        p.alignment = PP_ALIGN.CENTER

        tb = s11.shapes.add_textbox(x + Inches(0.2), Inches(2.6), Inches(3.33), Inches(4.0))
        tf = tb.text_frame
        tf.word_wrap = True

        p = tf.paragraphs[0]
        p.text = "Masalah:"
        p.font.name = FONT_MAIN
        p.font.size = Pt(11)
        p.font.bold = True
        p.font.color.rgb = TEXT_DARK
        p.space_after = Pt(2)

        p = tf.add_paragraph()
        p.text = prob
        p.font.name = FONT_MAIN
        p.font.size = Pt(10.5)
        p.font.color.rgb = TEXT_MUTED
        p.space_after = Pt(14)
        p.line_spacing = 1.2

        p = tf.add_paragraph()
        p.text = sol_head
        p.font.name = FONT_MAIN
        p.font.size = Pt(11)
        p.font.bold = True
        p.font.color.rgb = GREEN_SUCCESS
        p.space_after = Pt(2)

        p = tf.add_paragraph()
        p.text = sol
        p.font.name = FONT_MAIN
        p.font.size = Pt(10.5)
        p.font.color.rgb = TEXT_DARK
        p.line_spacing = 1.2

    set_notes(s11, """PANDUAN PEMBICARA (SLIDE 10):
"Selama proses implementasi berjalan, ada 3 kendala penting yang saya temukan dan sudah diselesaikan solusinya:
1. Pelafalan harga di TalkBack: Ketika membaca angka Rp 150000, TalkBack mengejanya angka per angka. Saya mengatasinya dengan membuat field harga_baca agar terdengar natural seperti manusia berbicara.
2. Status mikrofon: label tombol mic sudah berubah sesuai status, jadi TalkBack memberi tahu apakah mic sedang mendengarkan. Konfirmasi suara otomatis atas hasil pengenalan akan saya tambahkan berikutnya.
3. Metode evaluasi ramah disabilitas: Responden tunanetra tidak akan diminta mengisi form sendiri di HP karena itu membebani mereka. Evaluasi dilakukan secara lisan lewat wawancara observasional langsung dan kuesioner terpandu di mana peneliti yang mencatat jawabannya."
""")

    # =========================================================================
    # SLIDE 12: RENCANA TAHAP SELANJUTNYA & PENUTUP
    # =========================================================================
    s12 = prs.slides.add_slide(blank_layout)
    add_bg(s12, NAVY_DARK)

    top_bar12 = s12.shapes.add_shape(MSO_SHAPE.RECTANGLE, 0, 0, Inches(13.333), Inches(0.12))
    top_bar12.fill.solid()
    top_bar12.fill.fore_color.rgb = TEAL_ACCENT
    top_bar12.line.fill.background()

    b12 = s12.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(1.0), Inches(0.6), Inches(3.5), Inches(0.4))
    b12.fill.solid()
    b12.fill.fore_color.rgb = NAVY_CARD
    b12.line.color.rgb = TEAL_ACCENT
    b12.line.width = Pt(1.5)
    tf12 = b12.text_frame
    tf12.vertical_anchor = MSO_ANCHOR.MIDDLE
    p = tf12.paragraphs[0]
    p.text = "MILESTONE BERIKUTNYA & PENUTUP"
    p.font.name = FONT_MAIN
    p.font.size = Pt(10.5)
    p.font.bold = True
    p.font.color.rgb = TEAL_ACCENT
    p.alignment = PP_ALIGN.CENTER

    tb12 = s12.shapes.add_textbox(Inches(1.0), Inches(1.15), Inches(11.3), Inches(0.7))
    tf_m12 = tb12.text_frame
    p = tf_m12.paragraphs[0]
    p.text = "Rencana Tindak Lanjut Menuju Sidang Akhir"
    p.font.name = FONT_MAIN
    p.font.size = Pt(24)
    p.font.bold = True
    p.font.color.rgb = WHITE

    card_next = s12.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(1.0), Inches(2.0), Inches(11.33), Inches(3.2))
    card_next.fill.solid()
    card_next.fill.fore_color.rgb = NAVY_CARD
    card_next.line.color.rgb = RGBColor(39, 65, 107)
    card_next.line.width = Pt(1)

    tb_steps = s12.shapes.add_textbox(Inches(1.3), Inches(2.2), Inches(10.7), Inches(2.8))
    tf_steps = tb_steps.text_frame
    tf_steps.word_wrap = True

    steps = [
        ("1. Melengkapi Fitur Pencarian Suara",
         "Menambahkan penyaringan produk berdasarkan kata kunci suara dan pengumuman hasil otomatis lewat TalkBack."),
        ("2. Membangun Backend & Database Sesuai ERD",
         "Mengganti data contoh dengan database, termasuk registrasi, login, dan fitur toko untuk pemilik warung tunanetra."),
        ("3. Integrasi Pembayaran Midtrans Sandbox & COD",
         "Menyelesaikan alur checkout dengan ringkasan tagihan yang dibacakan sebelum masuk ke halaman pembayaran."),
        ("4. Pengujian Bersama Responden Tunanetra & Penyusunan Laporan",
         "Blackbox testing, wawancara observasional, dan SUS yang dibacakan peneliti; dilanjutkan penyusunan Bab 4 dan 5."),
    ]

    for k, (s_title, s_desc) in enumerate(steps):
        p = tf_steps.paragraphs[0] if k == 0 else tf_steps.add_paragraph()
        r1 = p.add_run()
        r1.text = s_title + "\n"
        r1.font.name = FONT_MAIN
        r1.font.bold = True
        r1.font.size = Pt(11.5)
        r1.font.color.rgb = TEAL_ACCENT

        r2 = p.add_run()
        r2.text = s_desc + "\n"
        r2.font.name = FONT_MAIN
        r2.font.size = Pt(10.5)
        r2.font.color.rgb = RGBColor(203, 213, 225)
        p.space_after = Pt(6)

    foot_shape = s12.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(1.0), Inches(5.45), Inches(11.33), Inches(1.3))
    foot_shape.fill.solid()
    foot_shape.fill.fore_color.rgb = RGBColor(10, 22, 40)
    foot_shape.line.color.rgb = TEAL_ACCENT
    foot_shape.line.width = Pt(1)

    tf_foot = foot_shape.text_frame
    tf_foot.vertical_anchor = MSO_ANCHOR.MIDDLE
    p = tf_foot.paragraphs[0]
    p.text = "TERIMA KASIH ATAS PERHATIAN BAPAK/IBU DOSEN"
    p.font.name = FONT_MAIN
    p.font.size = Pt(14)
    p.font.bold = True
    p.font.color.rgb = WHITE
    p.alignment = PP_ALIGN.CENTER

    p2 = tf_foot.add_paragraph()
    p2.text = "Mohon saran, arahan, dan masukan konstruktif untuk kesempurnaan penelitian ini. Sesi Tanya Jawab (Q&A) dibuka."
    p2.font.name = FONT_MAIN
    p2.font.size = Pt(11)
    p2.font.color.rgb = RGBColor(148, 163, 184)
    p2.alignment = PP_ALIGN.CENTER

    set_notes(s12, """PANDUAN PEMBICARA (SLIDE 11):
"Sebagai penutup, ada empat hal yang akan saya kerjakan berikutnya:
Pertama, melengkapi fitur pencarian suara dengan penyaringan produk dan pengumuman hasil otomatis.
Kedua, membangun backend dan database sesuai ERD, sehingga aplikasi tidak lagi memakai data contoh.
Ketiga, integrasi pembayaran Midtrans Sandbox dan COD.
Keempat, pengujian langsung bersama teman-teman tunanetra melalui wawancara observasional dan SUS yang saya bacakan, lalu menyusun Bab 4 dan 5.

Demikian paparan Monev Tugas Akhir saya. Terima kasih kepada Bapak dan Ibu Dosen. Saya sangat mengharapkan masukan dan arahan agar WARDIS benar-benar bermanfaat bagi teman-teman tunanetra. Waktu saya kembalikan kepada Bapak/Ibu. Terima kasih."
""")

    output_path = r"D:\WARDIS\Laporan\Presentasi_Monev_WARDIS_Banyu_Revisi.pptx"
    prs.save(output_path)
    print(f"Presentation successfully saved at: {output_path}")

    main_path = r"D:\WARDIS\Laporan\Presentasi_Monev_WARDIS_Banyu.pptx"
    try:
        prs.save(main_path)
        print(f"Main presentation successfully overwritten at: {main_path}")
    except Exception as e:
        print(f"Catatan: File utama sedang dibuka di PowerPoint, hasil revisi tersimpan di: {output_path}")

if __name__ == "__main__":
    create_presentation()
