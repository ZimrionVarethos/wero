import 'package:flutter/material.dart';

abstract final class AppColors {
  // Token utama "Merapi Saat Fajar"
  static const Color navy = Color(0xFF10263D);
  static const Color navyDeep = Color(0xFF071B2B);
  static const Color canvas = Color(0xFFF2F5F5);
  static const Color surface = Color(0xFFFCFCFA);
  static const Color line = Color(0xFFC7D2D9);
  static const Color muted = Color(0xFF42586A);
  static const Color onHero = Color(0xFFFFFFFF);
  static const Color onHeroMuted = Color(0xFFD6EEF2);
  static const Color peach = Color(0xFFFFE1CF);
  static const Color orange = Color(0xFFBF4305);
  static const Color focus = Color(0xFF1B6482);

  // Alias kompatibilitas seluruh layar aplikasi
  static const Color primaryNavy = navy;
  static const Color accentOrange = orange;
  static const Color backgroundCream = canvas;
  static const Color surfaceWhite = surface;
  static const Color borderNeutral = line;
  static const Color primaryText = navy;
  static const Color mutedText = muted;

  // Warna semantik status resmi (tetap terpisah dari dekorasi)
  static const Color awas = Color(0xFFC62828);
  static const Color siaga = Color(0xFFD84315);
  static const Color waspada = Color(0xFFB26A00);
  static const Color aman = Color(0xFF2E7D32);
  static const Color info = Color(0xFF1565C0);

  static const Color awasBg = Color(0xFFFFEBEE);
  static const Color siagaBg = Color(0xFFFFF3E0);
  static const Color waspadaBg = Color(0xFFFFF8E1);
  static const Color amanBg = Color(0xFFE8F5E9);
  static const Color infoBg = Color(0xFFE3F2FD);

  static const Color textPrimary = navy;
  static const Color textSecondary = muted;
  static const Color border = line;
  static const Color canvasBlue = canvas;
  static const Color chartBlue = info;
  static const Color chartGreen = aman;
  static const Color chartRed = awas;
  static const Color softGreen = amanBg;
  static const Color softRed = awasBg;
  static const Color softBlue = infoBg;
}
