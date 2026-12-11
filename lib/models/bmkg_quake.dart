import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class BmkgQuake {
  const BmkgQuake({
    required this.tanggal,
    required this.jam,
    required this.dateTime,
    required this.coordinates,
    required this.latitude,
    required this.longitude,
    required this.magnitude,
    required this.kedalaman,
    required this.wilayah,
    required this.potensi,
    this.dirasakan,
    this.isStale = false,
    this.shakemapUrl,
  });

  final String tanggal;
  final String jam;
  final DateTime dateTime;
  final String coordinates;
  final double latitude;
  final double longitude;
  final double magnitude;
  final String kedalaman;
  final String wilayah;
  final String potensi;
  final String? dirasakan;
  final bool isStale;
  final String? shakemapUrl;

  factory BmkgQuake.fromJson(Map<String, dynamic> json) {
    final coords = (json['Coordinates'] as String? ?? '').split(',');
    final lat = double.tryParse(coords.first.trim());
    final lng = coords.length == 2 ? double.tryParse(coords[1].trim()) : null;
    final mag = double.tryParse(json['Magnitude']?.toString() ?? '');
    final dt = DateTime.tryParse(json['DateTime']?.toString() ?? '');
    if (lat == null ||
        !lat.isFinite ||
        lat.abs() > 90 ||
        lng == null ||
        !lng.isFinite ||
        lng.abs() > 180 ||
        mag == null ||
        !mag.isFinite ||
        mag < 0 ||
        mag > 10 ||
        dt == null) {
      throw const FormatException(
        'Data gempa BMKG tidak lengkap atau tidak valid.',
      );
    }

    final shakeFile = json['Shakemap'] as String?;
    final shakeName = shakeFile?.split('/').last;
    final fullShakeUrl =
        shakeName != null &&
            RegExp(r'^[A-Za-z0-9_-]+\.jpg$').hasMatch(shakeName)
        ? 'https://data.bmkg.go.id/DataMKG/TEWS/$shakeName'
        : null;

    return BmkgQuake(
      isStale: json['isStale'] == true,
      tanggal: (json['Tanggal'] as String?) ?? '',
      jam: (json['Jam'] as String?) ?? '',
      dateTime: dt,
      coordinates: json['Coordinates'] as String,
      latitude: lat,
      longitude: lng,
      magnitude: mag,
      kedalaman: (json['Kedalaman'] as String?) ?? '-',
      wilayah: (json['Wilayah'] as String?) ?? 'Wilayah Indonesia',
      potensi:
          (json['Potensi'] as String?) ?? 'Informasi potensi belum tersedia',
      dirasakan: json['Dirasakan'] as String?,
      shakemapUrl: fullShakeUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'isStale': isStale,
    'Tanggal': tanggal,
    'Jam': jam,
    'DateTime': dateTime.toIso8601String(),
    'Coordinates': coordinates,
    'Magnitude': magnitude.toString(),
    'Kedalaman': kedalaman,
    'Wilayah': wilayah,
    'Potensi': potensi,
    if (dirasakan != null) 'Dirasakan': dirasakan,
    if (shakemapUrl != null) 'Shakemap': shakemapUrl,
  };

  bool get isTsunamiPotential {
    final lower = potensi.toLowerCase();
    return !lower.contains('tidak') &&
        (lower.contains('berpotensi tsunami') ||
            lower.contains('potensi tsunami'));
  }

  String get severity {
    if (isTsunamiPotential || magnitude >= 7.0) return 'AWAS';
    if (magnitude >= 6.0) return 'SIAGA';
    if (magnitude >= 5.0) return 'WASPADA';
    return 'INFO';
  }

  Color get severityColor {
    return switch (severity) {
      'AWAS' => AppColors.awas,
      'SIAGA' => AppColors.siaga,
      'WASPADA' => AppColors.waspada,
      'AMAN' => AppColors.aman,
      _ => AppColors.info,
    };
  }

  String get formattedMagnitude => 'M ${magnitude.toStringAsFixed(1)}';
}
