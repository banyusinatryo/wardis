import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/cart_item.dart';
import '../../models/product.dart';
import '../../providers/accessibility_provider.dart';
import '../../providers/cart_provider.dart';
import 'cart_view.dart';
import 'checkout_view.dart';

class ProductDetailView extends StatefulWidget {
  final Product product;

  const ProductDetailView({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<ProductDetailView> {
  int _quantity = 1;

  IconData _getCategoryIcon(String kategori) {
    switch (kategori) {
      case 'Pakaian & Sepatu':
        return Icons.checkroom;
      case 'Kerajinan & Tas':
        return Icons.backpack_outlined;
      case 'Alat Bantu':
        return Icons.accessibility_new;
      case 'Kuliner UMKM':
        return Icons.bakery_dining;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final a11y = context.watch<AccessibilityProvider>();
    final cartCount = context.watch<CartProvider>().totalCount;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Semantics(
          label: 'Halaman Detail Produk: ${p.nama}',
          child: const Text(
            'Detail Produk',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        actions: [
          Semantics(
            label: 'Tombol buka keranjang belanja. Saat ini ada $cartCount barang.',
            button: true,
            child: Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_bag_outlined),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CartView()),
                    );
                  },
                ),
                if (cartCount > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFFB91C1C),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$cartCount',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          // Area Gambar / Ilustrasi Produk
          Semantics(
            label: 'Foto produk ${p.nama} kategori ${p.kategori}',
            child: Container(
              height: a11y.isPictogramMode ? 240 : 210,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFF0FDFA),
                    const Color(0xFFCCFBF1).withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F766E).withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    _getCategoryIcon(p.kategori),
                    size: a11y.isPictogramMode ? 88 : 72,
                    color: const Color(0xFF0F766E),
                  ),
                ),
              ),
            ),
          ),

          // Konten Utama
          Padding(
            padding: EdgeInsets.all(a11y.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kategori & Rating
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDFA),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        p.kategori,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F766E),
                        ),
                      ),
                    ),
                    Semantics(
                      label: 'Penilaian produk ${p.rating} bintang, terjual ${p.terjual} buah.',
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Color(0xFFB45309), size: 20),
                          const SizedBox(width: 4),
                          Text('${p.rating}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text(' (${p.terjual} terjual)', style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Nama, Harga & Stok
                Semantics(
                  label: 'Nama produk: ${p.nama}. Harga satuan: ${p.hargaBaca}. Stok tersisa ${p.stok}.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.nama,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            p.formattedPrice,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF047857),
                            ),
                          ),
                          Text(
                            'Stok: ${p.stok}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Kartu Informasi Toko Disabilitas
                Semantics(
                  label: 'Informasi penjual: ${p.namaToko}, ${p.jenisDisabilitasToko}, berlokasi di ${p.kotaToko}. Toko Terverifikasi.',
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDFA),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.store_rounded, color: Color(0xFF0F766E), size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      p.namaToko,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.verified, color: Color(0xFF4338CA), size: 16),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${p.jenisDisabilitasToko} • ${p.kotaToko}',
                                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Deskripsi Lengkap (disembunyikan jika Mode Piktogram untuk kurangi cognitive load)
                if (a11y.showDenseDescription) ...[
                  Semantics(
                    label: 'Deskripsi produk: ${p.deskripsi}',
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Deskripsi Produk',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            p.deskripsi,
                            style: const TextStyle(fontSize: 15, color: Color(0xFF475569), height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Pilih Jumlah Pembelian (Target sentuh adaptif)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Jumlah Pembelian',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      Row(
                        children: [
                          Semantics(
                            label: 'Kurangi jumlah pembelian. Saat ini $_quantity.',
                            button: true,
                            child: IconButton.filledTonal(
                              onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                              icon: Icon(Icons.remove, size: a11y.isWideTouchMode ? 26 : 20),
                              constraints: BoxConstraints(
                                minWidth: a11y.isWideTouchMode ? 52 : 42,
                                minHeight: a11y.isWideTouchMode ? 52 : 42,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              '$_quantity',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Semantics(
                            label: 'Tambah jumlah pembelian. Saat ini $_quantity.',
                            button: true,
                            child: IconButton.filledTonal(
                              onPressed: _quantity < p.stok ? () => setState(() => _quantity++) : null,
                              icon: Icon(Icons.add, size: a11y.isWideTouchMode ? 26 : 20),
                              constraints: BoxConstraints(
                                minWidth: a11y.isWideTouchMode ? 52 : 42,
                                minHeight: a11y.isWideTouchMode ? 52 : 42,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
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
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  label: 'Tombol masukkan $_quantity ${p.nama} ke keranjang belanja.',
                  button: true,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      context.read<CartProvider>().addToCart(p, quantity: _quantity);
                      final messenger = ScaffoldMessenger.of(context);
                      messenger.clearSnackBars();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('$_quantity ${p.nama} ditambahkan ke keranjang!'),
                          backgroundColor: const Color(0xFF0F766E),
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add_shopping_cart_rounded, size: 20),
                    label: const Text('Keranjang'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0F766E),
                      side: const BorderSide(color: Color(0xFF0F766E), width: 1.5),
                      minimumSize: Size.fromHeight(a11y.buttonHeight),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  label: 'Tombol beli langsung $_quantity ${p.nama}. Ketuk dua kali untuk menuju checkout.',
                  button: true,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CheckoutView(
                            items: [CartItem(product: p, quantity: _quantity)],
                            fromCart: false,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.flash_on_rounded, size: 20),
                    label: const Text('Beli Sekarang'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF047857),
                      foregroundColor: Colors.white,
                      minimumSize: Size.fromHeight(a11y.buttonHeight),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
