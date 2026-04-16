import 'package:flutter/material.dart';

import '../../models/theme_card.dart';

const ThemeCardSet christmasCardSet = ThemeCardSet(
  id: 'christmas',
  displayName: 'Christmas',
  primaryColor: Color(0xFFE00700),
  secondaryColor: Color(0xFFC2EBFF),
  backAssetPath: 'assets/card_images/christmas/XMAS_BACK.jpg',
  cards: [
    ThemeCardItem(
      id: 'christmas_snowflake',
      name: 'Snowflake',
      icon: Icons.ac_unit_rounded,
      frontAssetPath: 'assets/card_images/christmas/snowflake.jpg',
    ),
    ThemeCardItem(
      id: 'christmas_tree',
      name: 'Tree',
      icon: Icons.park_rounded,
      frontAssetPath: 'assets/card_images/christmas/tree.jpg',
    ),
    ThemeCardItem(
      id: 'christmas_reindeer',
      name: 'Reindeer',
      icon: Icons.pets_rounded,
      frontAssetPath: 'assets/card_images/christmas/reindeer.jpg',
    ),
    ThemeCardItem(
      id: 'christmas_bell',
      name: 'Bell',
      icon: Icons.notifications_active_rounded,
      frontAssetPath: 'assets/card_images/christmas/bells.jpg',
    ),
    ThemeCardItem(
      id: 'christmas_santa',
      name: 'Santa',
      icon: Icons.face_rounded,
      frontAssetPath: 'assets/card_images/christmas/santa.jpg',
    ),
    ThemeCardItem(
      id: 'christmas_snowman',
      name: 'Snowman',
      icon: Icons.ac_unit_rounded,
      frontAssetPath: 'assets/card_images/christmas/snowman.jpg',
    ),
  ],
);