import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Menampilkan foto profil toko dari Data URI Base64, URL jaringan, atau ikon default.
class StoreAvatar extends StatelessWidget {
  final String? fotoToko;
  final double size;
  final double borderRadius;
  final Color? fallbackBgColor;
  final Color? fallbackIconColor;

  const StoreAvatar({
    super.key,
    required this.fotoToko,
    this.size = 58,
    this.borderRadius = 16,
    this.fallbackBgColor,
    this.fallbackIconColor,
  });

  Uint8List? _decodeBase64Image(String value) {
    try {
      final commaIndex = value.indexOf(',');
      final rawBase64 = commaIndex != -1 ? value.substring(commaIndex + 1) : value;
      return base64Decode(rawBase64);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = fallbackBgColor ?? Colors.white.withValues(alpha: 0.15);
    final iconColor = fallbackIconColor ?? Colors.white;

    Widget fallback() => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Icon(Icons.store_rounded, color: iconColor, size: size * 0.52),
        );

    final foto = fotoToko?.trim();
    if (foto == null || foto.isEmpty) {
      return fallback();
    }

    if (foto.startsWith('data:image')) {
      final bytes = _decodeBase64Image(foto);
      if (bytes == null) return fallback();
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.memory(
          bytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback(),
        ),
      );
    }

    if (foto.startsWith('http://') || foto.startsWith('https://')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.network(
          foto,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback(),
        ),
      );
    }

    return fallback();
  }
}

/// Widget pemilih foto profil toko (galeri via image_picker + opsi hapus).
class StorePhotoPickerField extends StatelessWidget {
  final String? fotoToko;
  final ValueChanged<String?> onPhotoChanged;

  const StorePhotoPickerField({
    super.key,
    required this.fotoToko,
    required this.onPhotoChanged,
  });

  Future<void> _pickFromGallery(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      final ext = picked.name.toLowerCase().endsWith('.png') ? 'png' : 'jpeg';
      final dataUri = 'data:image/$ext;base64,${base64Encode(bytes)}';
      onPhotoChanged(dataUri);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuka galeri foto: $e'),
          backgroundColor: Colors.red[700],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = fotoToko != null && fotoToko!.trim().isNotEmpty;

    return Semantics(
      label: hasPhoto
          ? 'Foto profil toko sudah dipilih. Ketuk tombol Ubah Foto untuk mengganti.'
          : 'Foto profil toko belum dipilih. Ketuk tombol Pilih Foto untuk mengunggah logo atau foto toko.',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F7FA),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            StoreAvatar(
              fotoToko: fotoToko,
              size: 68,
              borderRadius: 16,
              fallbackBgColor: const Color(0xFFCCFBF1),
              fallbackIconColor: const Color(0xFF0F766E),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Foto / Logo Profil Toko',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    hasPhoto
                        ? 'Foto siap ditampilkan ke pembeli & admin.'
                        : 'Opsional. Unggah foto produk atau logo usaha Anda.',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _pickFromGallery(context),
                        icon: const Icon(Icons.photo_library_outlined, size: 16),
                        label: Text(hasPhoto ? 'Ganti Foto' : 'Pilih Foto'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF0F766E),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          minimumSize: const Size(0, 38),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (hasPhoto)
                        TextButton.icon(
                          onPressed: () => onPhotoChanged(null),
                          icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                          label: const Text('Hapus', style: TextStyle(color: Colors.red, fontSize: 12)),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            minimumSize: const Size(0, 38),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
