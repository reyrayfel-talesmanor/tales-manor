import 'package:flutter/material.dart';

import 'tv.dart';

/// Metrik tata letak adaptif. Semua layar memakai kelas ini agar
/// tampilan ponsel (potret) dan tampilan TV (lanskap 16:9) tetap satu kode.
///
/// [TvMetrics.tv] bernilai true untuk Fire TV / Android TV walau perangkat
/// melaporkan orientasi lanskap. Di ponsel mode potret tetap seperti semula.
class TvMetrics {
  final bool tv;
  final Size size;
  final double scale;

  const TvMetrics({required this.tv, required this.size, required this.scale});

  factory TvMetrics.of(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isTv = Tv.isTv || (MediaQuery.of(context).orientation == Orientation.landscape && size.width >= 900);
    // Skala tipografi: TV 1080p memakai 1.15x dari ponsel.
    final scale = isTv ? 1.15 : 1.0;
    return TvMetrics(tv: isTv, size: size, scale: scale);
  }

  /// Margin aman TV (5% lebar, minimal 48px) — sesuai safe area 1080p.
  double get hPad {
    if (!tv) return 20;
    final p = size.width * 0.045;
    return p.clamp(48.0, 96.0).toDouble();
  }

  double get vPad => tv ? 28 : 18;

  /// Skala besar untuk judul layar.
  double text(double base) => tv ? base * scale : base;

  /// Tinggi kartu cerita di rak horizontal.
  double get railHeight => tv ? 300 : 232;

  double get railCoverWidth => tv ? 168 : 118;

  double get railCoverHeight => tv ? 236 : 168;

  /// Jumlah kolom grid perpustakaan.
  int get gridColumns {
    if (!tv) return 1;
    final w = size.width;
    if (w >= 1700) return 5;
    if (w >= 1300) return 4;
    return 3;
  }

  /// Lebar maksimum konten agar baris teks tidak terlalu panjang di TV.
  double get contentMaxWidth => tv ? 1180 : double.infinity;

  bool get isCompact => !tv;
}
