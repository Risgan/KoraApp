import 'package:flutter/material.dart';

abstract final class AppConstants {
  static const String appName = 'Kora';
  static const String appVersion = '1.0.0';
  static const String householdId = 'kora_hogar';
  static const String defaultHouseholdName = 'Hogar Forero Celemín';
  static const String defaultCurrency = 'COP';

  static const List<String> quickChatChips = [
    'Almuerzo',
    'Mercado',
    'Transporte',
    'Café',
    'Ahorro',
    'Pague',
  ];

  static const Map<String, IconData> categoryIcons = {
    'restaurant': Icons.restaurant_rounded,
    'home': Icons.home_rounded,
    'bolt': Icons.bolt_rounded,
    'directions_car': Icons.directions_car_rounded,
    'favorite': Icons.favorite_rounded,
    'celebration': Icons.celebration_rounded,
    'weekend': Icons.weekend_rounded,
    'shopping_cart': Icons.shopping_cart_rounded,
    'school': Icons.school_rounded,
    'pets': Icons.pets_rounded,
    'checkroom': Icons.checkroom_rounded,
    'savings': Icons.savings_rounded,
    'flight': Icons.flight_takeoff_rounded,
    'beach_access': Icons.beach_access_rounded,
    'shield': Icons.shield_rounded,
    'tv': Icons.tv_rounded,
    'laptop': Icons.laptop_mac_rounded,
    'category': Icons.category_rounded,
  };

  static IconData iconForName(String name) {
    return categoryIcons[name] ?? Icons.category_rounded;
  }

  static const List<int> categoryPalette = [
    0xFF10B981, // Alimentación (esmeralda)
    0xFF0F766E, // Vivienda (verde profundo)
    0xFF0284C7, // Servicios (azul cielo)
    0xFF2563EB, // Transporte (azul zafiro)
    0xFFEC4899, // Salud (rosa limpio)
    0xFF6366F1, // Ocio (índigo)
    0xFF14B8A6, // Hogar (turquesa)
    0xFF64748B, // Otros (gris pizarra)
  ];
}
