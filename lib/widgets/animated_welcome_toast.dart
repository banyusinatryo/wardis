import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';

class AnimatedWelcomeToast {
  static OverlayEntry? _currentToast;
  static FlutterTts? _tts;
  static final AudioPlayer _audioPlayer = AudioPlayer();

  /// Menampilkan toast sambutan modern dengan animasi dan suara
  static Future<void> show(
    BuildContext context, {
    required String storeName,
    bool isSeller = false,
  }) async {
    // Tutup toast sebelumnya jika masih ada
    dismiss();

    final overlay = Overlay.of(context);
    final message = isSeller 
        ? 'Selamat datang di $storeName' 
        : 'Selamat datang, $storeName';

    // Play notification sound (bunyi "ting" ringtone asli)
    try {
      // Gunakan SystemSoundType.click sebagai bunyi notifikasi
      // Ini akan menghasilkan bunyi "ting" khas notifikasi di Android/iOS
      await HapticFeedback.mediumImpact(); // Getaran halus
      await SystemSound.play(SystemSoundType.click); // Bunyi notifikasi
      
      // Alternatif: jika ingin gunakan audio file custom (nanti bisa ditambahkan)
      // await _audioPlayer.play(AssetSource('audio/notification.mp3'));
    } catch (e) {
      // Fallback jika sistem sound tidak tersedia
      debugPrint('Notification sound not available: $e');
    }

    // Delay sebentar sebelum TTS speak message
    await Future.delayed(const Duration(milliseconds: 400));

    // Inisialisasi TTS untuk suara sambutan (bukan "ting")
    _tts ??= FlutterTts();
    try {
      await _tts!.setLanguage('id-ID');
      await _tts!.setSpeechRate(0.5);
      await _tts!.setVolume(1.0);
      await _tts!.setPitch(1.0);
      
      // Speak pesan sambutan
      await _tts!.speak(message);
    } catch (e) {
      debugPrint('TTS not available: $e');
    }

    _currentToast = OverlayEntry(
      builder: (context) => _AnimatedToastWidget(message: message),
    );

    overlay.insert(_currentToast!);

    // Auto dismiss setelah 3 detik
    Future.delayed(const Duration(seconds: 3), () {
      dismiss();
    });
  }

  /// Menutup toast yang sedang ditampilkan
  static void dismiss() {
    _currentToast?.remove();
    _currentToast = null;
  }

  /// Dispose TTS instance (panggil saat app terminate)
  static Future<void> dispose() async {
    await _tts?.stop();
    _tts = null;
  }
}

class _AnimatedToastWidget extends StatefulWidget {
  final String message;

  const _AnimatedToastWidget({required this.message});

  @override
  State<_AnimatedToastWidget> createState() => _AnimatedToastWidgetState();
}

class _AnimatedToastWidgetState extends State<_AnimatedToastWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    ));

    _controller.forward();

    // Auto dismiss animation
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (mounted) {
        _controller.reverse();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 20,
      right: 20,
      child: SlideTransition(
        position: _slideAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Material(
            color: Colors.transparent,
            child: Semantics(
              liveRegion: true,
              label: widget.message,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF047857), Color(0xFF047857)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF047857).withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        widget.message,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.celebration_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
