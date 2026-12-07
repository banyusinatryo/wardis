import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/store.dart';
import '../models/user.dart';
import 'storage_service.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isNetworkError;

  ApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
  });

  @override
  String toString() => message;
}

class ApiService {
  static const Duration _timeout = Duration(seconds: 6);
  static String? _customUrl;

  static String get defaultBaseUrl {
    const envUrl = String.fromEnvironment('API_URL', defaultValue: '');
    if (envUrl.isNotEmpty) return envUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  static String get baseUrl =>
      (_customUrl != null && _customUrl!.isNotEmpty) ? _customUrl! : defaultBaseUrl;

  static Future<void> loadCustomBaseUrl() async {
    _customUrl = await StorageService.getCustomBaseUrl();
  }

  static Future<void> setCustomBaseUrl(String url) async {
    final cleaned = url.trim().replaceAll(RegExp(r'/+$'), '');
    _customUrl = cleaned.isEmpty ? null : cleaned;
    await StorageService.saveCustomBaseUrl(cleaned);
  }

  static Map<String, String> _headers({String? token}) {
    final map = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      map['Authorization'] = 'Bearer $token';
    }
    return map;
  }

  static Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    String? token,
    Map<String, dynamic>? body,
    Map<String, String>? queryParams,
  }) async {
    var uri = Uri.parse('$baseUrl$path');
    if (queryParams != null && queryParams.isNotEmpty) {
      uri = uri.replace(queryParameters: queryParams);
    }

    try {
      http.Response response;
      final headers = _headers(token: token);

      switch (method) {
        case 'GET':
          response = await http.get(uri, headers: headers).timeout(_timeout);
          break;
        case 'POST':
          response = await http
              .post(uri, headers: headers, body: body != null ? jsonEncode(body) : null)
              .timeout(_timeout);
          break;
        case 'PUT':
          response = await http
              .put(uri, headers: headers, body: body != null ? jsonEncode(body) : null)
              .timeout(_timeout);
          break;
        case 'PATCH':
          response = await http
              .patch(uri, headers: headers, body: body != null ? jsonEncode(body) : null)
              .timeout(_timeout);
          break;
        case 'DELETE':
          response = await http.delete(uri, headers: headers).timeout(_timeout);
          break;
        default:
          throw ApiException('Metode HTTP tidak didukung: $method');
      }

      Map<String, dynamic> decoded = {};
      if (response.body.isNotEmpty) {
        final raw = jsonDecode(response.body);
        if (raw is Map<String, dynamic>) {
          decoded = raw;
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      final msg = decoded['message']?.toString() ??
          'Permintaan gagal dengan kode ${response.statusCode}.';
      throw ApiException(msg, statusCode: response.statusCode);
    } on TimeoutException {
      throw ApiException(
        'Koneksi ke server habis waktu (timeout). Pastikan backend berjalan di $baseUrl.',
        isNetworkError: true,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        'Tidak dapat terhubung ke server backend ($baseUrl).',
        isNetworkError: true,
      );
    }
  }

  /// Cek status server API
  static Future<bool> checkHealth() async {
    try {
      final res = await _request('GET', '/health');
      return res['status'] == 'healthy';
    } catch (_) {
      return false;
    }
  }

  // =========================================================================
  // 1. AUTENTIKASI & PROFIL
  // =========================================================================
  static Future<({UserModel user, StoreModel? store, String token})> login({
    required String email,
    required String password,
  }) async {
    final res = await _request('POST', '/auth/login', body: {
      'email': email.trim(),
      'password': password.trim(),
    });

    final data = res['data'] as Map<String, dynamic>;
    final token = (data['token'] ?? '').toString();
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>).copyWith(token: token);
    final storeJson = data['store'] as Map<String, dynamic>?;
    final store = storeJson != null ? StoreModel.fromJson(storeJson) : null;

    return (user: user, store: store, token: token);
  }

  static Future<({UserModel user, StoreModel? store, String token})> register({
    required String nama,
    required String email,
    required String password,
    required UserRole role,
    required String noHp,
    String? namaToko,
    String? jenisDisabilitas,
    String? alamatToko,
    String? kota,
    String? deskripsiToko,
    String? fotoToko,
  }) async {
    final res = await _request('POST', '/auth/register', body: {
      'nama': nama.trim(),
      'email': email.trim(),
      'password': password.trim(),
      'role': role.name,
      'no_hp': noHp.trim(),
      if (role == UserRole.penjual) ...{
        'nama_toko': ?namaToko?.trim(),
        'jenis_disabilitas': ?jenisDisabilitas?.trim(),
        'alamat_toko': ?alamatToko?.trim(),
        'kota': ?kota?.trim(),
        'deskripsi_toko': ?deskripsiToko?.trim(),
        'foto_toko': ?fotoToko,
      },
    });

    final data = res['data'] as Map<String, dynamic>;
    final token = (data['token'] ?? '').toString();
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>).copyWith(token: token);
    final storeJson = data['store'] as Map<String, dynamic>?;
    final store = storeJson != null ? StoreModel.fromJson(storeJson) : null;

    return (user: user, store: store, token: token);
  }

  static Future<({UserModel user, StoreModel? store})> getProfile(String token) async {
    final res = await _request('GET', '/auth/profile', token: token);
    final data = res['data'] as Map<String, dynamic>;
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>).copyWith(token: token);
    final storeJson = data['store'] as Map<String, dynamic>?;
    final store = storeJson != null ? StoreModel.fromJson(storeJson) : null;
    return (user: user, store: store);
  }

  // =========================================================================
  // 2. PRODUK & KATALOG
  // =========================================================================
  static Future<List<Product>> getProducts({
    String? search,
    String? category,
    String? storeId,
  }) async {
    final query = <String, String>{};
    if (search != null && search.trim().isNotEmpty) query['search'] = search.trim();
    if (category != null && category.isNotEmpty && category != 'Semua') query['category'] = category;
    if (storeId != null && storeId.isNotEmpty) query['store_id'] = storeId;

    final res = await _request('GET', '/products', queryParams: query);
    final list = (res['data'] as List<dynamic>?) ?? [];
    return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<Product> createProduct({
    required String token,
    required String nama,
    required int harga,
    required String deskripsi,
    required int stok,
    required String kategori,
    required StoreModel store,
  }) async {
    final res = await _request(
      'POST',
      '/products',
      token: token,
      body: {
        'nama': nama.trim(),
        'kategori': kategori,
        'harga': harga,
        'deskripsi': deskripsi.trim(),
        'stok': stok,
      },
    );
    final data = res['data'] as Map<String, dynamic>;
    return Product.fromJson(data).copyWith(
      namaToko: store.namaToko,
      jenisDisabilitasToko: store.jenisDisabilitas,
      kotaToko: store.kota,
    );
  }

  static Future<Product> updateProduct({
    required String token,
    required String productId,
    int? harga,
    int? stok,
  }) async {
    final body = <String, dynamic>{};
    if (harga != null) body['harga'] = harga;
    if (stok != null) body['stok'] = stok;

    final res = await _request('PUT', '/products/$productId', token: token, body: body);
    return Product.fromJson(res['data'] as Map<String, dynamic>);
  }

  static Future<void> deleteProduct({
    required String token,
    required String productId,
  }) async {
    await _request('DELETE', '/products/$productId', token: token);
  }

  // =========================================================================
  // 3. TOKO DISABILITAS
  // =========================================================================
  static Future<StoreModel> updateStoreProfile({
    required String token,
    required String namaToko,
    required String jenisDisabilitas,
    required String alamatToko,
    String? kota,
    String? deskripsiToko,
    String? fotoToko,
  }) async {
    final res = await _request(
      'PUT',
      '/stores/profile',
      token: token,
      body: {
        'namaToko': namaToko.trim(),
        'jenisDisabilitas': jenisDisabilitas.trim(),
        'alamatToko': alamatToko.trim(),
        'kota': ?kota?.trim(),
        'deskripsiToko': ?deskripsiToko?.trim(),
        'fotoToko': ?fotoToko,
      },
    );
    return StoreModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  // =========================================================================
  // 4. PESANAN & CHECKOUT
  // =========================================================================
  static Future<({String orderId, String nomorResi, String snapToken, int grandTotal})> createOrder({
    required String token,
    required List<CartItem> items,
    required String alamatPengiriman,
    required String metodePembayaran,
    String statusPesanan = 'Diproses',
    String catatan = '',
  }) async {
    final res = await _request(
      'POST',
      '/orders',
      token: token,
      body: {
        'items': items
            .map((e) => {
                  'productId': e.product.id,
                  'quantity': e.quantity,
                })
            .toList(),
        'alamatPengiriman': alamatPengiriman,
        'metodePembayaran': metodePembayaran,
        'statusPesanan': statusPesanan,
        'catatan': catatan,
      },
    );

    final data = res['data'] as Map<String, dynamic>;
    return (
      orderId: (data['orderId'] ?? '').toString(),
      nomorResi: (data['nomorResi'] ?? '-').toString(),
      snapToken: (data['snapToken'] ?? '').toString(),
      grandTotal: int.tryParse((data['grandTotal'] ?? 0).toString()) ?? 0,
    );
  }

  static Future<List<OrderModel>> getMyOrders(String token) async {
    final res = await _request('GET', '/orders/my-orders', token: token);
    final list = (res['data'] as List<dynamic>?) ?? [];
    return list.map((e) => OrderModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<List<OrderModel>> getSellerOrders(String token) async {
    final res = await _request('GET', '/orders/seller-orders', token: token);
    final list = (res['data'] as List<dynamic>?) ?? [];
    return list.map((e) => OrderModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<void> updateOrderStatus({
    required String token,
    required String orderId,
    required String statusLabel,
    String? nomorResi,
  }) async {
    await _request(
      'PATCH',
      '/orders/$orderId/status',
      token: token,
      body: {
        'status': statusLabel,
        'nomorResi': ?nomorResi,
      },
    );
  }
}
