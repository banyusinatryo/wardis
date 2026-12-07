/// Utility formatting rupiah visual dan ejaan audio untuk pembaca layar (TalkBack).
String formatRupiah(int amount) {
  final str = amount.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(str[i]);
  }
  return amount < 0 ? '-Rp $buffer' : 'Rp $buffer';
}

/// Menghasilkan kalimat harga yang natural untuk dibacakan oleh TalkBack.
String formatHargaBaca(int amount) {
  if (amount >= 1000000) {
    final juta = amount ~/ 1000000;
    final sisaRibu = (amount % 1000000) ~/ 1000;
    if (sisaRibu == 0) return '$juta juta rupiah';
    return '$juta juta $sisaRibu ribu rupiah';
  }
  if (amount >= 1000) {
    final ribu = amount ~/ 1000;
    final sisa = amount % 1000;
    if (sisa == 0) return '$ribu ribu rupiah';
    return '$ribu ribu $sisa rupiah';
  }
  return '$amount rupiah';
}
