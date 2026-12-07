import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../utils/formatters.dart';
import 'add_product_view.dart';

class SellerProductsView extends StatelessWidget {
  const SellerProductsView({super.key});

  void _showEditDialog(BuildContext context, Product item) {
    final priceController = TextEditingController(text: '${item.harga}');
    final stockController = TextEditingController(text: '${item.stok}');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Ubah: ${item.nama}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              label: 'Kolom ubah harga produk dalam rupiah.',
              child: TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Harga Baru (Rp)',
                  prefixIcon: const Icon(Icons.payments_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Semantics(
              label: 'Kolom ubah jumlah stok barang.',
              child: TextField(
                controller: stockController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Jumlah Stok',
                  prefixIcon: const Icon(Icons.inventory_2_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final newPrice = int.tryParse(priceController.text.trim());
              final newStock = int.tryParse(stockController.text.trim());
              if (newPrice != null && newPrice > 0 && newStock != null && newStock >= 0) {
                final token = context.read<AuthProvider>().token;
                final productProvider = context.read<ProductProvider>();
                Navigator.pop(ctx);
                await productProvider.updateProductAsync(
                  item.id,
                  harga: newPrice,
                  stok: newStock,
                  token: token,
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Harga & stok "${item.nama}" diperbarui dan tersinkron ke Katalog.'),
                    backgroundColor: const Color(0xFF047857),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(100, 44)),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, Product item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Hapus Produk?'),
        content: Text('Apakah Anda yakin ingin menghapus "${item.nama}" dari katalog toko?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final token = context.read<AuthProvider>().token;
              final productProvider = context.read<ProductProvider>();
              Navigator.pop(ctx);
              await productProvider.deleteProductAsync(item.id, token: token);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('"${item.nama}" telah dihapus dari toko & katalog.'),
                  backgroundColor: Colors.red[700],
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[700],
              foregroundColor: Colors.white,
              minimumSize: const Size(90, 44),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final storeId = context.watch<AuthProvider>().sellerStore.id;
    final storeProducts = context.watch<ProductProvider>().productsByStore(storeId);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Semantics(
          label: 'Halaman Kelola Katalog Produk Toko Saya. Terdapat ${storeProducts.length} produk.',
          child: Text(
            'Produk Toko (${storeProducts.length})',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        actions: [
          Semantics(
            label: 'Tombol tambah produk baru lewat suara',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF0F766E), size: 28),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddProductView()),
                );
              },
            ),
          ),
        ],
      ),
      body: storeProducts.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: const BoxDecoration(color: Color(0xFFF1F5F9), shape: BoxShape.circle),
                      child: const Icon(Icons.inventory_2_outlined, size: 52, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 16),
                    const Text('Belum Ada Produk', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text(
                      'Tambahkan produk pertama Anda cukup dengan mendiktekan lewat suara.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const AddProductView()),
                        );
                      },
                      icon: const Icon(Icons.mic_rounded),
                      label: const Text('Tambah Produk via Suara'),
                      style: ElevatedButton.styleFrom(minimumSize: const Size(220, 50)),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: storeProducts.length,
              itemBuilder: (context, index) {
                final item = storeProducts[index];

                return Semantics(
                  label: 'Produk ${index + 1}: ${item.nama}. Kategori ${item.kategori}. '
                      'Harga ${item.hargaBaca}. Stok tersisa ${item.stok} buah.',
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0FDFA),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.inventory_2_outlined, size: 32, color: Color(0xFF0F766E)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.nama,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    formatRupiah(item.harga),
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF047857)),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          'Stok: ${item.stok}',
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(item.kategori, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Semantics(
                                label: 'Ubah harga dan stok untuk ${item.nama}',
                                button: true,
                                child: OutlinedButton.icon(
                                  onPressed: () => _showEditDialog(context, item),
                                  icon: const Icon(Icons.edit_outlined, size: 18),
                                  label: const Text('Ubah Harga/Stok'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF0F766E),
                                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                                    minimumSize: const Size(0, 44),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Semantics(
                              label: 'Hapus produk ${item.nama}',
                              button: true,
                              child: OutlinedButton.icon(
                                onPressed: () => _confirmDelete(context, item),
                                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                                label: const Text('Hapus'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red[700],
                                  side: BorderSide(color: Colors.red[200] ?? Colors.red),
                                  minimumSize: const Size(0, 44),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                          ],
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
