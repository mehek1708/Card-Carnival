// /Users/mehekpatel/Documents/Websites/Card Game/card_game_app/card_game_app/lib/screens/theme_cards_page.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/themes/all_theme_cards.dart';
import '../models/theme_card.dart';
import '../widgets/game_card.dart';

class ThemeCardsPage extends StatelessWidget {
  const ThemeCardsPage({
    super.key,
    required this.themeId,
  });

  final String themeId;

  @override
  Widget build(BuildContext context) {
    final ThemeCardSet theme = getThemeCardSetById(themeId);
    final size = MediaQuery.of(context).size;
    final isWide = size.width >= 900;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.primaryColor.withOpacity(0.32),
              theme.secondaryColor.withOpacity(0.18),
              const Color(0xFF090B1A),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: Colors.white,
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            theme.displayName,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Preview your full set',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.82),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1040),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: isWide ? 22 : 16,
                        runSpacing: isWide ? 22 : 16,
                        children: [
                          for (final card in theme.cards)
                            GameCard(
                              card: card,
                              theme: theme,
                              width: isWide ? 152 : 132,
                              height: isWide ? 198 : 174,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}