import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/product_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/store_photo_picker.dart';
import '../../main.dart';
import 'add_product_view.dart';
import 'seller_orders_view.dart';
import 'seller_products_view.dart';
import 'seller_store_profile_view.dart';
import 'seller_earnings_view.dart';

class SellerDashboardView extends StatelessWidget {
  final UserModel? seller;

  const SellerDashboardView({super.key, this.seller});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final productProvider = context.watch<ProductProvider>();
    final orderProvider = context.watch<OrderProvider>();

    final activeSeller = auth.currentUser ?? seller ?? dummyUsers[1];
    final store = auth.sellerStore;
    final storeProductsCount = productProvider.productsByStore(store.id).length;
    final pendingOrdersCount = orderProvider.pendingOrdersCountForStore(store.id);
    final totalEarnings = orderProvider.totalEarningsForStore(store.id);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Semantics(
          label: 'Halaman Beranda Toko Penjual Wardis',
          child: const Text(
            'Dashboard Toko Penjual',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        actions: [
          Semantics(
            label: 'Tombol keluar akun penjual. Ketuk dua kali untuk keluar.',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.logout_rounded, color: Color(0xFF64748B)),
              onPressed: () {
                context.read<AuthProvider>().logout();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const HomeScreen()),
                  (route) => false,
                );
              },
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Card Profil Toko Modern
            Semantics(
              label:
                  'Profil Toko: ${store.namaToko}. Pemilik: ${activeSeller.nama}. Status: ${store.isVerified ? "Toko Terverifikasi" : "Menunggu Verifikasi Admin"}.',
              child: Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F766E), Color(0xFF4338CA)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4338CA).withOpacity(0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    StoreAvatar(fotoToko: store.fotoToko, size: 58, borderRadius: 16),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            store.namaToko,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${activeSeller.nama} • ${store.kota}',
                            style: const TextStyle(fontSize: 13, color: Color(0xFFCCFBF1)),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: store.isVerified ? const Color(0xFF047857) : const Color(0xFFB45309),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  store.isVerified ? Icons.verified : Icons.hourglass_top_rounded,
                                  size: 12,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  store.isVerified ? 'Toko Terverifikasi' : 'Menunggu Verifikasi Admin',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Semantics(
                      label: 'Tombol ubah profil toko. Ketuk dua kali untuk mengedit nama dan alamat toko.',
                      button: true,
                      child: IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SellerStoreProfileView(seller: activeSeller),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit_rounded, color: Colors.white),
                        tooltip: 'Kelola Profil Toko',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Ringkasan Toko Modern
            Semantics(
              header: true,
              label: 'Ringkasan Aktivitas Toko Anda',
              child: const Text(
                'Performa Toko Bulan Ini',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Semantics(
                    label: 'Produk Aktif: $storeProductsCount barang dijual. Ketuk dua kali untuk kelola produk, ubah harga, atau hapus.',
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SellerProductsView()),
                        );
                      },
                      child: _buildModernStatCard(
                        icon: Icons.inventory_2_rounded,
                        iconColor: const Color(0xFF4338CA),
                        bgColor: const Color(0xFFF0FDFA),
                        title: 'Produk Aktif',
                        value: '$storeProductsCount Barang',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    label: 'Pesanan Perlu Diproses: $pendingOrdersCount transaksi. Ketuk dua kali untuk melihat pesanan.',
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SellerOrdersView()),
                        );
                      },
                      child: _buildModernStatCard(
                        icon: Icons.shopping_bag_rounded,
                        iconColor: const Color(0xFFB45309),
                        bgColor: const Color(0xFFFFFBEB),
                        title: 'Perlu Diproses',
                        value: '$pendingOrdersCount Pesanan',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Semantics(
              label: 'Total Saldo Penghasilan: ${formatHargaBaca(totalEarnings)}. Ketuk dua kali untuk melihat riwayat penghasilan.',
              button: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SellerEarningsView()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.account_balance_wallet_rounded, color: Color(0xFF047857), size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Saldo Penghasilan',
                              style: TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formatRupiah(totalEarnings),
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF047857)),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: Color(0xFF64748B)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Tombol Aksi Modern
            Semantics(
              label: 'Tombol tambah produk baru menggunakan suara atau teks. Ketuk dua kali untuk membuka.',
              button: true,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AddProductView()),
                  );
                },
                icon: const Icon(Icons.mic_rounded, size: 22),
                label: const Text('Tambah Produk (Dikte Suara)'),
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
              label: 'Tombol kelola pesanan masuk. Ada $pendingOrdersCount pesanan menunggu diproses.',
              button: true,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SellerOrdersView()),
                  );
                },
                icon: const Icon(Icons.local_shipping_rounded, size: 22),
                label: Text('Kelola Pesanan Masuk ($pendingOrdersCount)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF047857),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 12),

            Semantics(
              label: 'Tombol kelola katalog produk toko untuk ubah harga atau hapus produk.',
              button: true,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SellerProductsView()),
                  );
                },
                icon: const Icon(Icons.inventory_2_outlined, size: 20),
                label: const Text('Kelola Produk (Ubah Harga / Hapus)'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0F766E),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 12),

            Semantics(
              label: 'Tombol lihat tampilan katalog pembeli. Ketuk dua kali untuk berpindah ke tampilan pembeli.',
              button: true,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen(initialTabIndex: 0)),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.storefront_rounded, size: 20),
                label: const Text('Lihat Tampilan Toko di Katalog'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0F766E),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernStatCard({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String value,
  }) {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
        ],
      ),
    );
  }
}
