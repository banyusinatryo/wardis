import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../main.dart';
import '../../widgets/animated_welcome_toast.dart';
import 'register_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _navigateAfterLogin(UserModel user) {
    final orderProvider = context.read<OrderProvider>();
    if (user.token != null && user.token!.isNotEmpty) {
      orderProvider.fetchMyOrders(user.token);
      if (user.role == UserRole.penjual) {
        orderProvider.fetchSellerOrders(user.token);
      }
    }

    final String welcomeMessage;
    if (user.role == UserRole.penjual) {
      final store = context.read<AuthProvider>().sellerStore;
      welcomeMessage = store.namaToko;
    } else {
      welcomeMessage = user.nama;
    }

    // Navigasi ke halaman utama dengan callback untuk menampilkan toast
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => HomeScreen(
          initialTabIndex: user.role == UserRole.penjual ? 1 : 0,
          onInit: () {
            // Tampilkan toast sambutan modern dengan suara setelah build selesai
            AnimatedWelcomeToast.show(
              context,
              storeName: welcomeMessage,
              isSeller: user.role == UserRole.penjual,
            );
          },
        ),
      ),
      (route) => false,
    );
  }

  Future<void> _handleDemoLogin({required bool asSeller}) async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final user = await context.read<AuthProvider>().loginDemo(asSeller: asSeller);
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    _navigateAfterLogin(user);
  }

  Future<void> _handleManualLogin() async {
    setState(() => _errorMessage = null);

    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final auth = context.read<AuthProvider>();
    final user = await auth.loginAsync(
      _emailController.text,
      _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (user != null) {
      _navigateAfterLogin(user);
    } else {
      setState(() {
        _errorMessage = auth.errorMessage ??
            'Email atau kata sandi tidak cocok. Silakan coba lagi atau gunakan tombol demo.';
      });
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
          label: 'Halaman Masuk Aplikasi Wardis, Warung Disabilitas',
          child: const Text('Masuk ke Wardis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Logo / Heading Modern
              Semantics(
                header: true,
                label: 'Selamat Datang di Wardis, Warung Disabilitas. Platform e-commerce inklusif ramah tunanetra.',
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0F766E), Color(0xFF4338CA)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4338CA).withOpacity(0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.accessible_forward_rounded, size: 40, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Selamat Datang Kembali',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Masuk untuk melanjutkan belanja atau mengelola toko disabilitas Anda.',
                      style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Pesan Error
              if (_errorMessage != null) ...[
                Semantics(
                  label: 'Peringatan: $_errorMessage',
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded, color: Color(0xFFB91C1C), size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Color(0xFF991B1B), fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ],

              // Card Container Form Input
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Kolom Email
                    Semantics(
                      label: 'Kolom input email Anda. Masukkan alamat email yang terdaftar.',
                      child: TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'Alamat Email',
                          hintText: 'nama@email.com',
                          prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF64748B)),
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
                      label: 'Kolom input kata sandi.',
                      child: TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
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
                          suffixIcon: Semantics(
                            label: _obscurePassword ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                            button: true,
                            child: IconButton(
                              icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Kata sandi wajib diisi';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Tombol Masuk
                    Semantics(
                      label: 'Tombol Masuk. Ketuk dua kali untuk masuk ke akun Anda.',
                      button: true,
                      child: ElevatedButton.icon(
                        onPressed: _isSubmitting ? null : _handleManualLogin,
                        icon: _isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.login_rounded, size: 20),
                        label: Text(_isSubmitting ? 'Memproses...' : 'Masuk ke Akun'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F766E),
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Belum punya akun? Daftar
              Semantics(
                label: 'Belum punya akun? Ketuk dua kali untuk mendaftar akun baru.',
                button: true,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RegisterView()),
                    );
                  },
                  icon: const Icon(Icons.person_add_rounded, size: 18),
                  label: const Text('Belum Punya Akun? Daftar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0F766E),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Pembatas Uji Coba Demo
              const Row(
                children: [
                  Expanded(child: Divider(color: Color(0xFFE2E8F0))),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'PILIHAN CEPAT (PENGUJIAN)',
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(child: Divider(color: Color(0xFFE2E8F0))),
                ],
              ),
              const SizedBox(height: 16),

              // Tombol Uji Coba Cepat
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : () => _handleDemoLogin(asSeller: false),
                      icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                      label: const Text('Demo Pembeli'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF047857), // Emerald
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : () => _handleDemoLogin(asSeller: true),
                      icon: const Icon(Icons.store_rounded, size: 18),
                      label: const Text('Demo Penjual'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB45309), // Amber
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
