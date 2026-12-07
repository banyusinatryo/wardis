import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';

class SellerOrdersView extends StatelessWidget {
  const SellerOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final storeId = context.watch<AuthProvider>().sellerStore.id;
    final orderProvider = context.watch<OrderProvider>();
    final incomingOrders = orderProvider.ordersForStore(storeId);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Semantics(
          label: 'Halaman Kelola Pesanan Masuk Toko Anda',
          child: const Text('Pesanan Masuk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
      ),
      body: incomingOrders.isEmpty
          ? const Center(
              child: Text('Belum ada pesanan masuk untuk toko Anda.', style: TextStyle(color: Color(0xFF64748B))),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: incomingOrders.length,
              itemBuilder: (context, index) {
                final order = incomingOrders[index];
                final status = order.statusPesanan;

                return Semantics(
                  label: 'Pesanan masuk ${order.id} dari ${order.namaPembeli} di ${order.kotaPembeli}. '
                      'Barang: ${order.summaryProductName} jumlah ${order.totalQuantity}. '
                      'Total pendapatan: ${order.totalBaca}. Status saat ini: ${status.label}.',
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              order.id,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF64748B)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: status == OrderStatus.menungguPembayaran
                                    ? const Color(0xFFFEF3C7)
                                    : status == OrderStatus.diproses
                                        ? const Color(0xFFF0FDFA)
                                        : const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                status.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: status == OrderStatus.menungguPembayaran
                                      ? const Color(0xFF92400E)
                                      : status == OrderStatus.diproses
                                          ? const Color(0xFF115E59)
                                          : const Color(0xFF065F46),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${order.summaryProductName} (${order.totalQuantity}x)',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pembeli: ${order.namaPembeli} • ${order.kotaPembeli}',
                          style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pembayaran: ${order.metodePembayaran} • ${order.formattedTotal}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF047857)),
                        ),
                        const SizedBox(height: 14),
                        if (status == OrderStatus.menungguPembayaran)
                          Semantics(
                            label: 'Tombol terima dan proses pesanan ${order.id}',
                            button: true,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final token = context.read<AuthProvider>().token;
                                await context.read<OrderProvider>().updateOrderStatusAsync(
                                      order.id,
                                      OrderStatus.diproses,
                                      token: token,
                                    );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Status pesanan ${order.id} diubah menjadi "Diproses"'),
                                    backgroundColor: const Color(0xFF047857),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.inventory_rounded, size: 18),
                              label: const Text('Terima & Proses Pesanan'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0F766E),
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(46),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          )
                        else if (status == OrderStatus.diproses)
                          Semantics(
                            label: 'Tombol tandai pesanan ${order.id} sedang dikirim kurir',
                            button: true,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final token = context.read<AuthProvider>().token;
                                await context.read<OrderProvider>().updateOrderStatusAsync(
                                      order.id,
                                      OrderStatus.dikirim,
                                      token: token,
                                    );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Status pesanan ${order.id} diubah menjadi "Dikirim"'),
                                    backgroundColor: const Color(0xFF047857),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.local_shipping_rounded, size: 18),
                              label: const Text('Kirim Pesanan Sekarang'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF047857),
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(46),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.check_circle_rounded, color: Color(0xFF047857), size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  status == OrderStatus.selesai
                                      ? 'Pesanan Selesai'
                                      : 'Pesanan Sedang Dikirim (${order.resi})',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF065F46)),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
