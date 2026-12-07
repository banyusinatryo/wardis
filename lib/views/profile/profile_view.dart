import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../providers/accessibility_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../services/api_service.dart';
import '../auth/login_view.dart';
import '../auth/register_view.dart';
import '../seller/seller_dashboard_view.dart';
import '../buyer/orders_view.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final a11y = context.watch<AccessibilityProvider>();
    final currentUser = auth.currentUser;
    final isLoggedIn = auth.isLoggedIn;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Semantics(
          label: 'Halaman Pengaturan Akun dan Profil Pengguna Wardis',
          child: const Text(
            'Akun & Pengaturan',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        children: [
          // Kartu Header Akun Modern
          Semantics(
            label: isLoggedIn
                ? 'Profil Anda: ${currentUser!.nama}. Email: ${currentUser!.email}. Peran: ${currentUser!.role == UserRole.penjual ? "Penjual Disabilitas" : "Pembeli"}.'
                : 'Status Akun: Masuk sebagai Pengunjung Tamu.',
            child: Container(
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isLoggedIn
                            ? [const Color(0xFF0F766E), const Color(0xFF4338CA)]
                            : [const Color(0xFF64748B), const Color(0xFF475569)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isLoggedIn ? Icons.person_rounded : Icons.person_outline_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isLoggedIn ? currentUser!.nama : 'Pengunjung Tamu',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isLoggedIn ? currentUser!.email : 'Belum masuk ke akun Wardis',
                          style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isLoggedIn ? const Color(0xFFECFDF5) : const Color(0xFFF0FDFA),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isLoggedIn ? const Color(0xFFA7F3D0) : const Color(0xFFCCFBF1),
                            ),
                          ),
                          child: Text(
                            isLoggedIn
                                ? (currentUser!.role == UserRole.penjual ? '✓ Penjual Terverifikasi' : 'Pembeli')
                                : 'Mode Tamu',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isLoggedIn ? const Color(0xFF065F46) : const Color(0xFF115E59),
                            ),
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

          // Banner Promo Buka Toko
          if (!isLoggedIn || currentUser!.role != UserRole.penjual) ...[
            Semantics(
              label: 'Kartu ajakan membuka toko disabilitas sendiri. Pasarkan kerajinan dan produk Anda. Ketuk dua kali untuk mendaftar.',
              button: true,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFB45309),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Buka Toko Disabilitas Sendiri',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF78350F),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Punya produk atau kerajinan tangan? Pasarkan karyamu ke ribuan pembeli dengan fitur input produk suara yang mudah.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF92400E), height: 1.4),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const RegisterView()),
                        );
                      },
                      icon: const Icon(Icons.app_registration_rounded, size: 18),
                      label: const Text('Daftar Menjadi Penjual'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB45309),
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ] else ...[
            // Jika sudah jadi penjual
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SellerDashboardView(seller: currentUser!),
                  ),
                );
              },
              icon: const Icon(Icons.dashboard_rounded, size: 20),
              label: const Text('Buka Dashboard Toko Saya'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F766E),
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Bagian Profil Aksesibilitas (Fokus Tunanetra Total & Low Vision)
          Semantics(
            header: true,
            label: 'Pengaturan Tampilan Tunanetra. Pilih satu dari tiga profil: Mode Audio TalkBack, Mode Ringkas Low Vision, atau Mode Tombol Besar Low Vision.',
            child: const Text(
              'Mode Aksesibilitas Tunanetra',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
            ),
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(14),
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
              children: [
                _buildAdaptiveModeOption(
                  context: context,
                  a11y: a11y,
                  mode: AccessibilityMode.audio,
                  icon: Icons.volume_up_rounded,
                  color: const Color(0xFF0F766E),
                  title: 'Mode Audio TalkBack (Tunanetra Total)',
                  subtitle: 'Optimasi pembaca layar TalkBack & navigasi suara.',
                ),
                const SizedBox(height: 8),
                _buildAdaptiveModeOption(
                  context: context,
                  a11y: a11y,
                  mode: AccessibilityMode.piktogram,
                  icon: Icons.zoom_in_rounded,
                  color: const Color(0xFF047857),
                  title: 'Mode Ringkas (Low Vision)',
                  subtitle: 'Ikon lebih besar & teks ringkas agar mudah dilihat.',
                ),
                const SizedBox(height: 8),
                _buildAdaptiveModeOption(
                  context: context,
                  a11y: a11y,
                  mode: AccessibilityMode.sentuh,
                  icon: Icons.touch_app_rounded,
                  color: const Color(0xFFB45309),
                  title: 'Mode Tombol Besar (Low Vision)',
                  subtitle: 'Area tombol & jarak sentuh diperbesar agar nyaman.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Menu List Modern
          const Text(
            'Layanan & Bantuan',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 10),

          Container(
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
              children: [
                _buildModernListTile(
                  icon: Icons.receipt_long_rounded,
                  iconColor: const Color(0xFF0F766E),
                  title: 'Pesanan Saya',
                  subtitle: 'Lacak status pengiriman & riwayat transaksi',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const OrdersView()),
                    );
                  },
                ),
                const Divider(height: 1, indent: 64, color: Color(0xFFF1F5F9)),
                if (!isLoggedIn) ...[
                  _buildModernListTile(
                    icon: Icons.login_rounded,
                    iconColor: const Color(0xFF4338CA),
                    title: 'Masuk ke Akun',
                    subtitle: 'Masuk untuk mengelola pesanan & toko Anda',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginView()),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 64, color: Color(0xFFF1F5F9)),
                  _buildModernListTile(
                    icon: Icons.person_add_rounded,
                    iconColor: const Color(0xFF047857),
                    title: 'Daftar Akun Baru',
                    subtitle: 'Daftar sebagai Pembeli atau Penjual Disabilitas',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RegisterView()),
                      );
                    },
                  ),
                ] else ...[
                  _buildModernListTile(
                    icon: Icons.logout_rounded,
                    iconColor: Colors.red,
                    title: 'Keluar dari Akun',
                    subtitle: 'Kembali ke mode pengunjung tamu',
                    onTap: () {
                      context.read<AuthProvider>().logout();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Anda telah keluar dari akun.')),
                      );
                    },
                  ),
                ],
                const Divider(height: 1, indent: 64, color: Color(0xFFF1F5F9)),
                _buildModernListTile(
                  icon: Icons.hearing_rounded,
                  iconColor: const Color(0xFF9333EA),
                  title: 'Panduan Aksesibilitas Suara',
                  subtitle: 'Tips menggunakan pembaca layar & voice search',
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        title: const Row(
                          children: [
                            Icon(Icons.hearing, color: Color(0xFF9333EA)),
                            SizedBox(width: 8),
                            Text('Panduan Aksesibilitas'),
                          ],
                        ),
                        content: const Text(
                          '1. Aktifkan TalkBack (Android) atau VoiceOver (iOS).\n\n'
                          '2. Setiap tombol di Wardis dirancang dengan Semantics informatif.\n\n'
                          '3. Gunakan tombol Mikrofon pada Katalog untuk mencari produk langsung dengan suara.\n\n'
                          '4. Penjual disabilitas dapat mendiktekan data barang lewat suara.',
                          style: TextStyle(height: 1.4),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Mengerti'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 64, color: Color(0xFFF1F5F9)),
                _buildModernListTile(
                  icon: Icons.dns_rounded,
                  iconColor: context.watch<ProductProvider>().isOnline
                      ? const Color(0xFF047857)
                      : const Color(0xFFB45309),
                  title: 'Koneksi Server Backend',
                  subtitle: context.watch<ProductProvider>().isOnline
                      ? 'Terhubung (${ApiService.baseUrl})'
                      : 'Mode Offline / Fallback (${ApiService.baseUrl})',
                  onTap: () {
                    final urlController = TextEditingController(text: ApiService.baseUrl);
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        title: const Text('Alamat Server API'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Emulator Android gunakan 10.0.2.2:3000/api. Untuk HP fisik via Wi-Fi yang sama, isi IP laptop Anda (mis. http://192.168.1.10:3000/api).',
                              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: urlController,
                              decoration: InputDecoration(
                                labelText: 'Base URL API',
                                hintText: ApiService.defaultBaseUrl,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () async {
                              await ApiService.setCustomBaseUrl('');
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              context.read<ProductProvider>().fetchProducts();
                            },
                            child: const Text('Reset Default'),
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              await ApiService.setCustomBaseUrl(urlController.text);
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              await context.read<ProductProvider>().fetchProducts();
                              if (!context.mounted) return;
                              final online = context.read<ProductProvider>().isOnline;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    online
                                        ? 'Berhasil terhubung ke server ${ApiService.baseUrl}!'
                                        : 'Server belum merespons. Tetap di mode offline.',
                                  ),
                                  backgroundColor: online ? const Color(0xFF047857) : const Color(0xFFB45309),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(minimumSize: const Size(110, 44)),
                            child: const Text('Hubungkan'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 64, color: Color(0xFFF1F5F9)),
                _buildModernListTile(
                  icon: Icons.info_outline_rounded,
                  iconColor: const Color(0xFF0D9488),
                  title: 'Tentang Wardis',
                  subtitle: 'Platform E-Commerce Inklusif Indonesia v1.0',
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'Wardis (Warung Disabilitas)',
                      applicationVersion: '1.0.0 (Modern MVP)',
                      applicationLegalese: 'Dibuat untuk memajukan kemandirian ekonomi penyandang disabilitas di Indonesia.',
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildAdaptiveModeOption({
    required BuildContext context,
    required AccessibilityProvider a11y,
    required AccessibilityMode mode,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    final isSelected = a11y.mode == mode;
    return Semantics(
      selected: isSelected,
      button: true,
      label: '$title. $subtitle. ${isSelected ? "Sedang aktif." : "Ketuk dua kali untuk mengaktifkan."}',
      child: InkWell(
        onTap: () {
          context.read<AccessibilityProvider>().setMode(mode);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$title diaktifkan untuk seluruh tampilan aplikasi!'),
              backgroundColor: color,
              duration: const Duration(seconds: 2),
            ),
          );
        },
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.08) : const Color(0xFFF4F7FA),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? color : const Color(0xFFE2E8F0),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected ? color : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: isSelected ? Colors.white : color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: isSelected ? color : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                color: isSelected ? color : const Color(0xFFCBD5E1),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernListTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Semantics(
      label: '$title. $subtitle. Ketuk dua kali untuk membuka.',
      button: true,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFF64748B), size: 20),
        onTap: onTap,
      ),
    );
  }
}
