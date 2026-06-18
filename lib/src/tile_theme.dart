import 'package:flutter/material.dart';

Color tileColor(int value) {
  switch (value) {
    case 0:
      return const Color(0xFF1A1F2E);
    case 2:
      return const Color(0xFF546E7A);
    case 4:
      return const Color(0xFF5C6BC0);
    case 8:
      return const Color(0xFF43A047);
    case 16:
      return const Color(0xFF7E57C2);
    case 32:
      return const Color(0xFFEC407A);
    case 64:
      return const Color(0xFFEF5350);
    case 128:
      return const Color(0xFFFF7043);
    case 256:
      return const Color(0xFFFFA726);
    case 512:
      return const Color(0xFFFFCA28);
    case 1024:
      return const Color(0xFFFFEE58);
    case 2048:
      return const Color(0xFF69F0AE);
    default:
      return const Color(0xFF18FFFF);
  }
}

Color tileTextColor(int value) {
  return value >= 128 ? Colors.black87 : Colors.white;
}
