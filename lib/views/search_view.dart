import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> with SingleTickerProviderStateMixin {
  static const String _defaultPrompt = "Tekan tombol mikrofon di bawah dan katakan nama produk yang ingin Anda cari...";

  late stt.SpeechToText _speech;
  final TextEditingController _textController = TextEditingController();
  bool _isListening = false;
  String _searchQuery = _defaultPrompt;

  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    _textController.dispose();
    _speech.stop();
    super.dispose();
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) {
          debugPrint('onStatus: $val');
          if (val == 'done' || val == 'notListening') {
            if (mounted) {
              setState(() => _isListening = false);
              _animController.stop();
            }
          }
        },
        onError: (val) {
          debugPrint('onError: $val');
          if (mounted) {
            setState(() => _isListening = false);
            _animController.stop();
          }
        },
      );
      if (available) {
        setState(() => _isListening = true);
        _animController.repeat(reverse: true);
        _speech.listen(
          localeId: 'id_ID',
          onResult: (val) {
            if (mounted) {
              setState(() {
                _searchQuery = val.recognizedWords;
                _textController.text = val.recognizedWords;
              });
            }
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _animController.stop();
      _speech.stop();
    }
  }

  bool get _hasRecognizedWords =>
      _searchQuery.isNotEmpty && _searchQuery != _defaultPrompt;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Semantics(
          label: 'Halaman Pencarian Produk dengan Teks atau Suara Wardis',
          child: const Text(
            'Cari Produk',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Kolom Pencarian Teks Manual (Sesuai Use Case Bab 3: Teks atau Suara)
              Semantics(
                label: 'Kolom ketik kata kunci pencarian produk secara manual.',
                child: TextField(
                  controller: _textController,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.trim().isEmpty ? _defaultPrompt : value;
                    });
                  },
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) {
                      Navigator.pop(context, value.trim());
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'Ketik nama produk atau toko...',
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF64748B)),
                    suffixIcon: _textController.text.isNotEmpty
                        ? Semantics(
                            label: 'Hapus teks pencarian',
                            button: true,
                            child: IconButton(
                              icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                              onPressed: () {
                                _textController.clear();
                                setState(() {
                                  _searchQuery = _defaultPrompt;
                                });
                              },
                            ),
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Bagian Tengah: Card Hasil Suara / Teks
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                      // Status Badge
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: _isListening
                              ? const Color(0xFFFEE2E2)
                              : const Color(0xFFF0FDFA),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: _isListening ? Colors.red : const Color(0xFF4338CA),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _isListening ? 'Mendengarkan suara Anda...' : 'Siap Mendengarkan',
                              style: TextStyle(
                                color: _isListening ? const Color(0xFF991B1B) : const Color(0xFF115E59),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Kotak Hasil Suara
                      Semantics(
                        label: 'Hasil tangkapan suara: $_searchQuery',
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _hasRecognizedWords
                                  ? const Color(0xFF4338CA)
                                  : const Color(0xFFE2E8F0),
                              width: _hasRecognizedWords ? 2 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.format_quote_rounded,
                                size: 36,
                                color: _hasRecognizedWords
                                    ? const Color(0xFF4338CA)
                                    : const Color(0xFFCBD5E1),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _searchQuery,
                                style: TextStyle(
                                  fontSize: _hasRecognizedWords ? 22 : 16,
                                  fontWeight: _hasRecognizedWords ? FontWeight.w800 : FontWeight.w500,
                                  color: _hasRecognizedWords ? const Color(0xFF0F172A) : const Color(0xFF64748B),
                                  height: 1.35,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Saran Kata Kunci Cepat
                      if (!_isListening && !_hasRecognizedWords) ...[
                        const Text(
                          'Contoh ucapan:',
                          style: TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            _buildSuggestionChip('Sepatu Kets'),
                            _buildSuggestionChip('Tongkat Netra'),
                            _buildSuggestionChip('Tas Ransel'),
                            _buildSuggestionChip('Kue Nastar'),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              ),

              // Bagian Bawah: Tombol Mic & Tombol Terapkan
              Column(
                children: [
                  // Tombol Terapkan Pencarian jika ada kata kunci
                  if (_hasRecognizedWords) ...[
                    Semantics(
                      label: 'Terapkan pencarian untuk kata kunci: $_searchQuery. Ketuk dua kali untuk melihat produk.',
                      button: true,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context, _searchQuery.trim());
                        },
                        icon: const Icon(Icons.check_circle_outline, size: 22),
                        label: const Text('Tampilkan Hasil Produk'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF047857), // Emerald
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(54),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Tombol Mikrofon Modern dengan Efek Glow
                  Semantics(
                    label: _isListening
                        ? 'Sedang merekam suara Anda. Ketuk untuk menghentikan.'
                        : 'Tombol mikrofon. Ketuk dua kali lalu bicaralah untuk mencari produk.',
                    button: true,
                    child: GestureDetector(
                      onTap: _listen,
                      child: AnimatedBuilder(
                        animation: _animController,
                        builder: (context, child) {
                          final scale = _isListening ? 1.0 + (_animController.value * 0.12) : 1.0;
                          return Transform.scale(
                            scale: scale,
                            child: Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: _isListening
                                      ? [const Color(0xFFB91C1C), const Color(0xFFB91C1C)]
                                      : [const Color(0xFF4338CA), const Color(0xFF0F766E)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: (_isListening ? Colors.red : const Color(0xFF4338CA)).withOpacity(0.35),
                                    blurRadius: _isListening ? 24 : 14,
                                    spreadRadius: _isListening ? 4 : 1,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Icon(
                                _isListening ? Icons.mic : Icons.mic_none_rounded,
                                size: 40,
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _isListening ? 'Ketuk untuk berhenti' : 'Ketuk untuk berbicara',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _isListening ? Colors.red[700] : const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionChip(String text) {
    return ActionChip(
      label: Text(text),
      labelStyle: const TextStyle(fontSize: 12, color: Color(0xFF0F766E), fontWeight: FontWeight.w600),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      onPressed: () {
        _textController.text = text;
        setState(() {
          _searchQuery = text;
        });
      },
    );
  }
}
