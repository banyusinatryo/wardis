import 'package:flutter/material.dart';
import '../models/store.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final List<UserModel> _users = List.from(dummyUsers);
  UserModel? _currentUser;
  StoreModel _sellerStore = defaultSellerStore;
  String? _token;
  bool _isLoading = false;
  bool _isOnlineSession = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  String? get token => _token ?? _currentUser?.token;
  bool get isLoggedIn => _currentUser != null;
  bool get isSeller => _currentUser?.role == UserRole.penjual;
  bool get isLoading => _isLoading;
  bool get isOnlineSession => _isOnlineSession;
  String? get errorMessage => _errorMessage;
  StoreModel get sellerStore => _sellerStore;

  /// Muat ulang sesi tersimpan dari SharedPreferences saat aplikasi dibuka.
  Future<void> loadSession() async {
    await ApiService.loadCustomBaseUrl();
    final savedToken = await StorageService.getToken();
    final savedUser = await StorageService.getSavedUser();
    final savedStore = await StorageService.getSavedStore();

    if (savedUser != null) {
      _currentUser = savedUser;
      _token = savedToken;
      _isOnlineSession = savedToken != null && savedToken.isNotEmpty && !savedToken.startsWith('offline_');
      if (savedStore != null) {
        _sellerStore = savedStore;
      }
      notifyListeners();

      // Sinkronisasi profil terbaru (termasuk status verifikasi toko dari Web Admin)
      if (_isOnlineSession && _token != null) {
        try {
          final profile = await ApiService.getProfile(_token!);
          _currentUser = profile.user;
          if (profile.store != null) {
            _sellerStore = profile.store!;
          }
          await StorageService.saveSession(
            token: _token!,
            user: _currentUser!,
            store: profile.store,
          );
          notifyListeners();
        } catch (_) {
          // Abaikan jika sedang offline; tetap gunakan sesi tersimpan
        }
      }
    }
  }

  /// Login ke Backend API (dengan fallback akun dummy lokal bila server offline).
  Future<UserModel?> loginAsync(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await ApiService.login(email: email, password: password);
      _currentUser = result.user;
      _token = result.token;
      _isOnlineSession = true;
      if (result.store != null) {
        _sellerStore = result.store!;
      }

      await StorageService.saveSession(
        token: result.token,
        user: result.user,
        store: result.store,
      );
      _isLoading = false;
      notifyListeners();
      return _currentUser;
    } on ApiException catch (e) {
      if (!e.isNetworkError) {
        _errorMessage = e.message;
        _isLoading = false;
        notifyListeners();
        return null;
      }

      // Fallback mode offline jika server backend belum dijalankan
      final localUser = _loginLocalFallback(email, password);
      if (localUser != null) {
        _currentUser = localUser;
        _token = null;
        _isOnlineSession = false;
        if (localUser.role == UserRole.penjual) {
          _sellerStore = _sellerStore.copyWith(userId: localUser.id);
        }
        await StorageService.saveSession(
          token: 'offline_${localUser.id}',
          user: localUser,
          store: localUser.role == UserRole.penjual ? _sellerStore : null,
        );
        _isLoading = false;
        notifyListeners();
        return _currentUser;
      }

      _errorMessage = 'Server backend tidak aktif dan email/kata sandi tidak cocok dengan akun demo lokal.';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  UserModel? _loginLocalFallback(String email, String password) {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedPass = password.trim();
    final index = _users.indexWhere(
      (u) => u.email.toLowerCase() == normalizedEmail && u.password == trimmedPass,
    );
    return index == -1 ? null : _users[index];
  }

  /// Login cepat akun demo (otomatis terhubung ke akun seeder backend jika server aktif).
  Future<UserModel> loginDemo({required bool asSeller}) async {
    final demoEmail = asSeller ? 'budi@disabilitas.id' : 'pembeli@wardis.id';
    final demoPass = asSeller ? 'penjual123' : 'pembeli123';

    final backendUser = await loginAsync(demoEmail, demoPass);
    if (backendUser != null) return backendUser;

    // Fallback ke dummyUsers lokal jika server sedang tidak jalan
    final fallbackUser = dummyUsers[asSeller ? 1 : 0];
    loginDirect(fallbackUser);
    return fallbackUser;
  }

  void loginDirect(UserModel user) {
    _currentUser = user;
    _token = user.token;
    _isOnlineSession = false;
    if (user.role == UserRole.penjual) {
      _sellerStore = _sellerStore.copyWith(userId: user.id);
    }
    StorageService.saveSession(
      token: 'offline_${user.id}',
      user: user,
      store: user.role == UserRole.penjual ? _sellerStore : null,
    );
    notifyListeners();
  }

  /// Pendaftaran akun baru ke Backend API (dengan fallback lokal bila server offline).
  Future<UserModel?> registerAsync({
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
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await ApiService.register(
        nama: nama,
        email: email,
        password: password,
        role: role,
        noHp: noHp,
        namaToko: namaToko,
        jenisDisabilitas: jenisDisabilitas,
        alamatToko: alamatToko,
        kota: kota,
        deskripsiToko: deskripsiToko,
        fotoToko: fotoToko,
      );

      _currentUser = result.user;
      _token = result.token;
      _isOnlineSession = true;
      if (result.store != null) {
        _sellerStore = result.store!;
      }

      await StorageService.saveSession(
        token: result.token,
        user: result.user,
        store: result.store,
      );
      _isLoading = false;
      notifyListeners();
      return _currentUser;
    } on ApiException catch (e) {
      if (!e.isNetworkError) {
        _errorMessage = e.message;
        _isLoading = false;
        notifyListeners();
        return null;
      }

      // Fallback offline
      final newUser = UserModel(
        id: 'u_${DateTime.now().millisecondsSinceEpoch}',
        nama: nama.trim(),
        email: email.trim(),
        password: password.trim(),
        role: role,
        noHp: noHp.trim(),
      );

      _users.add(newUser);
      _currentUser = newUser;
      _token = null;
      _isOnlineSession = false;

      if (role == UserRole.penjual) {
        _sellerStore = StoreModel(
          id: 's_${DateTime.now().millisecondsSinceEpoch}',
          userId: newUser.id,
          namaToko: (namaToko != null && namaToko.trim().isNotEmpty) ? namaToko.trim() : 'Toko ${newUser.nama}',
          alamatToko: (alamatToko != null && alamatToko.trim().isNotEmpty) ? alamatToko.trim() : 'Alamat toko belum dilengkapi',
          jenisDisabilitas: (jenisDisabilitas != null && jenisDisabilitas.trim().isNotEmpty) ? jenisDisabilitas.trim() : 'Tunanetra',
          kota: (kota != null && kota.trim().isNotEmpty) ? kota.trim() : 'Indonesia',
          deskripsiToko: deskripsiToko?.trim() ?? '',
          fotoToko: fotoToko,
          isVerified: false,
        );
      }

      await StorageService.saveSession(
        token: 'offline_${newUser.id}',
        user: newUser,
        store: role == UserRole.penjual ? _sellerStore : null,
      );
      _isLoading = false;
      notifyListeners();
      return newUser;
    }
  }

  /// Memperbarui profil toko ke Backend API dan menyimpannya secara lokal.
  Future<bool> updateStoreProfileAsync({
    required String namaToko,
    required String jenisDisabilitas,
    required String alamatToko,
    String? kota,
    String? deskripsiToko,
    String? fotoToko,
    bool clearFotoToko = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final effectiveFoto = clearFotoToko ? '' : fotoToko;

    try {
      if (_isOnlineSession && token != null && token!.isNotEmpty) {
        final updatedStore = await ApiService.updateStoreProfile(
          token: token!,
          namaToko: namaToko,
          jenisDisabilitas: jenisDisabilitas,
          alamatToko: alamatToko,
          kota: kota,
          deskripsiToko: deskripsiToko,
          fotoToko: effectiveFoto,
        );
        _sellerStore = updatedStore;
      } else {
        _sellerStore = _sellerStore.copyWith(
          namaToko: namaToko.trim(),
          jenisDisabilitas: jenisDisabilitas.trim(),
          alamatToko: alamatToko.trim(),
          kota: kota?.trim(),
          deskripsiToko: deskripsiToko?.trim(),
          fotoToko: fotoToko,
          clearFotoToko: clearFotoToko,
        );
      }
      await StorageService.saveSellerStore(_sellerStore);
      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      if (e.isNetworkError) {
        _sellerStore = _sellerStore.copyWith(
          namaToko: namaToko.trim(),
          jenisDisabilitas: jenisDisabilitas.trim(),
          alamatToko: alamatToko.trim(),
          kota: kota?.trim(),
          deskripsiToko: deskripsiToko?.trim(),
          fotoToko: fotoToko,
          clearFotoToko: clearFotoToko,
        );
        await StorageService.saveSellerStore(_sellerStore);
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _errorMessage = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    _token = null;
    _isOnlineSession = false;
    _sellerStore = defaultSellerStore;
    _errorMessage = null;
    await StorageService.clearSession();
    notifyListeners();
  }
}
