import 'package:flutter/material.dart';
import '../../models/theme_card.dart';

const ThemeCardSet summerCardSet = ThemeCardSet(
  id: 'summer',
  displayName: 'Summer',
  primaryColor: Color(0xFFC9E1F8),
  secondaryColor: Color(0xFFE8F6CB),
  backAssetPath: 'assets/card_images/summer/SUMMER_BACK.jpg',
  cards: [
    ThemeCardItem(
      id: 'summer_sun',
      name: 'Sun',
      icon: Icons.wb_sunny_rounded,
      frontAssetPath: 'assets/card_images/summer/sun.jpg',
    ),
    ThemeCardItem(
      id: 'summer_shell',
      name: 'Shell',
      icon: Icons.waves_rounded,
      frontAssetPath: 'assets/card_images/summer/shell.jpg',
    ),
    ThemeCardItem(
      id: 'summer_palm_tree',
      name: 'Palm Tree',
      icon: Icons.park_rounded,
      frontAssetPath: 'assets/card_images/summer/palm_tree.jpg',
    ),
    ThemeCardItem(
      id: 'summer_tidal_wave',
      name: 'Tidal Wave',
      icon: Icons.tsunami_rounded,
      frontAssetPath: 'assets/card_images/summer/tidal_wave.jpg',
    ),
    ThemeCardItem(
      id: 'summer_lighthouse',
      name: 'Lighthouse',
      icon: Icons.light_mode_rounded,
      frontAssetPath: 'assets/card_images/summer/lighthouse.jpg',
    ),
    ThemeCardItem(
      id: 'summer_beach',
      name: 'Beach',
      icon: Icons.castle_rounded,
      frontAssetPath: 'assets/card_images/summer/beach.jpg',
    ),
  ],
);