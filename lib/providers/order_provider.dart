import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../services/api_service.dart';
import '../utils/formatters.dart';

class OrderProvider extends ChangeNotifier {
  final List<OrderModel> _orders = List.from(dummyOrders);
  bool _isLoading = false;
  String? _errorMessage;

  List<OrderModel> get allOrders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<OrderModel> ordersByStatus(String statusLabel) {
    if (statusLabel == 'Semua') return allOrders;
    return _orders.where((o) => o.statusPesanan.label == statusLabel).toList();
  }

  List<OrderModel> ordersForStore(String storeId) {
    return _orders.where((o) => o.items.any((item) => item.storeId == storeId)).toList();
  }

  int pendingOrdersCountForStore(String storeId) {
    return ordersForStore(storeId)
        .where((o) => o.statusPesanan == OrderStatus.menungguPembayaran || o.statusPesanan == OrderStatus.diproses)
        .length;
  }

  List<OrderModel> completedOrPaidOrdersForStore(String storeId) {
    return ordersForStore(storeId)
        .where((o) => o.statusPesanan == OrderStatus.selesai || o.statusPesanan == OrderStatus.dikirim || o.statusPesanan == OrderStatus.diproses)
        .toList();
  }

  int totalEarningsForStore(String storeId) {
    int total = 0;
    for (final order in completedOrPaidOrdersForStore(storeId)) {
      for (final detail in order.items) {
        if (detail.storeId == storeId) {
          total += detail.subtotal;
        }
      }
    }
    return total;
  }

  String formattedEarningsForStore(String storeId) => formatRupiah(totalEarningsForStore(storeId));

  /// Mengambil riwayat pesanan pembeli dari Backend API.
  Future<void> fetchMyOrders(String? token) async {
    if (token == null || token.isEmpty || token.startsWith('offline_')) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final serverOrders = await ApiService.getMyOrders(token);
      _orders
        ..clear()
        ..addAll(serverOrders);
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mengambil pesanan masuk untuk toko penjual dari Backend API.
  Future<void> fetchSellerOrders(String? token) async {
    if (token == null || token.isEmpty || token.startsWith('offline_')) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final sellerOrders = await ApiService.getSellerOrders(token);
      for (final sOrd in sellerOrders) {
        final idx = _orders.indexWhere((o) => o.id == sOrd.id);
        if (idx != -1) {
          _orders[idx] = sOrd;
        } else {
          _orders.insert(0, sOrd);
        }
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Membuat pesanan baru dan mengirimkannya ke Backend API (jika online).
  Future<OrderModel> createOrderAsync({
    required String userId,
    required String namaPembeli,
    required String kotaPembeli,
    required String alamatPengiriman,
    required List<CartItem> items,
    required int shippingCost,
    required String metodePembayaran,
    required bool isCod,
    String? token,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    String orderId = 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
    String nomorResi = '-';
    final subtotal = items.fold(0, (sum, item) => sum + item.subtotal);
    int totalHarga = subtotal + shippingCost;

    final hasValidToken = token != null && token.isNotEmpty && !token.startsWith('offline_');
    if (hasValidToken) {
      try {
        final res = await ApiService.createOrder(
          token: token,
          items: items,
          alamatPengiriman: alamatPengiriman,
          metodePembayaran: metodePembayaran,
          statusPesanan: 'Diproses',
        );
        orderId = res.orderId;
        nomorResi = res.nomorResi;
        totalHarga = res.grandTotal;
      } on ApiException catch (e) {
        _errorMessage = e.message;
        // Tetap lanjut fallback lokal agar checkout simulasi tetap lancar
      }
    }

    final orderDetails = items.asMap().entries.map((entry) {
      final idx = entry.key;
      final cartItem = entry.value;
      return OrderDetailModel(
        id: 'od_${orderId}_$idx',
        orderId: orderId,
        productId: cartItem.product.id,
        storeId: cartItem.product.storeId,
        namaProduk: cartItem.product.nama,
        namaToko: cartItem.product.namaToko,
        jumlahBarang: cartItem.quantity,
        hargaSatuan: cartItem.product.harga,
      );
    }).toList();

    final newOrder = OrderModel(
      id: orderId,
      userId: userId,
      namaPembeli: namaPembeli,
      kotaPembeli: kotaPembeli,
      alamatPengiriman: alamatPengiriman,
      items: orderDetails,
      totalHarga: totalHarga,
      statusPesanan: OrderStatus.diproses,
      metodePembayaran: metodePembayaran,
      resi: nomorResi,
      tanggal: DateTime.now(),
    );

    _orders.insert(0, newOrder);
    _isLoading = false;
    notifyListeners();
    return newOrder;
  }

  Future<bool> updateOrderStatusAsync(
    String orderId,
    OrderStatus nextStatus, {
    String? resi,
    String? token,
  }) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return false;

    final nextResi = resi ??
        (nextStatus == OrderStatus.dikirim
            ? (_orders[index].resi != '-' ? _orders[index].resi : 'WRD-${orderId.replaceAll(RegExp(r'[^0-9]'), '')}')
            : null);

    final hasValidToken = token != null && token.isNotEmpty && !token.startsWith('offline_');
    if (hasValidToken) {
      try {
        await ApiService.updateOrderStatus(
          token: token,
          orderId: orderId,
          statusLabel: nextStatus.label,
          nomorResi: nextResi,
        );
      } on ApiException catch (e) {
        if (!e.isNetworkError) {
          _errorMessage = e.message;
          notifyListeners();
          return false;
        }
      }
    }

    _orders[index] = _orders[index].copyWith(
      statusPesanan: nextStatus,
      resi: nextResi,
    );
    notifyListeners();
    return true;
  }
}
