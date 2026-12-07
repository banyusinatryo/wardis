import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../auth/login_view.dart';
import '../auth/register_view.dart';
import 'seller_dashboard_view.dart';

class SellerLandingView extends StatelessWidget {
  const SellerLandingView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // Jika pengguna sudah login sebagai penjual, tampilkan dashboard tokonya langsung
    if (auth.isSeller && auth.currentUser != null) {
      return SellerDashboardView(seller: auth.currentUser!);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Semantics(
          label: 'Halaman Pendaftaran dan Ruang Toko Penjual Disabilitas Wardis',
          child: const Text(
            'Toko Sahabat Disabilitas',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              label: 'Buka Toko Anda Sendiri di Wardis. Wadah wirausaha mandiri bagi sahabat penyandang disabilitas.',
              child: Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF0F766E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F766E).withOpacity(0.3),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.storefront_rounded, size: 36, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Buka Toko & Pasarkan Karya Mandiri Anda',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Platform e-commerce pertama di Indonesia dengan aksesibilitas suara penuh, memudahkan pengrajin tunanetra berjualan secara independen.',
                      style: TextStyle(fontSize: 14, color: Color(0xFFCBD5E1), height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Semantics(
              header: true,
              label: 'Keunggulan Berjualan di Wardis',
              child: const Text(
                'Fitur Khusus Penjual Disabilitas',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
            ),
            const SizedBox(height: 14),
            _buildBenefitItem(
              icon: Icons.mic_rounded,
              iconColor: const Color(0xFF4338CA),
              bgColor: const Color(0xFFF0FDFA),
              title: 'Tambah Produk Lewat Suara',
              description: 'Cukup bicara untuk mengisi nama barang, harga, dan deskripsi produk tanpa mengetik.',
            ),
            const SizedBox(height: 12),
            _buildBenefitItem(
              icon: Icons.verified_rounded,
              iconColor: const Color(0xFF047857),
              bgColor: const Color(0xFFECFDF5),
              title: 'Verifikasi Toko Terpercaya',
              description: 'Lencana verifikasi resmi dari Admin untuk membangun kepercayaan pembeli.',
            ),
            const SizedBox(height: 12),
            _buildBenefitItem(
              icon: Icons.volume_up_rounded,
              iconColor: const Color(0xFFB45309),
              bgColor: const Color(0xFFFFFBEB),
              title: 'Notifikasi Audio Pesanan Masuk',
              description: 'Screen reader membacakan rincian pesanan baru dan saldo pendapatan dengan format ejaan audio.',
            ),
            const SizedBox(height: 28),
            Semantics(
              label: 'Tombol buka formulir pendaftaran penjual baru. Ketuk dua kali untuk mendaftar toko.',
              button: true,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const RegisterView()),
                  );
                },
                icon: const Icon(Icons.person_add_rounded, size: 20),
                label: const Text('Daftar Jadi Penjual Sekarang'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              label: 'Sudah punya akun penjual? Ketuk dua kali untuk masuk ke akun Anda.',
              button: true,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginView()),
                  );
                },
                icon: const Icon(Icons.login_rounded, size: 20),
                label: const Text('Sudah Punya Akun Toko? Masuk'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0F766E),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              label: 'Tombol coba demo akun penjual Siti Rahma. Ketuk dua kali untuk mencoba langsung dashboard toko penjual.',
              button: true,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFEDD5)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.play_arrow_rounded, color: Color(0xFFB45309), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Uji Coba Tampilan Toko',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF9A3412)),
                          ),
                          Text(
                            'Lihat dashboard penjual (Siti Rahma)',
                            style: TextStyle(fontSize: 12, color: Colors.brown[600]),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final authProvider = context.read<AuthProvider>();
                        final orderProvider = context.read<OrderProvider>();
                        final user = await authProvider.loginDemo(asSeller: true);
                        if (user.token != null && user.token!.isNotEmpty) {
                          orderProvider.fetchSellerOrders(user.token);
                        }
                      },
                      child: const Text('Buka Demo', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitItem({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String description,
  }) {
    return Semantics(
      label: '$title. $description',
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  const SizedBox(height: 4),
                  Text(description, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), height: 1.35)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
