import 'package:flutter/material.dart';
import '../../models/theme_card.dart';

const ThemeCardSet forestCardSet = ThemeCardSet(
  id: 'forest',
  displayName: 'Forest',
  primaryColor: Color(0xFF1D3533),
  secondaryColor: Color(0xFFA1BAA4),
  backAssetPath: 'assets/card_images/forest/FOREST_BACK.jpg',
  cards: [
    ThemeCardItem(
      id: 'forest_fox',
      name: 'Fox',
      icon: Icons.pets_rounded,
      frontAssetPath: 'assets/card_images/forest/fox.jpg',
    ),
    ThemeCardItem(
      id: 'forest_owl',
      name: 'Owl',
      icon: Icons.visibility_rounded,
      frontAssetPath: 'assets/card_images/forest/owl.jpg',
    ),
    ThemeCardItem(
      id: 'forest_mushroom',
      name: 'Mushroom',
      icon: Icons.spa_rounded,
      frontAssetPath: 'assets/card_images/forest/mushroom.jpg',
    ),
    ThemeCardItem(
      id: 'forest_tree',
      name: 'Tree',
      icon: Icons.park_rounded,
      frontAssetPath: 'assets/card_images/forest/tree.jpg',
    ),
    ThemeCardItem(
      id: 'forest_panther',
      name: 'Panther',
      icon: Icons.pets_rounded,
      frontAssetPath: 'assets/card_images/forest/panther.jpg',
    ),
    ThemeCardItem(
      id: 'forest_waterfall',
      name: 'Waterfall',
      icon: Icons.water_rounded,
      frontAssetPath: 'assets/card_images/forest/waterfall.jpg',
    ),
  ],
);