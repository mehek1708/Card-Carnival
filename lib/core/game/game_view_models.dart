// lib/core/game/game_view_models.dart
import 'game_state.dart';
import 'game_models.dart';

class PlayerViewState {
  const PlayerViewState({
    required this.isLocalPlayer,
    required this.handCount,
    required this.score,
  });

  final bool isLocalPlayer;
  final int handCount;
  final int score;
}

class GamePageViewModel {
  const GamePageViewModel({
    required this.state,
  });

  final GameStateImpl state;

  bool get showBotHiddenHand =>
      state.mode == GameRoomMode.soloBot ||
      state.activePlayer == GameParticipant.playerOne;

  bool get canArrange => !state.gameEnded;
}