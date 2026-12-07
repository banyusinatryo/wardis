class StoreModel {
  final String id;
  final String userId;
  final String namaToko;
  final String alamatToko;
  final String jenisDisabilitas;
  final String kota;
  final String deskripsiToko;
  final String? fotoToko;
  final bool isVerified;

  const StoreModel({
    required this.id,
    required this.userId,
    required this.namaToko,
    required this.alamatToko,
    required this.jenisDisabilitas,
    required this.kota,
    this.deskripsiToko = '',
    this.fotoToko,
    this.isVerified = true,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    return StoreModel(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? json['userId'] ?? '').toString(),
      namaToko: (json['nama_toko'] ?? json['namaToko'] ?? '').toString(),
      alamatToko: (json['alamat_toko'] ?? json['alamatToko'] ?? '').toString(),
      jenisDisabilitas: (json['jenis_disabilitas'] ?? json['jenisDisabilitas'] ?? 'Pengrajin Disabilitas').toString(),
      kota: (json['kota'] ?? 'Indonesia').toString(),
      deskripsiToko: (json['deskripsi_toko'] ?? json['deskripsiToko'] ?? '').toString(),
      fotoToko: (json['foto_toko'] ?? json['fotoToko'])?.toString(),
      isVerified: json['is_verified'] == true || json['is_verified'] == 1 || json['isVerified'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'nama_toko': namaToko,
      'alamat_toko': alamatToko,
      'jenis_disabilitas': jenisDisabilitas,
      'kota': kota,
      'deskripsi_toko': deskripsiToko,
      'foto_toko': fotoToko,
      'is_verified': isVerified,
    };
  }

  StoreModel copyWith({
    String? id,
    String? userId,
    String? namaToko,
    String? alamatToko,
    String? jenisDisabilitas,
    String? kota,
    String? deskripsiToko,
    String? fotoToko,
    bool clearFotoToko = false,
    bool? isVerified,
  }) {
    return StoreModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      namaToko: namaToko ?? this.namaToko,
      alamatToko: alamatToko ?? this.alamatToko,
      jenisDisabilitas: jenisDisabilitas ?? this.jenisDisabilitas,
      kota: kota ?? this.kota,
      deskripsiToko: deskripsiToko ?? this.deskripsiToko,
      fotoToko: clearFotoToko ? null : (fotoToko ?? this.fotoToko),
      isVerified: isVerified ?? this.isVerified,
    );
  }
}

const StoreModel defaultSellerStore = StoreModel(
  id: 's1',
  userId: 'u2',
  namaToko: 'Karya Netra Mandiri',
  alamatToko: 'Jl. Cicendo No. 18, Kel. Pasirkaliki, Kec. Cicendo, Kota Bandung, 40171',
  jenisDisabilitas: 'Pengrajin Tunanetra (Komunitas Netra Jabar)',
  kota: 'Bandung',
  isVerified: true,
);
