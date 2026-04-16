// lib/data/themes/halloween_cards.dart

import 'package:flutter/material.dart';

import '../../models/theme_card.dart';

const ThemeCardSet halloweenCardSet = ThemeCardSet(
  id: 'halloween',
  displayName: 'Halloween',
  primaryColor: Color(0xFF4F1B02),
  secondaryColor: Color(0xFFDB4906),
  backAssetPath: 'assets/card_images/halloween/HALLOWEEN_BACK.jpg',
  cards: [
    ThemeCardItem(
      id: 'halloween_pumpkin',
      name: 'Pumpkin',
      icon: Icons.local_fire_department_rounded,
      frontAssetPath: 'assets/card_images/halloween/pumpkin.jpg',
    ),
    ThemeCardItem(
      id: 'halloween_ghost',
      name: 'Ghost',
      icon: Icons.nightlight_round,
      frontAssetPath: 'assets/card_images/halloween/ghost.jpg',
    ),
    ThemeCardItem(
      id: 'halloween_witch',
      name: 'Witch',
      icon: Icons.auto_fix_high_rounded,
      frontAssetPath: 'assets/card_images/halloween/witch.jpg',
    ),
    ThemeCardItem(
      id: 'halloween_skeleton',
      name: 'Skeleton',
      icon: Icons.accessibility_new_rounded,
      frontAssetPath: 'assets/card_images/halloween/skeleton.jpg',
    ),
    ThemeCardItem(
      id: 'halloween_scarecrow',
      name: 'Scarecrow',
      icon: Icons.agriculture_rounded,
      frontAssetPath: 'assets/card_images/halloween/scarecrow.jpg',
    ),
    ThemeCardItem(
      id: 'halloween_bat',
      name: 'Bat',
      icon: Icons.dark_mode_rounded,
      frontAssetPath: 'assets/card_images/halloween/bat.jpg',
    ),
  ],
);