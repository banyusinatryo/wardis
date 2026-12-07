import '../utils/formatters.dart';

class Product {
  final String id;
  final String storeId;
  final String nama;
  final int harga;
  final String hargaBaca;
  final String deskripsi;
  final int stok;
  final String namaToko;
  final String jenisDisabilitasToko;
  final String kotaToko;
  final String kategori;
  final double rating;
  final int terjual;
  final String? imageUrl;

  const Product({
    required this.id,
    this.storeId = 's1',
    required this.nama,
    required this.harga,
    required this.hargaBaca,
    required this.deskripsi,
    this.stok = 12,
    required this.namaToko,
    required this.jenisDisabilitasToko,
    required this.kotaToko,
    this.kategori = 'Umum',
    this.rating = 4.9,
    this.terjual = 24,
    this.imageUrl,
  });

  String get formattedPrice => formatRupiah(harga);

  factory Product.fromJson(Map<String, dynamic> json) {
    final parsedHarga = int.tryParse((json['harga'] ?? 0).toString()) ?? 0;
    return Product(
      id: (json['id'] ?? '').toString(),
      storeId: (json['store_id'] ?? json['storeId'] ?? 's1').toString(),
      nama: (json['nama_produk'] ?? json['nama'] ?? '').toString(),
      harga: parsedHarga,
      hargaBaca: (json['harga_baca'] ?? json['hargaBaca'] ?? formatHargaBaca(parsedHarga)).toString(),
      deskripsi: (json['deskripsi'] ?? '').toString(),
      stok: int.tryParse((json['stok'] ?? 10).toString()) ?? 10,
      namaToko: (json['nama_toko'] ?? json['namaToko'] ?? json['storeName'] ?? 'Toko Disabilitas').toString(),
      jenisDisabilitasToko: (json['jenis_disabilitas'] ?? json['jenisDisabilitasToko'] ?? json['storeDisability'] ?? 'Sahabat Disabilitas').toString(),
      kotaToko: (json['kota'] ?? json['kotaToko'] ?? json['storeCity'] ?? 'Indonesia').toString(),
      kategori: (json['kategori'] ?? 'Umum').toString(),
      rating: double.tryParse((json['rating'] ?? 4.9).toString()) ?? 4.9,
      terjual: int.tryParse((json['terjual'] ?? 0).toString()) ?? 0,
      imageUrl: (json['image_url'] ?? json['imageUrl'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_id': storeId,
      'nama_produk': nama,
      'harga': harga,
      'harga_baca': hargaBaca,
      'deskripsi': deskripsi,
      'stok': stok,
      'kategori': kategori,
      'image_url': imageUrl,
    };
  }

  Product copyWith({
    String? id,
    String? storeId,
    String? nama,
    int? harga,
    String? hargaBaca,
    String? deskripsi,
    int? stok,
    String? namaToko,
    String? jenisDisabilitasToko,
    String? kotaToko,
    String? kategori,
    double? rating,
    int? terjual,
    String? imageUrl,
  }) {
    final nextHarga = harga ?? this.harga;
    return Product(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      nama: nama ?? this.nama,
      harga: nextHarga,
      hargaBaca: hargaBaca ?? (harga != null ? formatHargaBaca(nextHarga) : this.hargaBaca),
      deskripsi: deskripsi ?? this.deskripsi,
      stok: stok ?? this.stok,
      namaToko: namaToko ?? this.namaToko,
      jenisDisabilitasToko: jenisDisabilitasToko ?? this.jenisDisabilitasToko,
      kotaToko: kotaToko ?? this.kotaToko,
      kategori: kategori ?? this.kategori,
      rating: rating ?? this.rating,
      terjual: terjual ?? this.terjual,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

const List<Product> dummyProducts = [
  Product(
    id: 'p1',
    storeId: 's1',
    nama: 'Sepatu Kets Putih',
    harga: 150000,
    hargaBaca: '150 ribu rupiah',
    deskripsi: 'Sepatu kets ringan buatan tangan, sol empuk cocok untuk mobilitas harian.',
    stok: 15,
    namaToko: 'Karya Netra Mandiri',
    jenisDisabilitasToko: 'Pengrajin Tunanetra',
    kotaToko: 'Bandung',
    kategori: 'Pakaian & Sepatu',
    rating: 4.9,
    terjual: 56,
  ),
  Product(
    id: 'p2',
    storeId: 's2',
    nama: 'Kemeja Flanel Kotak',
    harga: 85000,
    hargaBaca: '85 ribu rupiah',
    deskripsi: 'Kemeja lengan panjang bahan katun halus jahitan rapi kualitas UMKM inklusif.',
    stok: 20,
    namaToko: 'Konveksi Berkah Inklusi',
    jenisDisabilitasToko: 'Komunitas Tunanetra & Daksa',
    kotaToko: 'Solo',
    kategori: 'Pakaian & Sepatu',
    rating: 4.8,
    terjual: 88,
  ),
  Product(
    id: 'p3',
    storeId: 's1',
    nama: 'Tas Ransel Kanvas',
    harga: 120000,
    hargaBaca: '120 ribu rupiah',
    deskripsi: 'Tas punggung kanvas tebal dengan pengingat tekstur peraba untuk kompartemen.',
    stok: 8,
    namaToko: 'Karya Netra Mandiri',
    jenisDisabilitasToko: 'Pengrajin Tunanetra',
    kotaToko: 'Bandung',
    kategori: 'Kerajinan & Tas',
    rating: 5.0,
    terjual: 34,
  ),
  Product(
    id: 'p4',
    storeId: 's4',
    nama: 'Tongkat Tunanetra Lipat Reflektif',
    harga: 95000,
    hargaBaca: '95 ribu rupiah',
    deskripsi: 'Tongkat pandu mobilitas lipat 4 bagian bahan aluminium ringan dengan stiker reflektif malam.',
    stok: 25,
    namaToko: 'Toko Alat Bantu Mandiri',
    jenisDisabilitasToko: 'Koperasi Tunanetra Mandiri',
    kotaToko: 'Jakarta Selatan',
    kategori: 'Alat Bantu',
    rating: 4.9,
    terjual: 142,
  ),
  Product(
    id: 'p5',
    storeId: 's5',
    nama: 'Kue Kering Nastar Nanas',
    harga: 65000,
    hargaBaca: '65 ribu rupiah',
    deskripsi: 'Kue nastar mentega wijsman dengan selai nanas asli buatan dapur tuna netra.',
    stok: 12,
    namaToko: 'Dapur Netra Manis',
    jenisDisabilitasToko: 'Katering Teman Tunanetra',
    kotaToko: 'Surabaya',
    kategori: 'Kuliner UMKM',
    rating: 5.0,
    terjual: 95,
  ),
];
