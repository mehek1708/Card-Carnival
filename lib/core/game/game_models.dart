// lib/core/game/game_models.dart
import '../../models/theme_card.dart';

enum GameParticipant {
  playerOne,
  playerTwo,
}

enum GameRoomMode {
  soloBot,
  passAndPlay,
}

enum TurnActionType {
  drawFromDeck,
  takeDiscard,
  discard,
  submitSet,
  arrangeHand,
}

class GameCardInstance {
  const GameCardInstance({
    required this.instanceId,
    required this.card,
  });

  final String instanceId;
  final ThemeCardItem card;
}

class TurnActionResult {
  const TurnActionResult({
    required this.success,
    required this.message,
    this.turnConsumed = false,
  });

  final bool success;
  final String message;
  final bool turnConsumed;
}

class BotTurnResult {
  const BotTurnResult({
    required this.updatedState,
    required this.message,
  });

  final GameState updatedState;
  final String message;
}

// Forward declaration via import cycle avoidance:
// actual GameState lives in game_state.dart
abstract class GameState {}