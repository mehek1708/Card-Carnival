import 'package:flutter/material.dart';
import '../../models/theme_card.dart';

const ThemeCardSet easterCardSet = ThemeCardSet(
  id: 'easter',
  displayName: 'Easter',
  primaryColor: Color(0xFFF68DAF),
  secondaryColor: Color(0xFFBCF1D0),
  backAssetPath: 'assets/card_images/easter/EASTER_BACK.jpg',
  cards: [
    ThemeCardItem(
      id: 'easter_bunny',
      name: 'Bunny',
      icon: Icons.pets_rounded,
      frontAssetPath: 'assets/card_images/easter/bunny.jpg',
    ),
    ThemeCardItem(
      id: 'easter_egg',
      name: 'Egg',
      icon: Icons.egg_alt_rounded,
      frontAssetPath: 'assets/card_images/easter/egg.jpg',
    ),
    ThemeCardItem(
      id: 'easter_flower',
      name: 'Flower',
      icon: Icons.local_florist_rounded,
      frontAssetPath: 'assets/card_images/easter/flower.jpg',
    ),
    ThemeCardItem(
      id: 'easter_basket',
      name: 'Basket',
      icon: Icons.shopping_basket_rounded,
      frontAssetPath: 'assets/card_images/easter/basket.jpg',
    ),
    ThemeCardItem(
      id: 'easter_chick',
      name: 'Chick',
      icon: Icons.cruelty_free_rounded,
      frontAssetPath: 'assets/card_images/easter/chick.jpg',
    ),
    ThemeCardItem(
      id: 'easter_lamb',
      name: 'Lamb',
      icon: Icons.favorite_rounded,
      frontAssetPath: 'assets/card_images/easter/lamb.jpg',
    ),
  ],
);