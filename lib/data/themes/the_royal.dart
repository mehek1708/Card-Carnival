import 'package:flutter/material.dart';
import '../../models/theme_card.dart';

const ThemeCardSet theRoyalCardSet = ThemeCardSet(
  id: 'the_royal',
  displayName: 'THE ROYAL',
  primaryColor: Color(0xFF620504),
  secondaryColor: Color(0xFFEEF0F2),
  backAssetPath: 'assets/card_images/the_royal/OG_BACK.jpg',
  cards: [
    ThemeCardItem(
      id: 'the_royal_king',
      name: 'King',
      icon: Icons.workspace_premium_rounded,
      frontAssetPath: 'assets/card_images/the_royal/king.jpg',
    ),
    ThemeCardItem(
      id: 'the_royal_queen',
      name: 'Queen',
      icon: Icons.diamond_rounded,
      frontAssetPath: 'assets/card_images/the_royal/queen.jpg',
    ),
    ThemeCardItem(
      id: 'the_royal_jester',
      name: 'Jester',
      icon: Icons.theater_comedy_rounded,
      frontAssetPath: 'assets/card_images/the_royal/jester.jpg',
    ),
    ThemeCardItem(
      id: 'the_royal_soldier',
      name: 'Soldier',
      icon: Icons.security_rounded,
      frontAssetPath: 'assets/card_images/the_royal/soldier.jpg',
    ),
    ThemeCardItem(
      id: 'the_royal_palace',
      name: 'Palace',
      icon: Icons.account_balance_rounded,
      frontAssetPath: 'assets/card_images/the_royal/palace.jpg',
    ),
    ThemeCardItem(
      id: 'the_royal_treasure_room',
      name: 'Treasure Room',
      icon: Icons.account_balance_wallet_rounded,
      frontAssetPath: 'assets/card_images/the_royal/treasure.jpg',
    ),
  ],
);