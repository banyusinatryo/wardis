import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';

class OrdersView extends StatefulWidget {
  const OrdersView({super.key});

  @override
  State<OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<OrdersView> {
  String _selectedStatus = 'Semua';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final token = context.read<AuthProvider>().token;
      context.read<OrderProvider>().fetchMyOrders(token);
    });
  }

  final List<String> _statuses = [
    'Semua',
    OrderStatus.menungguPembayaran.label,
    OrderStatus.diproses.label,
    OrderStatus.dikirim.label,
    OrderStatus.selesai.label,
  ];

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final filteredOrders = orderProvider.ordersByStatus(_selectedStatus);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Semantics(
          label: 'Halaman Riwayat dan Lacak Pesanan Saya',
          child: const Text(
            'Pesanan Saya',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _statuses.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final status = _statuses[index];
                  final isSelected = _selectedStatus == status;
                  return Semantics(
                    selected: isSelected,
                    button: true,
                    label: 'Filter status $status. ${isSelected ? "Sedang dipilih." : "Ketuk untuk menyaring."}',
                    child: InkWell(
                      onTap: () => setState(() => _selectedStatus = status),
                      borderRadius: BorderRadius.circular(20),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF0F766E) : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: isSelected ? Colors.white : const Color(0xFF475569),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          if (orderProvider.isLoading) const LinearProgressIndicator(minHeight: 3),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => orderProvider.fetchMyOrders(context.read<AuthProvider>().token),
              child: filteredOrders.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 80),
                        Center(
                          child: Semantics(
                            label: 'Belum ada pesanan dengan status $_selectedStatus.',
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: const BoxDecoration(color: Color(0xFFF1F5F9), shape: BoxShape.circle),
                                  child: const Icon(Icons.receipt_long_outlined, size: 48, color: Color(0xFF64748B)),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Belum Ada Pesanan',
                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Tidak ada pesanan dengan status "$_selectedStatus".',
                                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredOrders.length,
                      itemBuilder: (context, index) => _buildOrderCard(filteredOrders[index]),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    final statusLabel = order.statusPesanan.label;
    final statusColors = _getStatusColors(order.statusPesanan);

    return Semantics(
      excludeSemantics: true,
      label: 'Pesanan nomor ${order.id} dari toko ${order.primaryStoreName}. '
          'Produk: ${order.summaryProductName}, jumlah ${order.totalQuantity}. '
          'Total tagihan: ${order.totalBaca}. '
          'Metode pembayaran: ${order.metodePembayaran}. '
          'Status saat ini: $statusLabel.',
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
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.storefront_rounded, size: 18, color: Color(0xFF0F766E)),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          order.primaryStoreName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: statusColors['bg'], borderRadius: BorderRadius.circular(20)),
                  child: Text(
                    statusLabel,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: statusColors['text']),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('${order.id} • ${order.formattedTanggal}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: Color(0xFFF1F5F9))),
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.inventory_2_outlined, color: Color(0xFF475569), size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.summaryProductName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A))),
                      const SizedBox(height: 4),
                      Text('${order.totalQuantity} barang • ${order.metodePembayaran}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFF4F7FA), borderRadius: BorderRadius.circular(12)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Pembayaran', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      const SizedBox(height: 2),
                      Text(order.formattedTotal, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF047857))),
                    ],
                  ),
                  if (order.resi != '-')
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('No. Resi Kurir', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        const SizedBox(height: 2),
                        Text(order.resi, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F766E))),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, Color> _getStatusColors(OrderStatus status) {
    switch (status) {
      case OrderStatus.menungguPembayaran:
        return {'bg': const Color(0xFFFEF3C7), 'text': const Color(0xFF92400E)};
      case OrderStatus.diproses:
        return {'bg': const Color(0xFFF0FDFA), 'text': const Color(0xFF115E59)};
      case OrderStatus.dikirim:
        return {'bg': const Color(0xFFF3E8FF), 'text': const Color(0xFF6B21A8)};
      case OrderStatus.selesai:
        return {'bg': const Color(0xFFECFDF5), 'text': const Color(0xFF065F46)};
    }
  }
}
