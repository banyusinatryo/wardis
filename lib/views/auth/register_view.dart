import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../main.dart';
import '../../widgets/animated_welcome_toast.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _noHpController = TextEditingController();

  // Field ringkas khusus Penjual Tunanetra (dengan dukungan dikte suara)
  final _namaTokoController = TextEditingController();
  final _alamatTokoController = TextEditingController();

  late stt.SpeechToText _speech;
  String? _listeningField; // 'nama_toko' atau 'alamat_toko'

  UserRole _selectedRole = UserRole.pembeli;
  bool _obscurePassword = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  @override
  void dispose() {
    _speech.stop();
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _noHpController.dispose();
    _namaTokoController.dispose();
    _alamatTokoController.dispose();
    super.dispose();
  }

  Future<void> _toggleDictation(String fieldKey, TextEditingController controller) async {
    if (_listeningField == fieldKey) {
      await _speech.stop();
      if (mounted) setState(() => _listeningField = null);
      return;
    }

    await _speech.stop();
    final available = await _speech.initialize(
      onError: (_) {
        if (mounted) setState(() => _listeningField = null);
      },
      onStatus: (status) {
        if ((status == 'done' || status == 'notListening') && mounted) {
          setState(() => _listeningField = null);
        }
      },
    );

    if (available) {
      if (mounted) setState(() => _listeningField = fieldKey);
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

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final rawAlamat = _alamatTokoController.text.trim();
    final kotaGuess = rawAlamat.contains(',')
        ? rawAlamat.split(',').last.trim()
        : rawAlamat;

    final auth = context.read<AuthProvider>();
    final newUser = await auth.registerAsync(
      nama: _namaController.text,
      email: _emailController.text,
      password: _passwordController.text,
      role: _selectedRole,
      noHp: _noHpController.text,
      namaToko: _selectedRole == UserRole.penjual ? _namaTokoController.text : null,
      jenisDisabilitas: _selectedRole == UserRole.penjual ? 'Tunanetra' : null,
      alamatToko: _selectedRole == UserRole.penjual ? rawAlamat : null,
      kota: _selectedRole == UserRole.penjual ? (kotaGuess.isNotEmpty ? kotaGuess : 'Indonesia') : null,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (newUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Pendaftaran gagal. Silakan periksa data Anda.'),
          backgroundColor: Colors.red[700],
        ),
      );
      return;
    }

    final String welcomeMessage;
    if (newUser.role == UserRole.penjual) {
      final store = context.read<AuthProvider>().sellerStore;
      welcomeMessage = store.namaToko;
    } else {
      welcomeMessage = newUser.nama;
    }

    // Navigasi ke halaman utama dengan callback untuk menampilkan toast
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => HomeScreen(
          initialTabIndex: newUser.role == UserRole.penjual ? 1 : 0,
          onInit: () {
            // Tampilkan toast sambutan modern dengan suara setelah build selesai
            AnimatedWelcomeToast.show(
              context,
              storeName: welcomeMessage,
              isSeller: newUser.role == UserRole.penjual,
            );
          },
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Semantics(
          label: 'Halaman Pendaftaran Akun Baru Wardis',
          child: const Text('Daftar Akun Baru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                label: 'Formulir Pendaftaran Akun Baru. Silakan lengkapi data diri Anda di bawah ini.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Buat Akun Wardis',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Bergabunglah ke dalam komunitas e-commerce inklusif.',
                      style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Container Form Input
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Kolom Nama
                    Semantics(
                      label: 'Kolom input nama lengkap Anda.',
                      child: TextFormField(
                        controller: _namaController,
                        textInputAction: TextInputAction.next,
                        decoration: _buildInputDecoration('Nama Lengkap', 'Contoh: Ahmad Fauzi', Icons.person_outline),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Nama lengkap wajib diisi';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Kolom Email
                    Semantics(
                      label: 'Kolom input alamat email Anda.',
                      child: TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: _buildInputDecoration('Alamat Email', 'nama@email.com', Icons.email_outlined),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Email wajib diisi';
                          if (!val.contains('@')) return 'Format email tidak valid';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Kolom Password
                    Semantics(
                      label: 'Kolom input kata sandi. Minimal 6 karakter.',
                      child: TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'Kata Sandi',
                          prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF64748B)),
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
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Kata sandi wajib diisi';
                          if (val.length < 6) return 'Kata sandi minimal 6 karakter';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Kolom No HP
                    Semantics(
                      label: 'Kolom input nomor WhatsApp atau telepon.',
                      child: TextFormField(
                        controller: _noHpController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        decoration: _buildInputDecoration('Nomor HP / WhatsApp', '081234567890', Icons.phone_outlined),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Nomor HP wajib diisi';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Pilihan Role Modern Cards
              const Text(
                'Daftar Sebagai:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 10),

              _buildRoleSelectionCard(
                role: UserRole.pembeli,
                title: 'Pembeli (Umum / Tunanetra)',
                subtitle: 'Membeli produk karya disabilitas dengan panduan suara inklusif.',
                icon: Icons.shopping_bag_outlined,
              ),
              const SizedBox(height: 10),

              _buildRoleSelectionCard(
                role: UserRole.penjual,
                title: 'Penjual (Tunanetra)',
                subtitle: 'Membuka toko sendiri dan mengelola produk lewat dikte suara.',
                icon: Icons.storefront_outlined,
              ),

              // Form Toko Ringkas Khusus Tunanetra (dengan tombol mikrofon suara)
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                child: _selectedRole == UserRole.penjual
                    ? Container(
                        margin: const EdgeInsets.only(top: 18),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFCCFBF1), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F766E).withValues(alpha: 0.04),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.store_mall_directory_rounded, color: Color(0xFF0F766E), size: 22),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Informasi Toko Anda',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Cukup isi 2 data inti di bawah (bisa diketik atau pakai suara). Foto & detail lainnya bersifat opsional dan dapat dilengkapi nanti.',
                              style: TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.4),
                            ),
                            const SizedBox(height: 16),

                            // 1. Nama Toko + Mic
                            _buildVoiceField(
                              fieldKey: 'nama_toko',
                              controller: _namaTokoController,
                              label: 'Nama Toko',
                              hint: 'Contoh: Karya Netra Mandiri',
                              icon: Icons.storefront_rounded,
                              semanticsHint: 'Kolom nama toko Anda. Ketuk tombol mikrofon di samping untuk mendikte.',
                              validator: (val) {
                                if (_selectedRole == UserRole.penjual && (val == null || val.trim().isEmpty)) {
                                  return 'Nama toko wajib diisi';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // 2. Kota / Alamat Singkat Toko + Mic
                            _buildVoiceField(
                              fieldKey: 'alamat_toko',
                              controller: _alamatTokoController,
                              label: 'Kota / Alamat Singkat Toko',
                              hint: 'Contoh: Jl. Anggrek No. 12, Bandung',
                              icon: Icons.location_on_outlined,
                              maxLines: 2,
                              semanticsHint: 'Kolom alamat atau kota toko Anda untuk pengiriman. Ketuk tombol mikrofon di samping untuk mendikte.',
                              validator: (val) {
                                if (_selectedRole == UserRole.penjual && (val == null || val.trim().isEmpty)) {
                                  return 'Alamat atau kota toko wajib diisi';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 24),

              // Tombol Daftar
              Semantics(
                label: 'Tombol konfirmasi pendaftaran akun baru. Ketuk dua kali untuk mendaftar.',
                button: true,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _handleRegister,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.person_add_rounded, size: 20),
                  label: Text(_isSubmitting ? 'Mendaftarkan...' : 'Daftar Akun Baru'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Sudah Punya Akun?
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Sudah punya akun? Masuk di sini',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F766E), fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String label, String hint, IconData icon) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF64748B)),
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
    );
  }

  Widget _buildRoleSelectionCard({
    required UserRole role,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = _selectedRole == role;
    return Semantics(
      label: '$title. ${isSelected ? "Terpilih." : "Tidak terpilih. Ketuk dua kali untuk memilih."}',
      button: true,
      child: InkWell(
        onTap: () => setState(() => _selectedRole = role),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFF0FDFA) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? const Color(0xFF0F766E) : const Color(0xFFE2E8F0),
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF0F766E) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: isSelected ? Colors.white : const Color(0xFF64748B), size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? const Color(0xFF0F766E) : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                color: isSelected ? const Color(0xFF0F766E) : const Color(0xFFCBD5E1),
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
    required IconData icon,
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
              decoration: _buildInputDecoration(label, hint, icon),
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
