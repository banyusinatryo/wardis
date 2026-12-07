import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/store.dart';
import '../services/api_service.dart';
import '../utils/formatters.dart';

class ProductProvider extends ChangeNotifier {
  final List<Product> _products = List.from(dummyProducts);
  String _searchFilter = '';
  String _selectedCategory = 'Semua';
  bool _isLoading = false;
  bool _isOnline = false;
  String? _errorMessage;

  List<Product> get allProducts => List.unmodifiable(_products);
  String get searchFilter => _searchFilter;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  bool get isOnline => _isOnline;
  String? get errorMessage => _errorMessage;

  List<Product> get filteredProducts {
    return _products.where((p) {
      final query = _searchFilter.toLowerCase();
      final matchesSearch = query.isEmpty ||
          p.nama.toLowerCase().contains(query) ||
          p.namaToko.toLowerCase().contains(query) ||
          p.deskripsi.toLowerCase().contains(query) ||
          p.kotaToko.toLowerCase().contains(query);

      final matchesCategory = _selectedCategory == 'Semua' || p.kategori == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  List<Product> productsByStore(String storeId) {
    return _products.where((p) => p.storeId == storeId).toList();
  }

  void setSearchFilter(String query) {
    _searchFilter = query.trim();
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void clearFilters() {
    _searchFilter = '';
    _selectedCategory = 'Semua';
    notifyListeners();
  }

  /// Mengambil daftar produk terbaru dari Backend REST API.
  Future<void> fetchProducts({bool showLoading = true}) async {
    if (showLoading) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final serverProducts = await ApiService.getProducts();
      _products
        ..clear()
        ..addAll(serverProducts);
      _isOnline = true;
      _errorMessage = null;
    } on ApiException catch (e) {
      _isOnline = false;
      _errorMessage = e.message;
      // Pertahankan data fallback lokal agar katalog tetap dapat diakses saat offline
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menambahkan produk baru ke Backend API (dengan fallback lokal bila offline).
  Future<bool> addProductAsync({
    required String nama,
    required int harga,
    required String deskripsi,
    required int stok,
    required String kategori,
    required StoreModel store,
    String? token,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final hasValidToken = token != null && token.isNotEmpty && !token.startsWith('offline_');
    if (hasValidToken) {
      try {
        final created = await ApiService.createProduct(
          token: token,
          nama: nama,
          harga: harga,
          deskripsi: deskripsi,
          stok: stok,
          kategori: kategori,
          store: store,
        );
        _products.insert(0, created);
        _isOnline = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } on ApiException catch (e) {
        if (!e.isNetworkError) {
          _errorMessage = e.message;
          _isLoading = false;
          notifyListeners();
          return false;
        }
      }
    }

    // Fallback offline
    final newProduct = Product(
      id: 'p_${DateTime.now().millisecondsSinceEpoch}',
      storeId: store.id,
      nama: nama.trim(),
      harga: harga,
      hargaBaca: formatHargaBaca(harga),
      deskripsi: deskripsi.trim(),
      stok: stok,
      namaToko: store.namaToko,
      jenisDisabilitasToko: store.jenisDisabilitas,
      kotaToko: store.kota,
      kategori: kategori,
      rating: 5.0,
      terjual: 0,
    );
    _products.insert(0, newProduct);
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> updateProductAsync(
    String productId, {
    int? harga,
    int? stok,
    String? token,
  }) async {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index == -1) return false;

    final hasValidToken = token != null && token.isNotEmpty && !token.startsWith('offline_');
    if (hasValidToken) {
      try {
        await ApiService.updateProduct(
          token: token,
          productId: productId,
          harga: harga,
          stok: stok,
        );
      } on ApiException catch (e) {
        if (!e.isNetworkError) {
          _errorMessage = e.message;
          notifyListeners();
          return false;
        }
      }
    }

    _products[index] = _products[index].copyWith(
      harga: harga,
      stok: stok,
    );
    notifyListeners();
    return true;
  }

  Future<bool> deleteProductAsync(String productId, {String? token}) async {
    final hasValidToken = token != null && token.isNotEmpty && !token.startsWith('offline_');
    if (hasValidToken) {
      try {
        await ApiService.deleteProduct(token: token, productId: productId);
      } on ApiException catch (e) {
        if (!e.isNetworkError) {
          _errorMessage = e.message;
          notifyListeners();
          return false;
        }
      }
    }

    _products.removeWhere((p) => p.id == productId);
    notifyListeners();
    return true;
  }
}
