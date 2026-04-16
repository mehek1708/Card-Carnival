// lib/core/game/game_state.dart
import 'game_models.dart';

class CardPlayerState {
  const CardPlayerState({
    required this.id,
    required this.hand,
    required this.submittedSets,
  });

  final GameParticipant id;
  final List<GameCardInstance> hand;
  final List<List<GameCardInstance>> submittedSets;

  int get score => submittedSets.length;

  CardPlayerState copyWith({
    List<GameCardInstance>? hand,
    List<List<GameCardInstance>>? submittedSets,
  }) {
    return CardPlayerState(
      id: id,
      hand: hand ?? this.hand,
      submittedSets: submittedSets ?? this.submittedSets,
    );
  }
}

class GameStateImpl implements GameState {
  const GameStateImpl({
    required this.mode,
    required this.activePlayer,
    required this.playerOne,
    required this.playerTwo,
    required this.deck,
    required this.discardPile,
    required this.selectedHandIndexes,
    required this.hoveredHandIndex,
    required this.gameEnded,
    required this.winner,
    required this.showReshuffleBadge,
  });

  final GameRoomMode mode;
  final GameParticipant activePlayer;
  final CardPlayerState playerOne;
  final CardPlayerState playerTwo;
  final List<GameCardInstance> deck;
  final List<GameCardInstance> discardPile;
  final Set<int> selectedHandIndexes;
  final int? hoveredHandIndex;
  final bool gameEnded;
  final GameParticipant? winner;
  final bool showReshuffleBadge;

  bool get isBotTurn =>
      mode == GameRoomMode.soloBot &&
      activePlayer == GameParticipant.playerTwo;

  CardPlayerState get activePlayerState =>
      activePlayer == GameParticipant.playerOne ? playerOne : playerTwo;

  CardPlayerState get waitingPlayerState =>
      activePlayer == GameParticipant.playerOne ? playerTwo : playerOne;

  GameStateImpl copyWith({
    GameRoomMode? mode,
    GameParticipant? activePlayer,
    CardPlayerState? playerOne,
    CardPlayerState? playerTwo,
    List<GameCardInstance>? deck,
    List<GameCardInstance>? discardPile,
    Set<int>? selectedHandIndexes,
    int? hoveredHandIndex,
    bool? hoveredHandIndexSet,
    bool? gameEnded,
    GameParticipant? winner,
    bool? showReshuffleBadge,
  }) {
    return GameStateImpl(
      mode: mode ?? this.mode,
      activePlayer: activePlayer ?? this.activePlayer,
      playerOne: playerOne ?? this.playerOne,
      playerTwo: playerTwo ?? this.playerTwo,
      deck: deck ?? this.deck,
      discardPile: discardPile ?? this.discardPile,
      selectedHandIndexes: selectedHandIndexes ?? this.selectedHandIndexes,
      hoveredHandIndex:
          hoveredHandIndexSet == true ? hoveredHandIndex : this.hoveredHandIndex,
      gameEnded: gameEnded ?? this.gameEnded,
      winner: winner ?? this.winner,
      showReshuffleBadge: showReshuffleBadge ?? this.showReshuffleBadge,
    );
  }
}