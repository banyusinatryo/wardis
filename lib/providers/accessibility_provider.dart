import 'package:flutter/material.dart';
import '../services/storage_service.dart';

enum AccessibilityMode {
  audio,
  piktogram,
  sentuh,
}

class AccessibilityProvider extends ChangeNotifier {
  AccessibilityMode _mode = AccessibilityMode.audio;

  AccessibilityMode get mode => _mode;

  bool get isAudioMode => _mode == AccessibilityMode.audio;
  bool get isPictogramMode => _mode == AccessibilityMode.piktogram;
  bool get isWideTouchMode => _mode == AccessibilityMode.sentuh;

  String get modeId => _mode.name;

  String get modeLabel {
    switch (_mode) {
      case AccessibilityMode.audio:
        return 'Mode Audio TalkBack (Tunanetra Total)';
      case AccessibilityMode.piktogram:
        return 'Mode Ringkas (Low Vision)';
      case AccessibilityMode.sentuh:
        return 'Mode Tombol Besar (Low Vision)';
    }
  }

  /// Tinggi tombol adaptif: diperbesar di Mode Sentuh Luas agar mudah ditekan.
  double get buttonHeight {
    switch (_mode) {
      case AccessibilityMode.sentuh:
        return 66.0;
      case AccessibilityMode.piktogram:
        return 58.0;
      case AccessibilityMode.audio:
        return 52.0;
    }
  }

  /// Ukuran ikon adaptif: lebih besar di Mode Piktogram untuk pemahaman visual cepat.
  double get productIconSize {
    switch (_mode) {
      case AccessibilityMode.piktogram:
        return 48.0;
      case AccessibilityMode.sentuh:
        return 42.0;
      case AccessibilityMode.audio:
        return 38.0;
    }
  }

  /// Jarak antar elemen/kartu agar tidak terjadi salah ketuk di Mode Sentuh Luas.
  double get cardSpacing {
    switch (_mode) {
      case AccessibilityMode.sentuh:
        return 22.0;
      case AccessibilityMode.piktogram:
        return 18.0;
      case AccessibilityMode.audio:
        return 16.0;
    }
  }

  /// Padding dalam kartu adaptif.
  double get cardPadding {
    return isWideTouchMode ? 20.0 : 16.0;
  }

  /// Menyembunyikan teks deskripsi panjang di Mode Piktogram untuk menekan cognitive load.
  bool get showDenseDescription => !isPictogramMode;

  Future<void> loadSavedMode() async {
    final savedId = await StorageService.getAccessibilityMode();
    if (savedId != null && savedId.isNotEmpty) {
      final matched = AccessibilityMode.values.firstWhere(
        (m) => m.name == savedId,
        orElse: () => AccessibilityMode.audio,
      );
      if (_mode != matched) {
        _mode = matched;
        notifyListeners();
      }
    }
  }

  void setMode(AccessibilityMode newMode) {
    if (_mode == newMode) return;
    _mode = newMode;
    StorageService.saveAccessibilityMode(newMode.name);
    notifyListeners();
  }

  void setModeById(String id) {
    final matched = AccessibilityMode.values.firstWhere(
      (m) => m.name == id,
      orElse: () => AccessibilityMode.audio,
    );
    setMode(matched);
  }
}
