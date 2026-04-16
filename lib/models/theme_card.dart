import 'package:flutter/material.dart';

@immutable
class ThemeCardItem {
  const ThemeCardItem({
    required this.id,
    required this.name,
    required this.icon,
    this.frontAssetPath,
  });

  final String id;
  final String name;
  final IconData icon;
  final String? frontAssetPath;
}

@immutable
class ThemeCardSet {
  const ThemeCardSet({
    required this.id,
    required this.displayName,
    required this.primaryColor,
    required this.secondaryColor,
    required this.cards,
    this.backAssetPath,
  });

  final String id;
  final String displayName;
  final Color primaryColor;
  final Color secondaryColor;
  final List<ThemeCardItem> cards;
  final String? backAssetPath;
}