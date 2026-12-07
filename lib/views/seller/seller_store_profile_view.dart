import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/store_photo_picker.dart';

class SellerStoreProfileView extends StatefulWidget {
  final UserModel seller;

  const SellerStoreProfileView({
    super.key,
    required this.seller,
  });

  @override
  State<SellerStoreProfileView> createState() => _SellerStoreProfileViewState();
}

class _SellerStoreProfileViewState extends State<SellerStoreProfileView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaTokoController;
  late final TextEditingController _alamatTokoController;
  late final TextEditingController _komunitasController;
  late final TextEditingController _kotaController;
  late final TextEditingController _deskripsiController;
  String? _fotoToko;

  late stt.SpeechToText _speech;
  String? _listeningField;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    final store = context.read<AuthProvider>().sellerStore;
    _namaTokoController = TextEditingController(text: store.namaToko);
    _alamatTokoController = TextEditingController(text: store.alamatToko);
    _komunitasController = TextEditingController(text: store.jenisDisabilitas);
    _kotaController = TextEditingController(text: store.kota);
    _deskripsiController = TextEditingController(text: store.deskripsiToko);
    _fotoToko = store.fotoToko;
  }

  @override
  void dispose() {
    _speech.stop();
    _namaTokoController.dispose();
    _alamatTokoController.dispose();
    _komunitasController.dispose();
    _kotaController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _toggleDictation(String field, TextEditingController controller) async {
    if (_listeningField == field) {
      await _speech.stop();
      if (mounted) setState(() => _listeningField = null);
      return;
    }

    if (_listeningField != null) {
      await _speech.stop();
    }

    bool available = await _speech.initialize(
      onStatus: (val) {
        if (val == 'done' || val == 'notListening') {
          if (mounted) setState(() => _listeningField = null);
        }
      },
      onError: (_) {
        if (mounted) setState(() => _listeningField = null);
      },
    );

    if (available) {
      if (mounted) setState(() => _listeningField = field);
      _speech.listen(
        localeId: 'id_ID',
        onResult: (val) {
          if (!mounted) return;
          setState(() {
            controller.text = val.recognizedWords;
          });
        },
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mikrofon tidak tersedia atau izin ditolak.')),
      );
    }
  }

  Future<void> _saveStoreProfile() async {
    if (!_formKey.currentState!.validate()) return;

    await context.read<AuthProvider>().updateStoreProfileAsync(
          namaToko: _namaTokoController.text,
          jenisDisabilitas: _komunitasController.text,
          alamatToko: _alamatTokoController.text,
          kota: _kotaController.text,
          deskripsiToko: _deskripsiController.text,
          fotoToko: _fotoToko,
          clearFotoToko: _fotoToko == null,
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Profil toko "${_namaTokoController.text.trim()}" berhasil disimpan!'),
        backgroundColor: const Color(0xFF047857),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AuthProvider>().sellerStore;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Semantics(
          label: 'Halaman Kelola Profil Toko Anda',
          child: const Text('Kelola Profil Toko', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                label: store.isVerified
                    ? 'Status toko milik ${widget.seller.nama}: Toko Terverifikasi.'
                    : 'Status toko milik ${widget.seller.nama}: Menunggu verifikasi Admin.',
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: store.isVerified ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: store.isVerified ? const Color(0xFFA7F3D0) : const Color(0xFFFDE68A),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        store.isVerified ? Icons.verified_rounded : Icons.hourglass_top_rounded,
                        color: store.isVerified ? const Color(0xFF047857) : const Color(0xFFB45309),
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              store.isVerified ? 'Toko Terverifikasi Admin' : 'Menunggu Verifikasi Admin',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: store.isVerified ? const Color(0xFF065F46) : const Color(0xFF92400E),
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Pemilik: ${widget.seller.nama} (${widget.seller.noHp})',
                              style: TextStyle(
                                fontSize: 12,
                                color: store.isVerified ? const Color(0xFF047857) : const Color(0xFFB45309),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informasi Utama Toko',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 16),
                    StorePhotoPickerField(
                      fotoToko: _fotoToko,
                      onPhotoChanged: (nextFoto) => setState(() => _fotoToko = nextFoto),
                    ),
                    const SizedBox(height: 16),
                    _buildVoiceField(
                      fieldKey: 'nama_toko',
                      controller: _namaTokoController,
                      label: 'Nama Toko',
                      hint: 'Contoh: Karya Netra Mandiri',
                      semanticsHint: 'Kolom nama toko Anda. Ketuk tombol mikrofon di samping untuk mendikte.',
                      validator: (val) => val == null || val.trim().isEmpty ? 'Nama toko wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),
                    Semantics(
                      label: 'Kolom keterangan komunitas atau jenis disabilitas penjual.',
                      child: TextFormField(
                        controller: _komunitasController,
                        decoration: InputDecoration(
                          labelText: 'Komunitas / Jenis Disabilitas',
                          prefixIcon: const Icon(Icons.groups_outlined, color: Color(0xFF64748B)),
                          filled: true,
                          fillColor: const Color(0xFFF4F7FA),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Semantics(
                      label: 'Kolom kota atau kabupaten lokasi toko.',
                      child: TextFormField(
                        controller: _kotaController,
                        decoration: InputDecoration(
                          labelText: 'Kota / Kabupaten',
                          prefixIcon: const Icon(Icons.location_city_outlined, color: Color(0xFF64748B)),
                          filled: true,
                          fillColor: const Color(0xFFF4F7FA),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Kota toko wajib diisi' : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildVoiceField(
                      fieldKey: 'alamat_toko',
                      controller: _alamatTokoController,
                      label: 'Alamat Fisik / Pengiriman Toko',
                      hint: 'Masukkan alamat lengkap toko untuk penjemputan kurir...',
                      maxLines: 3,
                      semanticsHint: 'Kolom alamat toko. Ketuk mikrofon di samping untuk mengucapkan alamat lengkap.',
                      validator: (val) => val == null || val.trim().isEmpty ? 'Alamat toko wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildVoiceField(
                      fieldKey: 'deskripsi_toko',
                      controller: _deskripsiController,
                      label: 'Deskripsi Singkat Toko',
                      hint: 'Ceritakan produk unggulan atau keahlian toko Anda...',
                      maxLines: 3,
                      semanticsHint: 'Kolom deskripsi toko. Ketuk mikrofon untuk mengucapkan cerita usaha Anda.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Semantics(
                label: 'Tombol simpan perubahan profil toko.',
                button: true,
                child: ElevatedButton.icon(
                  onPressed: _saveStoreProfile,
                  icon: const Icon(Icons.save_rounded, size: 22),
                  label: const Text('Simpan Profil Toko'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceField({
    required String fieldKey,
    required TextEditingController controller,
    required String label,
    required String hint,
    required String semanticsHint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    final isListening = _listeningField == fieldKey;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Semantics(
            label: semanticsHint,
            child: TextFormField(
              controller: controller,
              maxLines: maxLines,
              validator: validator,
              decoration: InputDecoration(
                labelText: label,
                hintText: hint,
                filled: true,
                fillColor: const Color(0xFFF4F7FA),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Semantics(
          label: isListening
              ? 'Sedang mendengarkan suara untuk $label. Ketuk untuk berhenti.'
              : 'Tombol mikrofon untuk mengisi $label lewat suara.',
          button: true,
          child: InkWell(
            onTap: () => _toggleDictation(fieldKey, controller),
            borderRadius: BorderRadius.circular(14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: isListening ? const Color(0xFFB91C1C) : const Color(0xFF0F766E),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                isListening ? Icons.mic : Icons.mic_none_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
