import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/formatters.dart';

class SellerEarningsView extends StatelessWidget {
  const SellerEarningsView({super.key});

  @override
  Widget build(BuildContext context) {
    final storeId = context.watch<AuthProvider>().sellerStore.id;
    final orderProvider = context.watch<OrderProvider>();
    final earningsOrders = orderProvider.completedOrPaidOrdersForStore(storeId);
    final totalEarnings = orderProvider.totalEarningsForStore(storeId);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Semantics(
          label: 'Halaman Riwayat Penghasilan Toko Anda',
          child: const Text('Riwayat Penghasilan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Semantics(
            label: 'Total saldo penghasilan toko Anda bulan ini adalah ${formatHargaBaca(totalEarnings)} dari ${earningsOrders.length} transaksi.',
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF065F46), Color(0xFF047857)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF047857).withOpacity(0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Penghasilan Masuk',
                        style: TextStyle(color: Color(0xFFD1FAE5), fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${earningsOrders.length} Transaksi',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    formatRupiah(totalEarnings),
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Dana hasil penjualan langsung masuk setelah pesanan diproses.',
                    style: TextStyle(color: Color(0xFFA7F3D0), fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            label: 'Daftar Rincian Transaksi Masuk',
            child: const Text(
              'Rincian Transaksi Masuk',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
          ),
          const SizedBox(height: 12),
          if (earningsOrders.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(
                child: Text('Belum ada transaksi pemasukan.', style: TextStyle(color: Color(0xFF64748B))),
              ),
            )
          else
            ...earningsOrders.map((order) {
              final storeSubtotal = order.items
                  .where((i) => i.storeId == storeId)
                  .fold(0, (sum, i) => sum + i.subtotal);

              return Semantics(
                excludeSemantics: true,
                label: 'Pemasukan ${formatHargaBaca(storeSubtotal)} pada tanggal ${order.formattedTanggal}. '
                    'Produk: ${order.summaryProductName}. Pembeli: ${order.namaPembeli}. Metode: ${order.metodePembayaran}.',
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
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
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.trending_up_rounded, color: Color(0xFF047857), size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${order.summaryProductName} (${order.totalQuantity}x)',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${order.formattedTanggal} • ${order.namaPembeli}',
                              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${order.id} (${order.metodePembayaran})',
                              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '+ ${formatRupiah(storeSubtotal)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          color: Color(0xFF047857),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
