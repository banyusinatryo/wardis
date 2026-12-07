import '../utils/formatters.dart';

enum OrderStatus {
  menungguPembayaran('Menunggu Pembayaran'),
  diproses('Diproses'),
  dikirim('Dikirim'),
  selesai('Selesai');

  final String label;
  const OrderStatus(this.label);

  static OrderStatus fromLabel(String value) {
    final normalized = value.toLowerCase();
    for (final status in OrderStatus.values) {
      if (status.label.toLowerCase() == normalized || status.name.toLowerCase() == normalized) {
        return status;
      }
    }
    return OrderStatus.menungguPembayaran;
  }
}

class OrderDetailModel {
  final String id;
  final String orderId;
  final String productId;
  final String storeId;
  final String namaProduk;
  final String namaToko;
  final int jumlahBarang;
  final int hargaSatuan;

  const OrderDetailModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.storeId,
    required this.namaProduk,
    required this.namaToko,
    required this.jumlahBarang,
    required this.hargaSatuan,
  });

  int get subtotal => jumlahBarang * hargaSatuan;

  factory OrderDetailModel.fromJson(Map<String, dynamic> json) {
    return OrderDetailModel(
      id: (json['id'] ?? '').toString(),
      orderId: (json['order_id'] ?? json['orderId'] ?? '').toString(),
      productId: (json['product_id'] ?? json['productId'] ?? '').toString(),
      storeId: (json['store_id'] ?? json['storeId'] ?? 's1').toString(),
      namaProduk: (json['nama_produk'] ?? json['namaProduk'] ?? '').toString(),
      namaToko: (json['nama_toko'] ?? json['namaToko'] ?? 'Toko Wardis').toString(),
      jumlahBarang: int.tryParse((json['jumlah_barang'] ?? json['jumlah'] ?? 1).toString()) ?? 1,
      hargaSatuan: int.tryParse((json['harga_satuan'] ?? json['hargaSatuan'] ?? 0).toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'store_id': storeId,
      'nama_produk': namaProduk,
      'nama_toko': namaToko,
      'jumlah_barang': jumlahBarang,
      'harga_satuan': hargaSatuan,
    };
  }
}

class OrderModel {
  final String id;
  final String userId;
  final String namaPembeli;
  final String kotaPembeli;
  final String alamatPengiriman;
  final List<OrderDetailModel> items;
  final int totalHarga;
  final OrderStatus statusPesanan;
  final String metodePembayaran;
  final String resi;
  final DateTime tanggal;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.namaPembeli,
    required this.kotaPembeli,
    required this.alamatPengiriman,
    required this.items,
    required this.totalHarga,
    required this.statusPesanan,
    required this.metodePembayaran,
    this.resi = '-',
    required this.tanggal,
  });

  String get formattedTotal => formatRupiah(totalHarga);
  String get totalBaca => formatHargaBaca(totalHarga);

  String get formattedTanggal {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final hh = tanggal.hour.toString().padLeft(2, '0');
    final mm = tanggal.minute.toString().padLeft(2, '0');
    return '${tanggal.day} ${months[tanggal.month - 1]} ${tanggal.year}, $hh:$mm';
  }

  String get primaryStoreName => items.isNotEmpty ? items.first.namaToko : 'Toko Wardis';

  String get summaryProductName {
    if (items.isEmpty) return '-';
    if (items.length == 1) return items.first.namaProduk;
    return '${items.first.namaProduk} (+${items.length - 1} lainnya)';
  }

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.jumlahBarang);

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>?) ?? [];
    return OrderModel(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? json['userId'] ?? '').toString(),
      namaPembeli: (json['nama_pembeli'] ?? json['namaPembeli'] ?? 'Pembeli').toString(),
      kotaPembeli: (json['kota_pembeli'] ?? json['kotaPembeli'] ?? 'Indonesia').toString(),
      alamatPengiriman: (json['alamat_pengiriman'] ?? json['alamatPengiriman'] ?? '').toString(),
      items: rawItems.map((e) => OrderDetailModel.fromJson(e as Map<String, dynamic>)).toList(),
      totalHarga: int.tryParse((json['total_harga'] ?? json['totalHarga'] ?? 0).toString()) ?? 0,
      statusPesanan: OrderStatus.fromLabel((json['status_pesanan'] ?? json['statusPesanan'] ?? '').toString()),
      metodePembayaran: (json['metode_pembayaran'] ?? json['metodePembayaran'] ?? '').toString(),
      resi: (json['resi'] ?? json['nomor_resi'] ?? json['nomorResi'] ?? '-').toString(),
      tanggal: DateTime.tryParse((json['tanggal'] ?? '').toString()) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'alamat_pengiriman': alamatPengiriman,
      'total_harga': totalHarga,
      'status_pesanan': statusPesanan.label,
      'metode_pembayaran': metodePembayaran,
      'resi': resi,
      'tanggal': tanggal.toIso8601String(),
      'items': items.map((e) => e.toJson()).toList(),
    };
  }

  OrderModel copyWith({
    OrderStatus? statusPesanan,
    String? resi,
  }) {
    return OrderModel(
      id: id,
      userId: userId,
      namaPembeli: namaPembeli,
      kotaPembeli: kotaPembeli,
      alamatPengiriman: alamatPengiriman,
      items: items,
      totalHarga: totalHarga,
      statusPesanan: statusPesanan ?? this.statusPesanan,
      metodePembayaran: metodePembayaran,
      resi: resi ?? this.resi,
      tanggal: tanggal,
    );
  }
}

final List<OrderModel> dummyOrders = [
  OrderModel(
    id: 'ORD-20261121-001',
    userId: 'u1',
    namaPembeli: 'Budi Santoso',
    kotaPembeli: 'Bandung',
    alamatPengiriman: 'Jl. Merdeka No. 45, Kec. Sumur Bandung, Kota Bandung',
    items: const [
      OrderDetailModel(
        id: 'od1',
        orderId: 'ORD-20261121-001',
        productId: 'p1',
        storeId: 's1',
        namaProduk: 'Sepatu Kets Putih',
        namaToko: 'Karya Netra Mandiri',
        jumlahBarang: 1,
        hargaSatuan: 150000,
      ),
    ],
    totalHarga: 165000,
    statusPesanan: OrderStatus.dikirim,
    metodePembayaran: 'Virtual Account BCA (Midtrans)',
    resi: 'JNE-8829103821',
    tanggal: DateTime(2026, 11, 21, 10, 15),
  ),
  OrderModel(
    id: 'ORD-20261120-004',
    userId: 'u1',
    namaPembeli: 'Ani Wijaya',
    kotaPembeli: 'Jakarta Timur',
    alamatPengiriman: 'Jl. Pemuda No. 12, Rawamangun, Jakarta Timur',
    items: const [
      OrderDetailModel(
        id: 'od2',
        orderId: 'ORD-20261120-004',
        productId: 'p3',
        storeId: 's1',
        namaProduk: 'Tas Ransel Kanvas',
        namaToko: 'Karya Netra Mandiri',
        jumlahBarang: 2,
        hargaSatuan: 120000,
      ),
    ],
    totalHarga: 255000,
    statusPesanan: OrderStatus.diproses,
    metodePembayaran: 'Bayar di Tempat (COD)',
    tanggal: DateTime(2026, 11, 20, 14, 40),
  ),
  OrderModel(
    id: 'ORD-20261118-012',
    userId: 'u1',
    namaPembeli: 'Rudi Hartono',
    kotaPembeli: 'Surabaya',
    alamatPengiriman: 'Jl. Darmo No. 88, Surabaya',
    items: const [
      OrderDetailModel(
        id: 'od3',
        orderId: 'ORD-20261118-012',
        productId: 'p5',
        storeId: 's5',
        namaProduk: 'Kue Kering Nastar Nanas',
        namaToko: 'Dapur Netra Manis',
        jumlahBarang: 2,
        hargaSatuan: 65000,
      ),
    ],
    totalHarga: 145000,
    statusPesanan: OrderStatus.selesai,
    metodePembayaran: 'GoPay / QRIS (Midtrans)',
    resi: 'SICEPAT-00419281',
    tanggal: DateTime(2026, 11, 18, 9, 5),
  ),
  OrderModel(
    id: 'ORD-20261121-009',
    userId: 'u3',
    namaPembeli: 'Dina Putri',
    kotaPembeli: 'Bekasi',
    alamatPengiriman: 'Jl. Ahmad Yani No. 7, Bekasi Selatan',
    items: const [
      OrderDetailModel(
        id: 'od4',
        orderId: 'ORD-20261121-009',
        productId: 'p1',
        storeId: 's1',
        namaProduk: 'Sepatu Kets Putih',
        namaToko: 'Karya Netra Mandiri',
        jumlahBarang: 1,
        hargaSatuan: 150000,
      ),
    ],
    totalHarga: 165000,
    statusPesanan: OrderStatus.menungguPembayaran,
    metodePembayaran: 'Virtual Account BCA (Midtrans)',
    tanggal: DateTime(2026, 11, 21, 18, 20),
  ),
];
