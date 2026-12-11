import 'package:flutter/material.dart';

final class StatisticItem {
  const StatisticItem({
    required this.label,
    required this.value,
    required this.iconData,
    required this.iconColor,
    required this.iconBackground,
  });

  final String label;
  final String value;
  final IconData iconData;
  final Color iconColor;
  final Color iconBackground;
}

final class ChartBar {
  const ChartBar({required this.day, required this.value, required this.color});

  final String day;

  final double value;
  final Color color;
}
