# 🔊 Audio Assets untuk Toast Notification

## 📁 Folder ini untuk menyimpan file audio notifikasi

### **File yang Dibutuhkan** (Opsional):

#### `notification.mp3` atau `notification.wav`
- **Durasi**: 0.3 - 0.5 detik (pendek)
- **Format**: MP3 atau WAV
- **Volume**: Normal (tidak terlalu keras)
- **Deskripsi**: Bunyi "ting" atau "ding" notifikasi khas aplikasi modern

---

## 🎵 Cara Menambahkan Audio Custom:

### **Metode 1: Download Sound Effect Gratis**

1. **Sumber Rekomendasi**:
   - [Pixabay Sound Effects](https://pixabay.com/sound-effects/) (Free, No Attribution)
   - [Freesound.org](https://freesound.org/) (Free, Creative Commons)
   - [Zapsplat](https://www.zapsplat.com/) (Free dengan registrasi)

2. **Keyword Pencarian**:
   - "notification sound"
   - "ting sound effect"
   - "message notification"
   - "bell ding"

3. **Download file** (format MP3 atau WAV)

4. **Rename file** menjadi: `notification.mp3`

5. **Copy file** ke folder: `d:\WARDIS\assets\audio\notification.mp3`

---

### **Metode 2: Record Sendiri**

1. Gunakan smartphone atau mic PC
2. Buat bunyi "ting" singkat (0.5 detik)
3. Convert ke MP3 menggunakan online converter
4. Save sebagai `notification.mp3` di folder ini

---

### **Metode 3: Gunakan System Sound (Default - Sudah Aktif)**

Jika tidak ada file `notification.mp3`, aplikasi akan otomatis menggunakan:
- `SystemSound.play(SystemSoundType.click)` - Bunyi notifikasi sistem
- `HapticFeedback.mediumImpact()` - Getaran halus

Ini sudah cukup untuk kebanyakan kasus!

---

## 🔧 Aktifkan Audio Custom

Jika sudah ada file `notification.mp3`, edit file:
`lib/widgets/animated_welcome_toast.dart`

Uncomment baris ini:
```dart
// await _audioPlayer.play(AssetSource('audio/notification.mp3'));
```

Menjadi:
```dart
await _audioPlayer.play(AssetSource('audio/notification.mp3'));
```

Dan comment system sound:
```dart
// await SystemSound.play(SystemSoundType.click);
```

---

## ✅ File Structure

```
assets/
└── audio/
    ├── README.md              ← (File ini)
    └── notification.mp3       ← (Tambahkan file audio di sini - OPSIONAL)
```

---

## 📱 Testing Audio

Setelah menambahkan file audio:

1. Jalankan `flutter pub get`
2. Full restart aplikasi (bukan hot reload)
3. Login dan dengarkan bunyi notifikasi custom!

---

**Last Updated**: November 2026
