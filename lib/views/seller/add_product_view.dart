import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';

class AddProductView extends StatefulWidget {
  const AddProductView({super.key});

  @override
  State<AddProductView> createState() => _AddProductViewState();
}

class _AddProductViewState extends State<AddProductView> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  final _deskripsiController = TextEditingController();

  late stt.SpeechToText _speech;
  String? _listeningField; // 'nama', 'harga', atau 'deskripsi'
  String _selectedCategory = 'Kerajinan & Tas';
  int _stok = 10;
  bool _isSubmitting = false;

  final List<String> _categories = [
    'Pakaian & Sepatu',
    'Kerajinan & Tas',
    'Alat Bantu',
    'Kuliner UMKM',
  ];

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  @override
  void dispose() {
    _speech.stop();
    _namaController.dispose();
    _hargaController.dispose();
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
            if (field == 'harga') {
              // Ambil angka saja bila diucapkan angka
              final digitsOnly = val.recognizedWords.replaceAll(RegExp(r'[^0-9]'), '');
              controller.text = digitsOnly.isNotEmpty ? digitsOnly : val.recognizedWords;
            } else {
              controller.text = val.recognizedWords;
            }
          });
        },
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mikrofon tidak tersedia atau izin ditolak.')),
      );
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) return;

    final parsedPrice = int.tryParse(_hargaController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    if (parsedPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan angka harga yang valid (lebih dari 0).')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final auth = context.read<AuthProvider>();
    final productProvider = context.read<ProductProvider>();
    final ok = await productProvider.addProductAsync(
      nama: _namaController.text,
      harga: parsedPrice,
      deskripsi: _deskripsiController.text,
      stok: _stok,
      kategori: _selectedCategory,
      store: auth.sellerStore,
      token: auth.token,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Produk "${_namaController.text.trim()}" berhasil ditayangkan ke Katalog!'),
          backgroundColor: const Color(0xFF047857),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(productProvider.errorMessage ?? 'Gagal menyimpan produk ke server.'),
          backgroundColor: Colors.red[700],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Semantics(
          label: 'Halaman Tambah Produk Baru dengan Dikte Suara',
          child: const Text('Tambah Produk (Suara)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Info Panduan Suara
              Semantics(
                label: 'Tips untuk penjual tunanetra: ketuk ikon mikrofon di kanan setiap kolom untuk mengisi data produk lewat suara.',
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDFA),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFCCFBF1)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.mic_rounded, color: Color(0xFF0F766E), size: 24),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Ketuk ikon mikrofon di samping kolom mana saja untuk mendiktekan data produk tanpa mengetik.',
                          style: TextStyle(fontSize: 13, color: Color(0xFF0F766E), height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Container Form Utama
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
                    // 1. Nama Produk + Mic
                    _buildVoiceTextField(
                      fieldKey: 'nama',
                      controller: _namaController,
                      label: 'Nama Produk',
                      hint: 'Contoh: Tas Rajut Tunanetra',
                      semanticsHint: 'Kolom nama produk. Ketuk tombol mikrofon di samping untuk mendiktekan nama barang.',
                      validator: (val) => val == null || val.trim().isEmpty ? 'Nama produk wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),

                    // 2. Harga Produk + Mic
                    _buildVoiceTextField(
                      fieldKey: 'harga',
                      controller: _hargaController,
                      label: 'Harga Satuan (Rp)',
                      hint: 'Contoh: 120000',
                      keyboardType: TextInputType.number,
                      semanticsHint: 'Kolom harga barang dalam rupiah. Ketuk mikrofon untuk mengucapkan nominal harga.',
                      validator: (val) => val == null || val.trim().isEmpty ? 'Harga wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),

                    // 3. Kategori
                    const Text(
                      'Kategori Produk',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _categories.map((cat) {
                        final isSelected = _selectedCategory == cat;
                        return ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          selectedColor: const Color(0xFF0F766E),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : const Color(0xFF475569),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          onSelected: (_) => setState(() => _selectedCategory = cat),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),

                    // 4. Jumlah Stok
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Stok Tersedia',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        Row(
                          children: [
                            Semantics(
                              label: 'Kurangi stok produk. Saat ini $_stok.',
                              button: true,
                              child: IconButton.filledTonal(
                                onPressed: _stok > 1 ? () => setState(() => _stok--) : null,
                                icon: const Icon(Icons.remove),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text('$_stok', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                            ),
                            Semantics(
                              label: 'Tambah stok produk. Saat ini $_stok.',
                              button: true,
                              child: IconButton.filledTonal(
                                onPressed: () => setState(() => _stok++),
                                icon: const Icon(Icons.add),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 5. Deskripsi Produk + Mic
                    _buildVoiceTextField(
                      fieldKey: 'deskripsi',
                      controller: _deskripsiController,
                      label: 'Deskripsi Produk',
                      hint: 'Jelaskan bahan, ukuran, dan keunggulan produk...',
                      maxLines: 3,
                      semanticsHint: 'Kolom deskripsi barang. Ketuk mikrofon untuk mendiktekan penjelasan produk.',
                      validator: (val) => val == null || val.trim().isEmpty ? 'Deskripsi wajib diisi' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Tombol Simpan
              Semantics(
                label: 'Tombol simpan dan tayangkan produk ke katalog Wardis. Ketuk dua kali untuk menyimpan.',
                button: true,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _saveProduct,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.check_circle_outline_rounded, size: 22),
                  label: Text(_isSubmitting ? 'Menyimpan...' : 'Simpan & Tayangkan Produk'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF047857),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(56),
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

  Widget _buildVoiceTextField({
    required String fieldKey,
    required TextEditingController controller,
    required String label,
    required String hint,
    required String semanticsHint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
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
              keyboardType: keyboardType,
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
