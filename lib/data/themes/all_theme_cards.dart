import '../../models/theme_card.dart';
import 'christmas_cards.dart';
import 'easter_cards.dart';
import 'forest_cards.dart';
import 'halloween_cards.dart';
import 'summer_cards.dart';
import 'the_royal.dart';

const List<ThemeCardSet> allThemeCardSets = [
  theRoyalCardSet,
  easterCardSet,
  summerCardSet,
  halloweenCardSet,
  christmasCardSet,
  forestCardSet,
];

ThemeCardSet getThemeCardSetById(String id) {
  return allThemeCardSets.firstWhere(
    (theme) => theme.id == id,
    orElse: () => theRoyalCardSet,
  );
}