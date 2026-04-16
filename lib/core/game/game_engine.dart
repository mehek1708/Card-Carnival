// lib/core/game/game_engine.dart
import 'dart:math' as math;

import '../../data/themes/all_theme_cards.dart';
import '../../models/theme_card.dart';
import 'game_bot.dart';
import 'game_models.dart';
import 'game_state.dart';

class GameEngine {
  GameEngine({
    GameBot? bot,
    math.Random? random,
  })  : _bot = bot ?? const GameBot(),
        _random = random ?? math.Random();

  static const int setsToWin = 3;
  static const int copiesPerCard = 4;
  static const int initialHandSize = 6;

  final GameBot _bot;
  final math.Random _random;

  int _nextCardInstanceId = 0;

  GameStateImpl startGame({
    required String themeId,
    required GameRoomMode mode,
  }) {
    _nextCardInstanceId = 0;

    final theme = getThemeCardSetById(themeId);
    final deck = _buildDeck(theme);
    final playerOneHand = <GameCardInstance>[];
    final playerTwoHand = <GameCardInstance>[];

    for (var i = 0; i < initialHandSize; i++) {
      if (deck.isNotEmpty) {
        playerOneHand.add(deck.removeLast());
      }
      if (deck.isNotEmpty) {
        playerTwoHand.add(deck.removeLast());
      }
    }

    return GameStateImpl(
      mode: mode,
      activePlayer: GameParticipant.playerOne,
      playerOne: CardPlayerState(
        id: GameParticipant.playerOne,
        hand: playerOneHand,
        submittedSets: const [],
      ),
      playerTwo: CardPlayerState(
        id: GameParticipant.playerTwo,
        hand: playerTwoHand,
        submittedSets: const [],
      ),
      deck: deck,
      discardPile: const [],
      selectedHandIndexes: const {},
      hoveredHandIndex: null,
      gameEnded: false,
      winner: null,
      showReshuffleBadge: false,
    );
  }

  List<GameCardInstance> _buildDeck(ThemeCardSet theme) {
    final cards = <GameCardInstance>[];
    for (final card in theme.cards) {
      for (var i = 0; i < copiesPerCard; i++) {
        cards.add(
          GameCardInstance(
            instanceId: 'card_${_nextCardInstanceId++}',
            card: card,
          ),
        );
      }
    }
    cards.shuffle(_random);
    return cards;
  }

  String cardGroupKey(GameCardInstance card) {
    final id = card.card.id;
    final lastUnderscore = id.lastIndexOf('_');
    if (lastUnderscore == -1) {
      return card.card.name.trim().toLowerCase();
    }
    return id.substring(lastUnderscore + 1).trim().toLowerCase();
  }

  bool isValidThreeOfSameType(List<GameCardInstance> cards) {
    if (cards.length != 3) {
      return false;
    }
    final firstKey = cardGroupKey(cards.first);
    return cards.every((card) => cardGroupKey(card) == firstKey);
  }

  List<GameCardInstance> selectedCardsInOrder(GameStateImpl state) {
    final sortedIndexes = state.selectedHandIndexes.toList()..sort();
    return sortedIndexes
        .where((index) => index >= 0 && index < state.activePlayerState.hand.length)
        .map((index) => state.activePlayerState.hand[index])
        .toList();
  }

  GameStateImpl toggleSelectedCard(GameStateImpl state, int index) {
    if (state.gameEnded || state.isBotTurn) {
      return state;
    }

    final next = Set<int>.from(state.selectedHandIndexes);
    if (next.contains(index)) {
      next.remove(index);
    } else {
      next.add(index);
    }

    return state.copyWith(selectedHandIndexes: next);
  }

  GameStateImpl clearSelection(GameStateImpl state) {
    return state.copyWith(
      selectedHandIndexes: <int>{},
      hoveredHandIndex: null,
      hoveredHandIndexSet: true,
    );
  }

  GameStateImpl arrangeActiveHand(GameStateImpl state) {
    if (state.gameEnded) {
      return state;
    }

    final hand = List<GameCardInstance>.from(state.activePlayerState.hand);
    final selectedIds = state.selectedHandIndexes
        .where((index) => index >= 0 && index < hand.length)
        .map((index) => hand[index].instanceId)
        .toSet();

    final counts = <String, int>{};
    for (final card in hand) {
      final key = cardGroupKey(card);
      counts[key] = (counts[key] ?? 0) + 1;
    }

    hand.sort((a, b) {
      final aKey = cardGroupKey(a);
      final bKey = cardGroupKey(b);

      final countCompare = (counts[bKey] ?? 0).compareTo(counts[aKey] ?? 0);
      if (countCompare != 0) {
        return countCompare;
      }

      final keyCompare = aKey.compareTo(bKey);
      if (keyCompare != 0) {
        return keyCompare;
      }

      return a.card.name.compareTo(b.card.name);
    });

    final nextSelected = List<int>.generate(hand.length, (i) => i)
        .where((i) => selectedIds.contains(hand[i].instanceId))
        .toSet();

    final updatedPlayer = state.activePlayerState.copyWith(hand: hand);

    return _replaceActivePlayer(
      state.copyWith(
        selectedHandIndexes: nextSelected,
        hoveredHandIndex: null,
        hoveredHandIndexSet: true,
      ),
      updatedPlayer,
    );
  }

  (GameStateImpl, TurnActionResult) submitSelectedSet(GameStateImpl state) {
    if (state.gameEnded || state.isBotTurn) {
      return (
        state,
        const TurnActionResult(
          success: false,
          message: 'Cannot submit right now.',
        ),
      );
    }

    final selectedCards = selectedCardsInOrder(state);
    if (!isValidThreeOfSameType(selectedCards)) {
      return (
        state,
        const TurnActionResult(
          success: false,
          message: 'You must select exactly 3 matching cards.',
        ),
      );
    }

    final hand = List<GameCardInstance>.from(state.activePlayerState.hand);
    final selectedIds = selectedCards.map((card) => card.instanceId).toSet();
    hand.removeWhere((card) => selectedIds.contains(card.instanceId));

    final submittedSets =
        List<List<GameCardInstance>>.from(state.activePlayerState.submittedSets)
          ..add(selectedCards);

    final updatedPlayer = state.activePlayerState.copyWith(
      hand: hand,
      submittedSets: submittedSets,
    );

    var nextState = _replaceActivePlayer(
      state.copyWith(
        selectedHandIndexes: <int>{},
        hoveredHandIndex: null,
        hoveredHandIndexSet: true,
      ),
      updatedPlayer,
    );

    nextState = _checkWinner(nextState);

    return (
      nextState,
      const TurnActionResult(
        success: true,
        message: 'Set submitted.',
        turnConsumed: false,
      ),
    );
  }

  (GameStateImpl, TurnActionResult) drawFromDeck(GameStateImpl state) {
    if (state.gameEnded || state.isBotTurn) {
      return (
        state,
        const TurnActionResult(success: false, message: 'Cannot draw right now.'),
      );
    }

    var working = state;
    var deck = List<GameCardInstance>.from(working.deck);
    var discard = List<GameCardInstance>.from(working.discardPile);
    var reshuffled = false;

    if (deck.isEmpty && discard.isNotEmpty) {
      deck = List<GameCardInstance>.from(discard);
      discard = <GameCardInstance>[];
      deck.shuffle(_random);
      reshuffled = true;
    }

    if (deck.isEmpty) {
      return (
        state,
        const TurnActionResult(success: false, message: 'Deck is empty.'),
      );
    }

    final drawn = deck.removeLast();
    final hand = List<GameCardInstance>.from(working.activePlayerState.hand)
      ..add(drawn);

    final updatedPlayer = working.activePlayerState.copyWith(hand: hand);

    working = _replaceActivePlayer(
      working.copyWith(
        deck: deck,
        discardPile: discard,
        selectedHandIndexes: <int>{},
        hoveredHandIndex: null,
        hoveredHandIndexSet: true,
        showReshuffleBadge: reshuffled,
      ),
      updatedPlayer,
    );

    working = _endTurn(working);

    return (
      working,
      const TurnActionResult(
        success: true,
        message: 'Drew a card.',
        turnConsumed: true,
      ),
    );
  }

  (GameStateImpl, TurnActionResult) takeDiscard(GameStateImpl state) {
    if (state.gameEnded || state.isBotTurn) {
      return (
        state,
        const TurnActionResult(
          success: false,
          message: 'Cannot take discard right now.',
        ),
      );
    }

    if (state.discardPile.isEmpty) {
      return (
        state,
        const TurnActionResult(
          success: false,
          message: 'Discard pile is empty.',
        ),
      );
    }

    final discard = List<GameCardInstance>.from(state.discardPile);
    final taken = discard.removeAt(0);
    final hand = List<GameCardInstance>.from(state.activePlayerState.hand)
      ..add(taken);

    final updatedPlayer = state.activePlayerState.copyWith(hand: hand);

    var nextState = _replaceActivePlayer(
      state.copyWith(
        discardPile: discard,
        selectedHandIndexes: <int>{},
        hoveredHandIndex: null,
        hoveredHandIndexSet: true,
      ),
      updatedPlayer,
    );

    nextState = _endTurn(nextState);

    return (
      nextState,
      const TurnActionResult(
        success: true,
        message: 'Took discard.',
        turnConsumed: true,
      ),
    );
  }

  (GameStateImpl, TurnActionResult) discardSelected(GameStateImpl state) {
    if (state.gameEnded || state.isBotTurn) {
      return (
        state,
        const TurnActionResult(
          success: false,
          message: 'Cannot discard right now.',
        ),
      );
    }

    if (state.selectedHandIndexes.length != 1) {
      return (
        state,
        const TurnActionResult(
          success: false,
          message: 'Select exactly 1 card to discard.',
        ),
      );
    }

    final selectedCard = selectedCardsInOrder(state).single;
    return discardSpecific(state, selectedCard.instanceId);
  }

  (GameStateImpl, TurnActionResult) discardSpecific(
    GameStateImpl state,
    String instanceId,
  ) {
    if (state.gameEnded || state.isBotTurn) {
      return (
        state,
        const TurnActionResult(
          success: false,
          message: 'Cannot discard right now.',
        ),
      );
    }

    final hand = List<GameCardInstance>.from(state.activePlayerState.hand);
    final index = hand.indexWhere((card) => card.instanceId == instanceId);
    if (index == -1) {
      return (
        state,
        const TurnActionResult(success: false, message: 'Card not found.'),
      );
    }

    final removed = hand.removeAt(index);
    final discard = List<GameCardInstance>.from(state.discardPile)
      ..insert(0, removed);

    final updatedPlayer = state.activePlayerState.copyWith(hand: hand);

    var nextState = _replaceActivePlayer(
      state.copyWith(
        discardPile: discard,
        selectedHandIndexes: <int>{},
        hoveredHandIndex: null,
        hoveredHandIndexSet: true,
      ),
      updatedPlayer,
    );

    nextState = _endTurn(nextState);

    return (
      nextState,
      const TurnActionResult(
        success: true,
        message: 'Discarded a card.',
        turnConsumed: true,
      ),
    );
  }

  GameStateImpl runBotTurn(GameStateImpl state) {
    if (state.gameEnded || !state.isBotTurn) {
      return state;
    }

    var working = state;

    if (_bot.shouldTakeDiscard(working)) {
      final discard = List<GameCardInstance>.from(working.discardPile);
      final taken = discard.removeAt(0);
      final botHand = List<GameCardInstance>.from(working.playerTwo.hand)..add(taken);
      working = working.copyWith(
        discardPile: discard,
        playerTwo: working.playerTwo.copyWith(hand: botHand),
      );
    } else {
      var deck = List<GameCardInstance>.from(working.deck);
      var discard = List<GameCardInstance>.from(working.discardPile);

      if (deck.isEmpty && discard.isNotEmpty) {
        deck = List<GameCardInstance>.from(discard);
        discard = <GameCardInstance>[];
        deck.shuffle(_random);
        working = working.copyWith(
          deck: deck,
          discardPile: discard,
          showReshuffleBadge: true,
        );
      }

      if (deck.isNotEmpty) {
        final drawn = deck.removeLast();
        final botHand = List<GameCardInstance>.from(working.playerTwo.hand)..add(drawn);
        working = working.copyWith(
          deck: deck,
          playerTwo: working.playerTwo.copyWith(hand: botHand),
        );
      }
    }

    while (true) {
      final botSet = _bot.findMatchingSet(working.playerTwo.hand);
      if (botSet == null) {
        break;
      }

      final botSetIds = botSet.map((card) => card.instanceId).toSet();
      final nextHand = List<GameCardInstance>.from(working.playerTwo.hand)
        ..removeWhere((card) => botSetIds.contains(card.instanceId));
      final nextSets = List<List<GameCardInstance>>.from(working.playerTwo.submittedSets)
        ..add(botSet);

      working = working.copyWith(
        playerTwo: working.playerTwo.copyWith(
          hand: nextHand,
          submittedSets: nextSets,
        ),
      );

      working = _checkWinner(working);
      if (working.gameEnded) {
        return working;
      }
    }

    final discardChoice = _bot.chooseDiscard(working.playerTwo.hand);
    if (discardChoice != null) {
      final nextHand = List<GameCardInstance>.from(working.playerTwo.hand)
        ..removeWhere((card) => card.instanceId == discardChoice.instanceId);
      final nextDiscard = List<GameCardInstance>.from(working.discardPile)
        ..insert(0, discardChoice);

      working = working.copyWith(
        playerTwo: working.playerTwo.copyWith(hand: nextHand),
        discardPile: nextDiscard,
      );
    }

    return _endTurn(working);
  }

  GameStateImpl _replaceActivePlayer(
    GameStateImpl state,
    CardPlayerState updatedPlayer,
  ) {
    if (state.activePlayer == GameParticipant.playerOne) {
      return state.copyWith(playerOne: updatedPlayer);
    }
    return state.copyWith(playerTwo: updatedPlayer);
  }

  GameStateImpl _endTurn(GameStateImpl state) {
    return state.copyWith(
      activePlayer: state.activePlayer == GameParticipant.playerOne
          ? GameParticipant.playerTwo
          : GameParticipant.playerOne,
      selectedHandIndexes: <int>{},
      hoveredHandIndex: null,
      hoveredHandIndexSet: true,
    );
  }

  GameStateImpl _checkWinner(GameStateImpl state) {
    if (state.playerOne.score >= setsToWin) {
      return state.copyWith(
        gameEnded: true,
        winner: GameParticipant.playerOne,
      );
    }
    if (state.playerTwo.score >= setsToWin) {
      return state.copyWith(
        gameEnded: true,
        winner: GameParticipant.playerTwo,
      );
    }
    return state;
  }
}