import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/cart_item.dart';
import '../../providers/accessibility_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/formatters.dart';
import 'orders_view.dart';

class CheckoutView extends StatefulWidget {
  final List<CartItem> items;
  final bool fromCart;

  const CheckoutView({
    super.key,
    required this.items,
    this.fromCart = false,
  });

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  String _selectedPaymentMethod = 'va_bca';
  final int _shippingCost = 15000;
  String _alamatPengiriman = 'Jl. Merdeka No. 45, Kec. Sumur Bandung, Kota Bandung, 40111';
  bool _isSubmitting = false;

  final List<Map<String, dynamic>> _paymentMethods = [
    {
      'id': 'va_bca',
      'title': 'Virtual Account Bank (Midtrans)',
      'subtitle': 'BCA, BNI, BRI, atau Mandiri Virtual Account (Otomatis)',
      'icon': Icons.account_balance_rounded,
      'badge': 'Midtrans Sandbox',
    },
    {
      'id': 'ewallet',
      'title': 'E-Wallet / QRIS (Midtrans)',
      'subtitle': 'GoPay, ShopeePay, OVO, DANA, atau QRIS',
      'icon': Icons.qr_code_2_rounded,
      'badge': 'Midtrans Sandbox',
    },
    {
      'id': 'cod',
      'title': 'Bayar di Tempat (COD)',
      'subtitle': 'Bayar uang tunai langsung ke kurir saat paket tiba',
      'icon': Icons.payments_outlined,
      'badge': 'Ramah Tunanetra',
    },
  ];

  int get _subtotal => widget.items.fold(0, (sum, item) => sum + item.subtotal);
  int get _grandTotal => _subtotal + _shippingCost;

  void _editAddressDialog() {
    final controller = TextEditingController(text: _alamatPengiriman);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Ubah Alamat Pengiriman'),
        content: Semantics(
          label: 'Kolom ketik alamat lengkap pengiriman paket Anda.',
          child: TextField(
            controller: controller,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Masukkan jalan, nomor rumah, kecamatan, kota...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() => _alamatPengiriman = controller.text.trim());
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(90, 44)),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _processOrderAndShowConfirmation() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final selectedMethodObj = _paymentMethods.firstWhere((m) => m['id'] == _selectedPaymentMethod);
    final isCod = _selectedPaymentMethod == 'cod';

    final auth = context.read<AuthProvider>();
    final orderProvider = context.read<OrderProvider>();
    final cartProvider = context.read<CartProvider>();

    final newOrder = await orderProvider.createOrderAsync(
      userId: auth.currentUser?.id ?? 'guest',
      namaPembeli: auth.currentUser?.nama ?? 'Pembeli Tamu',
      kotaPembeli: 'Bandung',
      alamatPengiriman: _alamatPengiriman,
      items: widget.items,
      shippingCost: _shippingCost,
      metodePembayaran: selectedMethodObj['title'] as String,
      isCod: isCod,
      token: auth.token,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (widget.fromCart) {
      cartProvider.clearCart();
    }

    final displayTotal = newOrder.totalHarga;
    final resiInfo = newOrder.resi != '-' ? '\nNomor Resi: ${newOrder.resi}' : '';
    final summaryNote = isCod
        ? 'Siapkan uang tunai sebesar ${formatRupiah(displayTotal)} saat kurir mengantarkan paket Anda.$resiInfo'
        : 'Mode Simulasi Midtrans Sandbox: Transaksi via ${selectedMethodObj['title']} senilai ${formatRupiah(displayTotal)} telah dikonfirmasi.$resiInfo';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  label: isCod
                      ? 'Pesanan ${newOrder.id} COD Berhasil Dibuat. Total tagihan ${formatHargaBaca(_grandTotal)} dibayar saat kurir tiba.'
                      : 'Simulasi Midtrans Sandbox Berhasil untuk pesanan ${newOrder.id}. Pembayaran ${formatHargaBaca(_grandTotal)} via ${selectedMethodObj['title']} telah terverifikasi.',
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: Color(0xFFECFDF5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check_circle_rounded, color: Color(0xFF047857), size: 56),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isCod ? 'Pesanan COD Berhasil!' : 'Simulasi Pembayaran Berhasil!',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Nomor Pesanan: ${newOrder.id}\n\n$summaryNote',
                        style: const TextStyle(fontSize: 14, color: Color(0xFF64748B), height: 1.4),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Semantics(
                  label: 'Tombol lacak pesanan saya. Ketuk dua kali untuk melihat status pengiriman.',
                  button: true,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const OrdersView()),
                      );
                    },
                    icon: const Icon(Icons.local_shipping_outlined),
                    label: const Text('Lacak Pesanan Saya'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F766E),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  child: const Text('Kembali ke Katalog Utama', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Semantics(
          label: 'Halaman Checkout dan Pembayaran Pesanan',
          child: const Text('Checkout & Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section 1: Alamat Pengiriman
          Semantics(
            label: 'Alamat pengiriman saat ini: $_alamatPengiriman.',
            child: Container(
              padding: EdgeInsets.all(a11y.cardPadding),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.location_on_rounded, color: Color(0xFF0F766E), size: 20),
                          SizedBox(width: 8),
                          Text('Alamat Pengiriman', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ],
                      ),
                      Semantics(
                        label: 'Tombol ubah alamat pengiriman',
                        button: true,
                        child: TextButton(
                          onPressed: _editAddressDialog,
                          child: const Text('Ubah', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(_alamatPengiriman, style: const TextStyle(fontSize: 14, color: Color(0xFF475569), height: 1.4)),
                ],
              ),
            ),
          ),
          SizedBox(height: a11y.cardSpacing),

          // Section 2: Ringkasan Barang
          Container(
            padding: EdgeInsets.all(a11y.cardPadding),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.shopping_bag_outlined, color: Color(0xFF0F766E), size: 20),
                    SizedBox(width: 8),
                    Text('Rincian Barang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ],
                ),
                const Divider(height: 20, color: Color(0xFFF1F5F9)),
                ...widget.items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.inventory_2_outlined, color: Color(0xFF475569)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.product.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(height: 2),
                              Text('${item.product.namaToko} • ${item.quantity}x', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                            ],
                          ),
                        ),
                        Text(item.formattedSubtotal, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A))),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          SizedBox(height: a11y.cardSpacing),

          // Section 3: Metode Pembayaran
          const Text(
            'Metode Pembayaran',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 10),
          ..._paymentMethods.map((method) {
            final isSelected = _selectedPaymentMethod == method['id'];
            return Semantics(
              selected: isSelected,
              button: true,
              label: '${method['title']}. ${method['subtitle']}. ${isSelected ? "Terpilih." : "Ketuk dua kali untuk memilih."}',
              child: InkWell(
                onTap: () => setState(() => _selectedPaymentMethod = method['id'] as String),
                borderRadius: BorderRadius.circular(16),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: EdgeInsets.all(a11y.cardPadding),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFF0FDFA) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF0F766E) : const Color(0xFFE2E8F0),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF0F766E) : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          method['icon'] as IconData,
                          color: isSelected ? Colors.white : const Color(0xFF475569),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              method['title'] as String,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: isSelected ? const Color(0xFF0F766E) : const Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(method['subtitle'] as String, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                method['badge'] as String,
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF047857)),
                              ),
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
          }),
          const SizedBox(height: 10),

          // Section 4: Rincian Biaya
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Subtotal Produk', style: TextStyle(color: Color(0xFF64748B), fontSize: 14)),
                    Text(formatRupiah(_subtotal), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Ongkos Kirim (Reguler)', style: TextStyle(color: Color(0xFF64748B), fontSize: 14)),
                    Text(formatRupiah(_shippingCost), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  ],
                ),
                const Divider(height: 20, color: Color(0xFFF1F5F9)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Tagihan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(
                      formatRupiah(_grandTotal),
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF047857)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Semantics(
            label: 'Total pembayaran ${formatHargaBaca(_grandTotal)}. Ketuk dua kali untuk menyelesaikan pesanan dan membayar.',
            button: true,
            child: ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _processOrderAndShowConfirmation,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.lock_outline_rounded, size: 20),
              label: Text(_isSubmitting ? 'Memproses Pesanan...' : 'Bayar Sekarang (${formatRupiah(_grandTotal)})'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF047857),
                foregroundColor: Colors.white,
                minimumSize: Size.fromHeight(a11y.buttonHeight),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
