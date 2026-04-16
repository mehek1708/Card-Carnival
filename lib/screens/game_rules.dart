// /Users/mehekpatel/Documents/Websites/Card Game/card_game_app/lib/screens/game_rules.dart

import 'dart:math' as math;

class GameRules {
  const GameRules._();

  static const int setsToWin = 3;
  static const int initialHandSize = 5;

  static const int warningHandCount = 11;
  static const int penaltyHandCount = 12;
  static const int handCountAfterPenalty = 7;

  static int minimumDeckSize(int playerCount) {
    switch (playerCount.clamp(2, 5)) {
      case 2:
        return 60;
      case 3:
        return 72;
      case 4:
        return 84;
      case 5:
        return 96;
      default:
        return 60;
    }
  }

  static int targetFinishedCountForGameEnd({
    required int playerCount,
    required bool isSoloBot,
  }) {
    if (isSoloBot) {
      return 1;
    }
    return playerCount <= 2 ? 1 : 2;
  }

  static bool isPlayerFinished({
    required int submittedSetCount,
  }) {
    return submittedSetCount >= setsToWin;
  }

  static bool shouldEndGame({
    required int finishedPlayerCount,
    required int targetFinishedCount,
  }) {
    return finishedPlayerCount >= targetFinishedCount;
  }

  static bool shouldShowWarning({
    required int completedSets,
    required int handCount,
  }) {
    return completedSets == 0 && handCount == warningHandCount;
  }

  static bool shouldShowFinalWarning({
    required int completedSets,
    required int handCount,
  }) {
    return completedSets == 0 && handCount == penaltyHandCount;
  }

  static bool shouldApplyPenalty({
    required int completedSets,
    required int handCount,
  }) {
    return completedSets == 0 && handCount >= penaltyHandCount;
  }

  static int discardedCardCountForPenalty(int handCount) {
    return math.max(0, handCount - handCountAfterPenalty);
  }

  static String possessiveLabel(String name) {
    final trimmed = name.trim();
    if (trimmed.toLowerCase().endsWith('s')) {
      return "$trimmed'";
    }
    return "$trimmed's";
  }

  static String cardGroupKey({
    required String cardId,
    required String cardName,
  }) {
    final lastUnderscore = cardId.lastIndexOf('_');
    if (lastUnderscore == -1) {
      return cardName.trim().toLowerCase();
    }
    return cardId.substring(lastUnderscore + 1).trim().toLowerCase();
  }
}