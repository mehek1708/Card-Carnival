// lib/core/game/game_bot.dart
import '../../models/theme_card.dart';
import 'game_models.dart';
import 'game_state.dart';

class GameBot {
  const GameBot();

  String cardGroupKey(GameCardInstance card) {
    final id = card.card.id;
    final lastUnderscore = id.lastIndexOf('_');
    if (lastUnderscore == -1) {
      return card.card.name.trim().toLowerCase();
    }
    return id.substring(lastUnderscore + 1).trim().toLowerCase();
  }

  Map<String, int> countGroups(List<GameCardInstance> cards) {
    final counts = <String, int>{};
    for (final card in cards) {
      final key = cardGroupKey(card);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  bool shouldTakeDiscard(GameStateImpl state) {
    if (state.discardPile.isEmpty) {
      return false;
    }

    final topDiscard = state.discardPile.first;
    final key = cardGroupKey(topDiscard);
    final counts = countGroups(state.playerTwo.hand);
    final existing = counts[key] ?? 0;

    return existing >= 1;
  }

  List<GameCardInstance>? findMatchingSet(List<GameCardInstance> cards) {
    final grouped = <String, List<GameCardInstance>>{};
    for (final card in cards) {
      grouped.putIfAbsent(cardGroupKey(card), () => <GameCardInstance>[]).add(card);
    }

    for (final entry in grouped.entries) {
      if (entry.value.length >= 3) {
        return entry.value.take(3).toList();
      }
    }

    return null;
  }

  GameCardInstance? chooseDiscard(List<GameCardInstance> hand) {
    if (hand.isEmpty) {
      return null;
    }

    final counts = countGroups(hand);

    for (var i = hand.length - 1; i >= 0; i--) {
      final card = hand[i];
      if ((counts[cardGroupKey(card)] ?? 0) == 1) {
        return card;
      }
    }

    for (var i = hand.length - 1; i >= 0; i--) {
      final card = hand[i];
      if ((counts[cardGroupKey(card)] ?? 0) == 2) {
        return card;
      }
    }

    return hand.last;
  }
}