// /Users/mehekpatel/Documents/Websites/Card Game/card_game_app/lib/screens/game_page.dart

/// Main gameplay screen for Card Carnival.
///
/// This file contains:
/// - the GamePage widget and its state
/// - all core game logic and rules
/// - turn flow, draw/discard/submit actions
/// - bot logic and pass-and-play flow
/// - timer handling, penalties, and win checks
///
/// This is the main gameplay library file.
/// Shared models, layouts, and reusable gameplay widgets are split into
/// part files to keep this file easier to review.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/themes/all_theme_cards.dart';
import '../models/theme_card.dart';
import '../widgets/game_card.dart';
import 'game_rules.dart';
import 'game_rules_page.dart';

part 'game_page_models.dart';
part 'game_page_panels.dart';
part 'game_page_cards_and_actions.dart';
part 'game_page_overlays.dart';

enum GameMode {
  soloBot,
  passAndPlay,
  onlineComingSoon,
}

enum GameTimerMode {
  quick,
  standard,
  relaxed,
}

enum _BotDifficulty {
  easy,
  medium,
  hard,
}

class GamePage extends StatefulWidget {
  const GamePage({
    super.key,
    required this.themeId,
    required this.mode,
    required this.timerMode,
    this.playerCount = 2,
    this.playerNames = const <String>[],
  });

  final String themeId;
  final GameMode mode;
  final GameTimerMode timerMode;
  final int playerCount;
  final List<String> playerNames;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> with TickerProviderStateMixin {
  late final ThemeCardSet _theme;
  final math.Random _random = math.Random();
  final _BotDifficulty _botDifficulty = _BotDifficulty.hard;

  late List<_GameCardInstance> _deck;
  final List<_GameCardInstance> _discardPile = <_GameCardInstance>[];

  late List<List<_GameCardInstance>> _playerHands;
  late List<List<List<_GameCardInstance>>> _playerSubmittedSets;
  late List<String> _playerLabels;
  late List<Duration?> _playerRemainingTimes;

  final Set<int> _selectedHandIndexes = <int>{};

  late final AnimationController _celebrationController;
  late final List<_CelebrationItem> _celebrationItems;
  late final AnimationController _dangerBorderController;

  Timer? _turnTimer;
  Timer? _reshuffleBadgeTimer;
  Timer? _handoffDelayTimer;

  int? _hoveredHandIndex;
  int _nextCardInstanceId = 0;

  int _currentPlayerIndex = 0;
  final List<int> _finishedPlayerOrder = <int>[];
  int? _pendingNextPlayerIndex;
  bool _isBotThinking = false;
  bool _gameEnded = false;
  bool _showReshuffleBadge = false;
  bool _handoffRequired = false;
  bool _showPassDecision = false;
  bool _turnActionLocked = false;
  bool _autoSubmitSets = true;
  bool _warning11Shown = false;
  bool _warning12Shown = false;

  bool get _isSoloBot => widget.mode == GameMode.soloBot;
  bool get _isPassAndPlay => widget.mode == GameMode.passAndPlay;
  bool get _isWaitingToPass => _pendingNextPlayerIndex != null;
  bool get _isBotTurn => _isSoloBot && _currentPlayerIndex == 1;
  bool get _isHumanTurn => !_isBotTurn;
  bool get _isRelaxedMode => widget.timerMode == GameTimerMode.relaxed;

  int get _effectivePlayerCount {
    if (_isSoloBot) {
      return 2;
    }
    return widget.playerCount.clamp(2, 5);
  }

  int get _targetFinishedCountForGameEnd {
    return GameRules.targetFinishedCountForGameEnd(
      playerCount: _effectivePlayerCount,
      isSoloBot: _isSoloBot,
    );
  }

  List<_GameCardInstance> get _visibleHandCards {
    if (_isSoloBot) {
      return _playerHands[0];
    }
    return _playerHands[_currentPlayerIndex];
  }

  List<List<_GameCardInstance>> get _visibleSubmittedSets {
    if (_isSoloBot) {
      return _playerSubmittedSets[0];
    }
    return _playerSubmittedSets[_currentPlayerIndex];
  }

  String get _turnIndicatorLabel {
    if (_gameEnded) {
      final winner = _winnerIndex();
      if (winner == null) {
        return 'Game Over';
      }
      return _labelForPlayer(winner) == 'You'
          ? 'You Won'
          : '${_labelForPlayer(winner)} Won';
    }

    if (_handoffRequired && _isPassAndPlay) {
      return 'Pass to ${_labelForPlayer(_currentPlayerIndex)}';
    }

    if (_isSoloBot) {
      return _currentPlayerIndex == 0 ? 'Your Turn' : "Bot's Turn";
    }

    return "${_labelForPlayer(_currentPlayerIndex)}'s Turn";
  }

  String get _handTitle {
    if (_isSoloBot) {
      return 'Your Hand';
    }

    return "${GameRules.possessiveLabel(_labelForPlayer(_currentPlayerIndex))} Hand";
  }

  String get _submittedTitle => 'Visible Completed Sets';

  bool get _canUseTurnActions =>
      !_gameEnded &&
      !_handoffRequired &&
      !_isBotThinking &&
      !_isWaitingToPass &&
      !_turnActionLocked &&
      _isHumanTurn;

  bool get _canInteractWithCards => _canUseTurnActions;

  bool get _hasValidSelectedSet {
    if (_selectedHandIndexes.length != 3) {
      return false;
    }
    return _isValidThreeOfSameType(_selectedCardsInOrder());
  }

  bool get _hasInvalidThreeCardSelection {
    return _selectedHandIndexes.length == 3 && !_hasValidSelectedSet;
  }

  bool get _canDiscardNow => _canUseTurnActions;

  bool get _canDragSubmitSelectedSet =>
      _canUseTurnActions && _hasValidSelectedSet;

  bool get _shouldPulseDiscardZone =>
      _canDiscardNow && _selectedHandIndexes.length == 1;

  List<_OpponentViewData> get _opponentViews {
    final items = <_OpponentViewData>[];

    for (var i = 0; i < _effectivePlayerCount; i++) {
      final shouldSkip = _isSoloBot ? i == 0 : i == _currentPlayerIndex;
      if (shouldSkip) {
        continue;
      }

      items.add(
        _OpponentViewData(
          playerIndex: i,
          label: _labelForPlayer(i),
          handCount: _playerHands[i].length,
          setCount: _playerSubmittedSets[i].length,
          remainingTime: _playerRemainingTimes[i],
          isFinished: _isPlayerFinished(i),
          isCurrentTurn: i == _currentPlayerIndex,
        ),
      );
    }

    return items;
  }

  void _logFlow(String message) {
    debugPrint('[CARD_FLOW] $message');
  }

  _GameCardInstance _makeCardInstance(ThemeCardItem card) {
    return _GameCardInstance(
      instanceId: 'card_${_nextCardInstanceId++}',
      card: card,
    );
  }

  void _openRulesPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameRulesPage(themeId: widget.themeId),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _theme = getThemeCardSetById(widget.themeId);

    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _dangerBorderController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _celebrationItems = _buildCelebrationItems();
    _startNewGame();
  }

  @override
  void dispose() {
    _turnTimer?.cancel();
    _reshuffleBadgeTimer?.cancel();
    _handoffDelayTimer?.cancel();
    _celebrationController.dispose();
    _dangerBorderController.dispose();
    super.dispose();
  }

  List<_CelebrationItem> _buildCelebrationItems() {
    final colors = _celebrationPaletteForTheme();

    return List<_CelebrationItem>.generate(34, (index) {
      final isBalloon = index % 6 == 0;
      return _CelebrationItem(
        leftFactor: _random.nextDouble(),
        size: isBalloon
            ? 24 + _random.nextDouble() * 16
            : 8 + _random.nextDouble() * 10,
        durationFactor: 0.6 + _random.nextDouble() * 0.85,
        swayFactor: 8 + _random.nextDouble() * 22,
        rotationFactor: _random.nextDouble() * math.pi * 2,
        color: colors[index % colors.length],
        isBalloon: isBalloon,
      );
    });
  }

  List<Color> _celebrationPaletteForTheme() {
    switch (_theme.id) {
      case 'the_royal':
        return <Color>[
          _theme.primaryColor,
          _theme.secondaryColor,
          const Color(0xFFFFE5E5),
          const Color(0xFFF7C7C7),
          const Color(0xFFFFFFFF),
        ];
      case 'easter':
        return <Color>[
          _theme.primaryColor,
          _theme.secondaryColor,
          const Color(0xFFFFD6E7),
          const Color(0xFFD8FBE0),
          const Color(0xFFFFFFFF),
        ];
      case 'summer':
        return <Color>[
          _theme.primaryColor,
          _theme.secondaryColor,
          const Color(0xFFFFF0A8),
          const Color(0xFFB8F7FF),
          const Color(0xFFFFFFFF),
        ];
      case 'halloween':
        return <Color>[
          _theme.primaryColor,
          _theme.secondaryColor,
          const Color(0xFFFFA24C),
          const Color(0xFFFFE1C7),
          const Color(0xFFFFFFFF),
        ];
      case 'christmas':
        return <Color>[
          _theme.primaryColor,
          _theme.secondaryColor,
          const Color(0xFFFFD6D6),
          const Color(0xFFDDF8E0),
          const Color(0xFFFFFFFF),
        ];
      case 'forest':
        return <Color>[
          _theme.primaryColor,
          _theme.secondaryColor,
          const Color(0xFFCFE8C9),
          const Color(0xFFE7F5DD),
          const Color(0xFFFFFFFF),
        ];
      default:
        return <Color>[
          _theme.primaryColor,
          _theme.secondaryColor,
          Colors.white,
          Colors.amber,
          Colors.pink,
        ];
    }
  }

  void _startNewGame() {
    _celebrationController
      ..stop()
      ..reset();

    _dangerBorderController
      ..stop()
      ..reset();

    _turnTimer?.cancel();
    _reshuffleBadgeTimer?.cancel();
    _handoffDelayTimer?.cancel();

    _nextCardInstanceId = 0;
    _deck = _buildShuffledDeck();
    _discardPile.clear();

    _playerHands = List<List<_GameCardInstance>>.generate(
      _effectivePlayerCount,
      (_) => <_GameCardInstance>[],
    );

    _playerSubmittedSets = List<List<List<_GameCardInstance>>>.generate(
      _effectivePlayerCount,
      (_) => <List<_GameCardInstance>>[],
    );

    _playerLabels = List<String>.generate(_effectivePlayerCount, (index) {
      if (widget.playerNames.length == _effectivePlayerCount) {
        final custom = widget.playerNames[index].trim();
        if (custom.isNotEmpty) {
          return custom;
        }
      }

      if (_isSoloBot) {
        return index == 0 ? 'You' : 'Bot';
      }

      return 'Player ${index + 1}';
    });

    _selectedHandIndexes.clear();
    _hoveredHandIndex = null;
    _currentPlayerIndex = 0;
    _finishedPlayerOrder.clear();
    _isBotThinking = false;
    _gameEnded = false;
    _showReshuffleBadge = false;
    _handoffRequired = false;
    _showPassDecision = false;
    _pendingNextPlayerIndex = null;
    _warning11Shown = false;
    _warning12Shown = false;
    _autoSubmitSets = true;
    _turnActionLocked = false;

    _resetPlayerTimers();
    _dealInitialHands();

    _startTurnTimer();
    _syncDangerBorderPulse();
  }

  String _labelForPlayer(int index) => _playerLabels[index];

  String _possessiveLabelForPlayer(int index) {
    return GameRules.possessiveLabel(_labelForPlayer(index));
  }

  bool _isPlayerFinished(int index) {
    return _finishedPlayerOrder.contains(index) ||
        GameRules.isPlayerFinished(
          submittedSetCount: _playerSubmittedSets[index].length,
        );
  }

  int? _winnerIndex() {
    if (_finishedPlayerOrder.isNotEmpty) {
      return _finishedPlayerOrder.first;
    }

    for (var i = 0; i < _effectivePlayerCount; i++) {
      if (GameRules.isPlayerFinished(
        submittedSetCount: _playerSubmittedSets[i].length,
      )) {
        return i;
      }
    }
    return null;
  }

  Future<void> _showFirstFinisherPauseOverlay(int playerIndex) async {
    if (!mounted) {
      return;
    }

    _stopTurnTimer();

    final winnerLabel = _labelForPlayer(playerIndex);
    final navigator = Navigator.of(context, rootNavigator: true);

    unawaited(
      Future<void>.delayed(const Duration(seconds: 3), () {
        if (mounted && navigator.canPop()) {
          navigator.pop();
        }
      }),
    );

    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'First finisher',
      barrierColor: Colors.black.withOpacity(0.82),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 440),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.alphaBlend(
                      _theme.primaryColor.withOpacity(0.22),
                      const Color(0xFF14192C),
                    ),
                    Color.alphaBlend(
                      _theme.secondaryColor.withOpacity(0.18),
                      const Color(0xFF0F1426),
                    ),
                  ],
                ),
                border: Border.all(color: Colors.white.withOpacity(0.10)),
                boxShadow: [
                  BoxShadow(
                    color: _theme.primaryColor.withOpacity(0.22),
                    blurRadius: 28,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [_theme.primaryColor, _theme.secondaryColor],
                      ),
                      border: Border.all(color: Colors.white.withOpacity(0.14)),
                    ),
                    child: Icon(
                      Icons.emoji_events_rounded,
                      size: 40,
                      color: _bestTextColor(
                        _theme.primaryColor,
                        _theme.secondaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '$winnerLabel finished!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$winnerLabel reached ${GameRules.setsToWin} sets and is out of the round.\nThe remaining players will keep playing.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<bool> _registerCurrentPlayerFinishIfNeeded() async {
    if (!GameRules.isPlayerFinished(
      submittedSetCount: _playerSubmittedSets[_currentPlayerIndex].length,
    )) {
      return false;
    }

    if (_finishedPlayerOrder.contains(_currentPlayerIndex)) {
      return false;
    }

    _finishedPlayerOrder.add(_currentPlayerIndex);

    if (_isPassAndPlay && !_isSoloBot && _targetFinishedCountForGameEnd > 1) {
      await _showFirstFinisherPauseOverlay(_currentPlayerIndex);
    }

    return true;
  }

  bool _shouldEndGameAfterCurrentFinish() {
    return GameRules.shouldEndGame(
      finishedPlayerCount: _finishedPlayerOrder.length,
      targetFinishedCount: _targetFinishedCountForGameEnd,
    );
  }

  int get _minimumDeckSize {
    return GameRules.minimumDeckSize(_effectivePlayerCount);
  }

  List<_GameCardInstance> _buildShuffledDeck() {
    final cards = <_GameCardInstance>[];

    if (_theme.cards.isEmpty) {
      return cards;
    }

    while (cards.length < _minimumDeckSize) {
      for (final card in _theme.cards) {
        cards.add(_makeCardInstance(card));
      }
    }

    cards.shuffle(_random);
    return cards;
  }

  void _dealInitialHands() {
    for (var cardIndex = 0;
        cardIndex < GameRules.initialHandSize;
        cardIndex++) {
      for (var playerIndex = 0;
          playerIndex < _effectivePlayerCount;
          playerIndex++) {
        final card = _drawFromDeckInternal();
        if (card != null) {
          _playerHands[playerIndex].add(card);
        }
      }
    }

    _removeCompletedSetsFromOpeningHands();
  }

  void _removeCompletedSetsFromOpeningHands() {
    var changed = false;

    do {
      changed = false;

      for (var playerIndex = 0;
          playerIndex < _effectivePlayerCount;
          playerIndex++) {
        final openingSet = _findMatchingSet(_playerHands[playerIndex]);
        if (openingSet == null) {
          continue;
        }

        for (final card in openingSet) {
          _playerHands[playerIndex].removeWhere(
            (item) => item.instanceId == card.instanceId,
          );
        }

        _deck.addAll(openingSet);
        _deck.shuffle(_random);

        while (_playerHands[playerIndex].length < GameRules.initialHandSize) {
          final replacementCard = _drawFromDeckInternal();
          if (replacementCard == null) {
            break;
          }
          _playerHands[playerIndex].add(replacementCard);
        }

        changed = true;
      }
    } while (changed);
  }

  _GameCardInstance? _drawFromDeckInternal() {
    if (_deck.isEmpty) {
      _reshuffleDiscardIntoDeck();
    }
    if (_deck.isEmpty) {
      return null;
    }
    return _deck.removeLast();
  }

  void _reshuffleDiscardIntoDeck() {
    if (_discardPile.isEmpty) {
      return;
    }

    _deck = List<_GameCardInstance>.from(_discardPile);
    _discardPile.clear();
    _deck.shuffle(_random);
    _showReshuffleBadgeOnce();
  }

  void _showReshuffleBadgeOnce() {
    _reshuffleBadgeTimer?.cancel();

    if (!mounted) {
      return;
    }

    setState(() {
      _showReshuffleBadge = true;
    });

    _reshuffleBadgeTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) {
        return;
      }
      setState(() {
        _showReshuffleBadge = false;
      });
    });
  }

  Future<void> _showInfoDialog(String title, String message) async {
    if (!mounted) {
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(
                  _theme.primaryColor.withOpacity(0.24),
                  const Color(0xFF14192C),
                ),
                Color.alphaBlend(
                  _theme.secondaryColor.withOpacity(0.18),
                  const Color(0xFF0F1426),
                ),
              ],
            ),
            border: Border.all(color: Colors.white.withOpacity(0.10)),
            boxShadow: [
              BoxShadow(
                color: _theme.primaryColor.withOpacity(0.22),
                blurRadius: 28,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: _theme.secondaryColor.withOpacity(0.16),
                blurRadius: 34,
                spreadRadius: 3,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_theme.primaryColor, _theme.secondaryColor],
                  ),
                  border: Border.all(color: Colors.white.withOpacity(0.14)),
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 38,
                  color: _bestTextColor(_theme.primaryColor, _theme.secondaryColor),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: 140,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _theme.primaryColor,
                    foregroundColor: _bestTextColor(
                      _theme.primaryColor,
                      _theme.secondaryColor,
                    ),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Got it'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _victoryText(String winnerLabel) {
    if (_isPassAndPlay) {
      return '$winnerLabel reached ${GameRules.setsToWin} sets first.';
    }

    final won = winnerLabel != 'Bot';

    switch (_theme.id) {
      case 'the_royal':
        return won
            ? 'A classic win. The Royal set still rules.'
            : 'The bot claimed the classic crown this round.';
      case 'easter':
        return won
            ? 'Soft, bright, and cheerful. You hopped to victory.'
            : 'The bot gathered the prettier basket this time.';
      case 'summer':
        return won
            ? 'Sunny moves and tidal timing. You owned the summer table.'
            : 'The bot caught the summer wave first.';
      case 'halloween':
        return won
            ? 'Spooky sharp. You stitched together the winning set.'
            : 'The bot haunted this round and got there first.';
      case 'christmas':
        return won
            ? 'Festive and fierce. You wrapped up the win beautifully.'
            : 'The bot sleighed this round.';
      case 'forest':
        return won
            ? 'Calm and clever. You ruled the forest floor.'
            : 'The bot found the path to victory first.';
      default:
        return won
            ? 'Beautiful set building. You reached ${GameRules.setsToWin} sets first.'
            : 'The bot reached ${GameRules.setsToWin} sets first this round.';
    }
  }

  Future<void> _showGameOverDialog(String winnerLabel) async {
    if (!mounted) {
      return;
    }

    final isHumanWinner = winnerLabel != 'Bot';

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              constraints: const BoxConstraints(maxWidth: 470),
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.alphaBlend(
                      _theme.primaryColor.withOpacity(0.22),
                      const Color(0xFF14192C),
                    ),
                    Color.alphaBlend(
                      _theme.secondaryColor.withOpacity(0.18),
                      const Color(0xFF0F1426),
                    ),
                  ],
                ),
                border: Border.all(color: Colors.white.withOpacity(0.10)),
                boxShadow: [
                  BoxShadow(
                    color: _theme.primaryColor.withOpacity(0.24),
                    blurRadius: 34,
                    spreadRadius: 4,
                  ),
                  BoxShadow(
                    color: _theme.secondaryColor.withOpacity(0.16),
                    blurRadius: 40,
                    spreadRadius: 6,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 86,
                    height: 86,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          _theme.primaryColor,
                          _theme.secondaryColor,
                        ],
                      ),
                      border: Border.all(color: Colors.white.withOpacity(0.14)),
                      boxShadow: [
                        BoxShadow(
                          color: _theme.primaryColor.withOpacity(0.28),
                          blurRadius: 22,
                          spreadRadius: 2,
                        ),
                        BoxShadow(
                          color: _theme.secondaryColor.withOpacity(0.20),
                          blurRadius: 28,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Icon(
                      isHumanWinner
                          ? Icons.emoji_events_rounded
                          : Icons.sports_martial_arts_rounded,
                      size: 42,
                      color: _bestTextColor(
                        _theme.primaryColor,
                        _theme.secondaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '$winnerLabel Won!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _victoryText(winnerLabel),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.alphaBlend(
                            _theme.primaryColor.withOpacity(0.18),
                            Colors.white.withOpacity(0.06),
                          ),
                          Color.alphaBlend(
                            _theme.secondaryColor.withOpacity(0.14),
                            Colors.white.withOpacity(0.04),
                          ),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.12),
                      ),
                    ),
                    child: Builder(
                      builder: (context) {
                        final orderedIndexes = <int>[
                          ..._finishedPlayerOrder,
                          ...List<int>.generate(_effectivePlayerCount, (index) => index)
                              .where((index) => !_finishedPlayerOrder.contains(index)),
                        ];

                        return Column(
                          children: List<Widget>.generate(orderedIndexes.length, (position) {
                            final index = orderedIndexes[position];

                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: position == orderedIndexes.length - 1 ? 0 : 10,
                              ),
                              child: _DialogScoreRow(
                                label: '${position + 1}. ${_possessiveLabelForPlayer(index)} Sets',
                                value: '${_playerSubmittedSets[index].length}',
                              ),
                            );
                          }),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _GameOverActionButton(
                          label: 'Stay Here',
                          color: Color.alphaBlend(
                            _theme.secondaryColor.withOpacity(0.35),
                            _theme.primaryColor,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _GameOverActionButton(
                          label: 'Rematch',
                          color: _theme.primaryColor,
                          onPressed: () {
                            Navigator.of(context).pop();
                            setState(_startNewGame);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _GameOverActionButton(
                    label: 'Back Home',
                    color: Color.alphaBlend(
                      _theme.primaryColor.withOpacity(0.45),
                      _theme.secondaryColor.withOpacity(0.55),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ),
            _EndGameSparkle(
              top: -8,
              left: 24,
              icon: Icons.auto_awesome_rounded,
              size: 22,
              color: _theme.secondaryColor,
            ),
            _EndGameSparkle(
              top: 24,
              right: 28,
              icon: Icons.star_rounded,
              size: 18,
              color: _theme.primaryColor,
            ),
            _EndGameSparkle(
              bottom: 78,
              left: -10,
              icon: Icons.auto_awesome,
              size: 20,
              color: Colors.white70,
            ),
            _EndGameSparkle(
              bottom: 36,
              right: -8,
              icon: Icons.celebration_rounded,
              size: 22,
              color: _theme.secondaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _checkForGameEnd() async {
    if (_gameEnded) {
      return true;
    }

    final currentPlayerJustFinished = await _registerCurrentPlayerFinishIfNeeded();

    if (!currentPlayerJustFinished) {
      return false;
    }

    if (_shouldEndGameAfterCurrentFinish()) {
      _turnTimer?.cancel();

      setState(() {
        _gameEnded = true;
        _isBotThinking = false;
        _selectedHandIndexes.clear();
        _hoveredHandIndex = null;
        _handoffRequired = false;
        _showPassDecision = false;
        _pendingNextPlayerIndex = null;
      });
      _syncDangerBorderPulse();

      _celebrationController.repeat();
      await _showGameOverDialog(_labelForPlayer(_winnerIndex()!));
      return true;
    }

    return false;
  }

  void _setAutoSubmitSets(bool value) {
    setState(() {
      _autoSubmitSets = value;
    });

    if (_autoSubmitSets && _canUseTurnActions) {
      unawaited(_autoSubmitAndEndTurnIfNeeded());
    }
  }

  Future<void> _autoSubmitAndEndTurnIfNeeded() async {
    final submittedAny = await _autoSubmitAllSetsForCurrentPlayer();

    if (!mounted || _gameEnded) {
      return;
    }

    if (submittedAny) {
      await _endCurrentTurn();
    }
  }

  Duration? _initialDurationForTimerMode() {
    switch (widget.timerMode) {
      case GameTimerMode.quick:
        return const Duration(minutes: 10);
      case GameTimerMode.standard:
        return const Duration(minutes: 15);
      case GameTimerMode.relaxed:
        return null;
    }
  }

  void _resetPlayerTimers() {
    final initial = _initialDurationForTimerMode();
    _playerRemainingTimes = List<Duration?>.filled(_effectivePlayerCount, initial);
  }

  Duration? get _activePlayerRemainingTime =>
      _playerRemainingTimes[_currentPlayerIndex];

  Duration? _visiblePlayerRemainingTime() {
    if (_isSoloBot) {
      return _playerRemainingTimes[0];
    }
    return _playerRemainingTimes[_currentPlayerIndex];
  }

  String _formatRemainingTime(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  bool get _shouldShowDangerBorder {
    if (_isRelaxedMode || _gameEnded || _handoffRequired) {
      return false;
    }

    final remaining = _visiblePlayerRemainingTime();
    if (remaining == null) {
      return false;
    }

    return remaining > Duration.zero && remaining <= const Duration(seconds: 15);
  }

  void _syncDangerBorderPulse() {
    if (_shouldShowDangerBorder) {
      if (!_dangerBorderController.isAnimating) {
        _dangerBorderController.repeat(reverse: true);
      }
      return;
    }

    if (_dangerBorderController.isAnimating) {
      _dangerBorderController.stop();
      _dangerBorderController.reset();
    }
  }

  void _stopTurnTimer() {
    _turnTimer?.cancel();
    _syncDangerBorderPulse();
  }

  void _startTurnTimer() {
    _turnTimer?.cancel();

    if (_gameEnded || _handoffRequired || _isRelaxedMode) {
      _syncDangerBorderPulse();
      return;
    }

    _turnTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (!mounted || _gameEnded || _handoffRequired) {
        timer.cancel();
        return;
      }

      final current = _activePlayerRemainingTime;
      if (current == null) {
        timer.cancel();
        return;
      }

      if (current <= const Duration(seconds: 1)) {
        timer.cancel();

        setState(() {
          _playerRemainingTimes[_currentPlayerIndex] = Duration.zero;
        });
        _syncDangerBorderPulse();

        await _handleTimerExpired();
        return;
      }

      setState(() {
        _playerRemainingTimes[_currentPlayerIndex] =
            current - const Duration(seconds: 1);
      });
      _syncDangerBorderPulse();
    });

    _syncDangerBorderPulse();
  }

  Future<void> _handleTimerExpired() async {
    if (_gameEnded) {
      return;
    }

    _turnTimer?.cancel();

    final loserIndex = _currentPlayerIndex;
    final winnerIndex = _nextActivePlayerIndex(after: loserIndex);

    setState(() {
      _gameEnded = true;
      _isBotThinking = false;
      _selectedHandIndexes.clear();
      _hoveredHandIndex = null;
      _handoffRequired = false;
    });
    _syncDangerBorderPulse();

    final loserLabel = _labelForPlayer(loserIndex);
    final winnerLabel = _labelForPlayer(winnerIndex);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 430),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(
                  _theme.primaryColor.withOpacity(0.22),
                  const Color(0xFF14192C),
                ),
                Color.alphaBlend(
                  _theme.secondaryColor.withOpacity(0.18),
                  const Color(0xFF0F1426),
                ),
              ],
            ),
            border: Border.all(color: Colors.white.withOpacity(0.10)),
            boxShadow: [
              BoxShadow(
                color: _theme.primaryColor.withOpacity(0.20),
                blurRadius: 28,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: _theme.secondaryColor.withOpacity(0.14),
                blurRadius: 32,
                spreadRadius: 3,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Time Up',
                style: GoogleFonts.playfairDisplay(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '$loserLabel ran out of time.\n$winnerLabel wins.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              ...List<Widget>.generate(_effectivePlayerCount, (index) {
                final time = _playerRemainingTimes[index];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == _effectivePlayerCount - 1 ? 0 : 10,
                  ),
                  child: _DialogScoreRow(
                    label: '${_possessiveLabelForPlayer(index)} Time',
                    value: time == null ? '—' : _formatRemainingTime(time),
                  ),
                );
              }),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _GameOverActionButton(
                      label: 'Go Home',
                      color: Color.alphaBlend(
                        _theme.secondaryColor.withOpacity(0.35),
                        _theme.primaryColor,
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _GameOverActionButton(
                      label: 'Rematch',
                      color: _theme.primaryColor,
                      onPressed: () {
                        Navigator.of(context).pop();
                        setState(_startNewGame);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _nextActivePlayerIndex({required int after}) {
    var next = after;

    for (var i = 0; i < _effectivePlayerCount; i++) {
      next = (next + 1) % _effectivePlayerCount;
      if (!_isPlayerFinished(next)) {
        return next;
      }
    }

    return after;
  }

  void _resetTurnPhaseState() {
    _warning11Shown = false;
    _warning12Shown = false;
    _selectedHandIndexes.clear();
    _hoveredHandIndex = null;
  }

  Future<void> _showWarning11() async {
    await _showInfoDialog(
      'Warning',
      'You have ${GameRules.warningHandCount} cards. If you reach ${GameRules.penaltyHandCount}, ${GameRules.penaltyHandCount - GameRules.handCountAfterPenalty} random cards will be discarded and your hand will be reduced to ${GameRules.handCountAfterPenalty}.',
    );
  }

  Future<void> _showWarning12() async {
    await _showInfoDialog(
      'Final Warning',
      'You have ${GameRules.penaltyHandCount} cards. ${GameRules.penaltyHandCount - GameRules.handCountAfterPenalty} random cards will now be discarded and your hand will be reduced to ${GameRules.handCountAfterPenalty}.',
    );
  }

  Future<bool> _apply12CardPenaltyIfNeeded({
    required bool showDialogs,
  }) async {
    final completedSets = _playerSubmittedSets[_currentPlayerIndex].length;
    final hand = List<_GameCardInstance>.from(_playerHands[_currentPlayerIndex]);

    if (!GameRules.shouldApplyPenalty(
      completedSets: completedSets,
      handCount: hand.length,
    )) {
      return false;
    }

    hand.shuffle(_random);
    final removedCount = GameRules.discardedCardCountForPenalty(hand.length);
    final removed = hand.take(removedCount).toList();
    final kept = hand.skip(removedCount).toList();

    setState(() {
      _playerHands[_currentPlayerIndex] = kept;
      for (final card in removed) {
        _discardPile.insert(0, card);
      }
      _selectedHandIndexes.clear();
      _hoveredHandIndex = null;
    });

    if (showDialogs) {
      await _showInfoDialog(
        'Penalty Applied',
        'You reached ${GameRules.penaltyHandCount} cards with 0 completed sets, so $removedCount random cards were discarded and your hand was reduced to ${GameRules.handCountAfterPenalty}.',
      );
    }

    return true;
  }

  Future<void> _showHandWarningsIfNeeded({
    required bool showDialogs,
  }) async {
    if (!showDialogs) {
      return;
    }

    final completedSets = _playerSubmittedSets[_currentPlayerIndex].length;
    final handCount = _playerHands[_currentPlayerIndex].length;

    if (completedSets != 0 || handCount > GameRules.penaltyHandCount) {
      return;
    }

    if (GameRules.shouldShowFinalWarning(
      completedSets: completedSets,
      handCount: handCount,
    ) &&
        !_warning12Shown) {
      _warning12Shown = true;
      _warning11Shown = true;
      await _showWarning12();
      return;
    }

    if (GameRules.shouldShowWarning(
      completedSets: completedSets,
      handCount: handCount,
    ) &&
        !_warning11Shown) {
      _warning11Shown = true;
      await _showWarning11();
    }
  }

  Future<bool> _autoSubmitAllSetsForCurrentPlayer() async {
    var submittedAny = false;

    while (true) {
      final nextSet = _findMatchingSet(_playerHands[_currentPlayerIndex]);
      if (nextSet == null) {
        return submittedAny;
      }

      submittedAny = true;

      setState(() {
        final nextHand = List<_GameCardInstance>.from(
          _playerHands[_currentPlayerIndex],
        );
        for (final card in nextSet) {
          nextHand.removeWhere((item) => item.instanceId == card.instanceId);
        }
        _playerHands[_currentPlayerIndex] = nextHand;
        _playerSubmittedSets[_currentPlayerIndex].add(nextSet);
        _selectedHandIndexes.clear();
        _hoveredHandIndex = null;
      });

      if (await _checkForGameEnd()) {
        return true;
      }

      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (!mounted || _gameEnded) {
        return true;
      }
    }
  }

  void _toggleSelectedCard(int index) {
    if (!_canInteractWithCards) {
      return;
    }

    setState(() {
      if (_selectedHandIndexes.contains(index)) {
        _selectedHandIndexes.remove(index);
      } else {
        _selectedHandIndexes.add(index);
      }
    });
  }

  void _setHoveredHandIndex(int? index) {
    if (!_canInteractWithCards || _hoveredHandIndex == index) {
      return;
    }

    setState(() {
      _hoveredHandIndex = index;
    });
  }

  void _clearSelectedCards() {
    if (!_canInteractWithCards) {
      return;
    }

    setState(() {
      _selectedHandIndexes.clear();
      _hoveredHandIndex = null;
    });
  }

  Future<void> _arrangeHandCards() async {
    if (_gameEnded || _handoffRequired || _visibleHandCards.isEmpty) {
      return;
    }

    setState(() {
      final hand = List<_GameCardInstance>.from(_visibleHandCards);
      final selectedIds = _selectedHandIndexes
          .where((index) => index >= 0 && index < hand.length)
          .map((index) => hand[index].instanceId)
          .toSet();

      final counts = <String, int>{};
      for (final card in hand) {
        final key = _cardGroupKey(card);
        counts[key] = (counts[key] ?? 0) + 1;
      }

      hand.sort((a, b) {
        final aKey = _cardGroupKey(a);
        final bKey = _cardGroupKey(b);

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

      _playerHands[_currentPlayerIndex] = hand;

      _selectedHandIndexes
        ..clear()
        ..addAll(
          List<int>.generate(hand.length, (i) => i)
              .where((i) => selectedIds.contains(hand[i].instanceId)),
        );

      _hoveredHandIndex = null;
    });

    if (_autoSubmitSets && _canUseTurnActions) {
      await _autoSubmitAndEndTurnIfNeeded();
    }
  }

  List<_GameCardInstance> _selectedCardsInOrder() {
    final sortedIndexes = _selectedHandIndexes.toList()..sort();
    final hand = _visibleHandCards;
    return sortedIndexes
        .where((index) => index >= 0 && index < hand.length)
        .map((index) => hand[index])
        .toList();
  }

  void _removeSelectedCardsFromVisibleHand() {
    final hand = List<_GameCardInstance>.from(_visibleHandCards);
    final sortedIndexes = _selectedHandIndexes.toList()
      ..sort((a, b) => b.compareTo(a));

    for (final index in sortedIndexes) {
      if (index >= 0 && index < hand.length) {
        hand.removeAt(index);
      }
    }

    _playerHands[_currentPlayerIndex] = hand;
    _selectedHandIndexes.clear();
    _hoveredHandIndex = null;
  }

  String _cardGroupKey(_GameCardInstance card) {
    return GameRules.cardGroupKey(
      cardId: card.card.id,
      cardName: card.card.name,
    );
  }

  bool _isValidThreeOfSameType(List<_GameCardInstance> cards) {
    if (cards.length != 3) {
      return false;
    }

    final firstKey = _cardGroupKey(cards.first);
    return cards.every((card) => _cardGroupKey(card) == firstKey);
  }

  List<_GameCardInstance>? _findMatchingSet(List<_GameCardInstance> cards) {
    final grouped = <String, List<_GameCardInstance>>{};

    for (final card in cards) {
      grouped.putIfAbsent(_cardGroupKey(card), () => <_GameCardInstance>[])
          .add(card);
    }

    for (final entry in grouped.entries) {
      if (entry.value.length >= 3) {
        return entry.value.take(3).toList();
      }
    }

    return null;
  }

  Map<String, int> _countCardTypes(List<_GameCardInstance> cards) {
    final counts = <String, int>{};
    for (final card in cards) {
      final key = _cardGroupKey(card);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  Set<String> _humanWantedKeys() {
    final wanted = <String>{};
    if (_playerSubmittedSets.isEmpty) {
      return wanted;
    }

    final humanSets = _playerSubmittedSets[0];
    final humanHand = _playerHands[0];

    for (final set in humanSets) {
      if (set.isNotEmpty) {
        wanted.add(_cardGroupKey(set.first));
      }
    }

    final playerCounts = _countCardTypes(humanHand);
    for (final entry in playerCounts.entries) {
      if (entry.value >= 2) {
        wanted.add(entry.key);
      }
    }

    return wanted;
  }

  double _botDiscardPenaltyForPlayerNeed(_GameCardInstance card) {
    if (_botDifficulty != _BotDifficulty.hard) {
      return 0;
    }

    final playerWanted = _humanWantedKeys();
    return playerWanted.contains(_cardGroupKey(card)) ? 3.5 : 0;
  }

  double _botCardKeepScore(
    _GameCardInstance card,
    List<_GameCardInstance> hand,
  ) {
    final counts = _countCardTypes(hand);
    final groupSize = counts[_cardGroupKey(card)] ?? 0;

    switch (_botDifficulty) {
      case _BotDifficulty.easy:
        if (groupSize >= 3) {
          return 6;
        }
        if (groupSize == 2) {
          return 2;
        }
        return 0;
      case _BotDifficulty.medium:
        if (groupSize >= 3) {
          return 10;
        }
        if (groupSize == 2) {
          return 5;
        }
        return 1;
      case _BotDifficulty.hard:
        if (groupSize >= 3) {
          return 14;
        }
        if (groupSize == 2) {
          return 8;
        }
        return 1.5;
    }
  }

  double _botDiscardScore(
    _GameCardInstance card,
    List<_GameCardInstance> hand,
    int index,
  ) {
    final keepScore = _botCardKeepScore(card, hand);
    final lateHandBonus = index / 100;
    final playerNeedPenalty = _botDiscardPenaltyForPlayerNeed(card);
    return keepScore + playerNeedPenalty - lateHandBonus;
  }

  _GameCardInstance? _botChooseDiscard() {
    final botHand = _playerHands[1];
    if (botHand.isEmpty) {
      return null;
    }

    if (_botDifficulty == _BotDifficulty.easy) {
      final counts = _countCardTypes(botHand);

      for (var i = botHand.length - 1; i >= 0; i--) {
        final card = botHand[i];
        if ((counts[_cardGroupKey(card)] ?? 0) == 1) {
          return card;
        }
      }

      return botHand.last;
    }

    _GameCardInstance? bestCard;
    double? bestScore;

    for (var i = 0; i < botHand.length; i++) {
      final card = botHand[i];
      final score = _botDiscardScore(card, botHand, i);

      if (bestScore == null || score < bestScore) {
        bestScore = score;
        bestCard = card;
      }
    }

    return bestCard;
  }

  Future<void> _drawCard() async {
    if (!_canUseTurnActions) {
      return;
    }

    setState(() {
      _turnActionLocked = true;
    });

    final drawn = _drawFromDeckInternal();
    if (drawn == null) {
      setState(() {
        _turnActionLocked = false;
      });

      await _showInfoDialog(
        'Deck Empty',
        'There are no cards left to draw.',
      );
      return;
    }

    setState(() {
      _playerHands[_currentPlayerIndex].add(drawn);
    });

    await _showHandWarningsIfNeeded(showDialogs: true);

    final penalized = await _apply12CardPenaltyIfNeeded(showDialogs: true);
    if (penalized) {
      await _endCurrentTurn();
      return;
    }

    if (_autoSubmitSets) {
      await _autoSubmitAllSetsForCurrentPlayer();
      if (_gameEnded) {
        return;
      }
    }

    await _endCurrentTurn();
  }

  Future<void> _takeDiscardTopCard() async {
    if (!_canUseTurnActions) {
      return;
    }

    await _showInfoDialog(
      'Draw Pile Only',
      'Players can only draw from the draw pile.',
    );
  }

  Future<void> _submitSelectedCards() async {
    if (!_canUseTurnActions) {
      return;
    }
    if (_selectedHandIndexes.isEmpty || _visibleHandCards.isEmpty) {
      return;
    }

    final selectedCards = _selectedCardsInOrder();

    if (!_isValidThreeOfSameType(selectedCards)) {
      await _showInfoDialog(
        'Invalid Set',
        'You can only submit exactly 3 matching cards.',
      );
      return;
    }

    setState(() {
      _playerSubmittedSets[_currentPlayerIndex].add(selectedCards);
      _removeSelectedCardsFromVisibleHand();
    });

    final ended = await _checkForGameEnd();
    if (ended) {
      return;
    }

    await _endCurrentTurn();
  }

  Future<void> _discardSelectedCards() async {
    if (!_canUseTurnActions) {
      return;
    }

    if (_selectedHandIndexes.length != 1) {
      await _showInfoDialog(
        'Discard One Card',
        'Select exactly one card to discard and end your turn.',
      );
      return;
    }

    final discarded = _selectedCardsInOrder().single;

    setState(() {
      _removeSelectedCardsFromVisibleHand();
      _discardPile.insert(0, discarded);
    });

    await _endCurrentTurn();
  }

  Future<void> _discardDraggedCard(_GameCardInstance card) async {
    if (!_canUseTurnActions) {
      return;
    }

    final hand = List<_GameCardInstance>.from(_visibleHandCards);
    final index = hand.indexWhere((item) => item.instanceId == card.instanceId);
    if (index == -1) {
      return;
    }

    setState(() {
      hand.removeAt(index);
      _playerHands[_currentPlayerIndex] = hand;
      _discardPile.insert(0, card);
      _selectedHandIndexes.clear();
      _hoveredHandIndex = null;
    });

    await _endCurrentTurn();
  }

  Future<void> _submitDraggedCard(_GameCardInstance card) async {
    if (!_canUseTurnActions) {
      return;
    }

    if (_hasValidSelectedSet) {
      await _submitSelectedCards();
      return;
    }

    await _showInfoDialog(
      'Need 3 Matching Cards',
      'Select exactly 3 matching cards, then drag one onto the submitted area or press Submit Selected 3.',
    );
  }

  Future<void> _endCurrentTurn() async {
    _stopTurnTimer();

    if (_gameEnded) {
      return;
    }

    if (_isSoloBot) {
      setState(() {
        _currentPlayerIndex = 1;
        _isBotThinking = true;
        _resetTurnPhaseState();
      });
      _syncDangerBorderPulse();
      await _runBotTurn();
      return;
    }

    final nextPlayer = _nextActivePlayerIndex(after: _currentPlayerIndex);

    if (nextPlayer == _currentPlayerIndex &&
        _isPlayerFinished(_currentPlayerIndex)) {
      return;
    }

    setState(() {
      _resetTurnPhaseState();
    });

    _syncDangerBorderPulse();
    _schedulePassOverlayForNextPlayer(nextPlayer);
  }

  Future<void> _runBotTurn() async {
    _startTurnTimer();

    await Future<void>.delayed(
      Duration(
        milliseconds: switch (_botDifficulty) {
          _BotDifficulty.easy => 850,
          _BotDifficulty.medium => 700,
          _BotDifficulty.hard => 520,
        },
      ),
    );

    if (!mounted || _gameEnded) {
      return;
    }

    final botDraw = _drawFromDeckInternal();
    if (botDraw != null) {
      setState(() {
        _playerHands[1].add(botDraw);
      });
    }

    final penalized = await _apply12CardPenaltyIfNeeded(showDialogs: false);
    if (penalized) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted || _gameEnded) {
        return;
      }

      _stopTurnTimer();
      setState(() {
        _currentPlayerIndex = 0;
        _isBotThinking = false;
        _turnActionLocked = false;
        _resetTurnPhaseState();
      });
      _syncDangerBorderPulse();
      _startTurnTimer();
      return;
    }

    final submittedAny = await _autoSubmitAllSetsForCurrentPlayer();
    if (_gameEnded) {
      return;
    }

    if (!submittedAny) {
      final discardCard = _botChooseDiscard();
      if (discardCard != null) {
        setState(() {
          _playerHands[1].removeWhere(
            (item) => item.instanceId == discardCard.instanceId,
          );
          _discardPile.insert(0, discardCard);
        });
      }
    }

    await Future<void>.delayed(
      Duration(
        milliseconds: switch (_botDifficulty) {
          _BotDifficulty.easy => 900,
          _BotDifficulty.medium => 800,
          _BotDifficulty.hard => 650,
        },
      ),
    );

    if (!mounted || _gameEnded) {
      return;
    }

    _stopTurnTimer();

    setState(() {
      _currentPlayerIndex = 0;
      _isBotThinking = false;
      _turnActionLocked = false;
      _resetTurnPhaseState();
    });
    _syncDangerBorderPulse();
    _startTurnTimer();
  }

  void _stayOnCurrentScreen() {
    if (_gameEnded) {
      return;
    }

    setState(() {
      _showPassDecision = false;
    });
  }

  void _passToNextPlayer() {
    if (_gameEnded || _pendingNextPlayerIndex == null) {
      return;
    }

    final nextPlayer = _pendingNextPlayerIndex!;

    setState(() {
      _currentPlayerIndex = nextPlayer;
      _pendingNextPlayerIndex = null;
      _showPassDecision = false;
      _handoffRequired = true;
      _resetTurnPhaseState();
    });
    _syncDangerBorderPulse();

    _logFlow('manual pass -> ${_labelForPlayer(nextPlayer)}');
  }

  void _startPassAndPlayTurn() {
    if (_gameEnded || !_handoffRequired) {
      return;
    }

    setState(() {
      _handoffRequired = false;
      _turnActionLocked = false;
      _resetTurnPhaseState();
    });

    _syncDangerBorderPulse();
    _startTurnTimer();
    _logFlow('manual handoff completed -> ${_labelForPlayer(_currentPlayerIndex)}');
  }

  void _schedulePassOverlayForNextPlayer(int nextPlayer) {
    _handoffDelayTimer?.cancel();

    _handoffDelayTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted || _gameEnded || _isSoloBot) {
        return;
      }

      setState(() {
        _pendingNextPlayerIndex = nextPlayer;
        _showPassDecision = true;
        _handoffRequired = false;
        _resetTurnPhaseState();
      });
      _syncDangerBorderPulse();

      _logFlow(
        'turn ended for ${_labelForPlayer(_currentPlayerIndex)}; waiting to pass to ${_labelForPlayer(nextPlayer)}',
      );
    });
  }

  void _quitGame() {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(
                  _theme.primaryColor.withOpacity(0.22),
                  const Color(0xFF14192C),
                ),
                Color.alphaBlend(
                  _theme.secondaryColor.withOpacity(0.18),
                  const Color(0xFF0F1426),
                ),
              ],
            ),
            border: Border.all(color: Colors.white.withOpacity(0.10)),
            boxShadow: [
              BoxShadow(
                color: _theme.primaryColor.withOpacity(0.20),
                blurRadius: 28,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Quit Game?',
                style: GoogleFonts.playfairDisplay(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Are you sure you want to leave this game?',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _theme.primaryColor,
                        foregroundColor: _bestTextColor(
                          _theme.primaryColor,
                          _theme.secondaryColor,
                        ),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Quit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget? _buildHeaderScoreWidget() {
    if (_effectivePlayerCount == 2) {
      return _DualScoreBadge(
        leftLabel: _labelForPlayer(0) == 'You' ? 'You' : 'P1',
        leftScore: _playerSubmittedSets[0].length,
        rightLabel: _labelForPlayer(1) == 'Bot' ? 'Bot' : 'P2',
        rightScore: _playerSubmittedSets[1].length,
      );
    }

    return _ScoreBadge(score: _finishedPlayerOrder.length);
  }

  Widget? _buildHandTimerWidget() {
    if (_isRelaxedMode) {
      return null;
    }

    final remaining = _visiblePlayerRemainingTime();
    if (remaining == null) {
      return null;
    }

    return _TimerCornerBadge(
      label: _formatRemainingTime(remaining),
      isUrgent: remaining > Duration.zero && remaining <= const Duration(seconds: 15),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 1100;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _theme.primaryColor.withOpacity(0.30),
                  _theme.secondaryColor.withOpacity(0.16),
                  const Color(0xFF090B1A),
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                child: Column(
                  children: [
                    _GameTopBar(
                      theme: _theme,
                      statusLabel: _turnIndicatorLabel,
                      isPlayerTurn: _canUseTurnActions,
                      onQuit: _quitGame,
                      onRules: _openRulesPage,
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: isWide
                          ? _WideGameLayout(
                              theme: _theme,
                              handTitle: _handTitle,
                              submittedTitle: _submittedTitle,
                              handCards: _visibleHandCards,
                              discardPile: _discardPile,
                              submittedSets: _visibleSubmittedSets,
                              selectedHandIndexes: _selectedHandIndexes,
                              hoveredHandIndex: _hoveredHandIndex,
                              onCardTap: _toggleSelectedCard,
                              onCardHoverChanged: _setHoveredHandIndex,
                              onDrawTap: _drawCard,
                              onDiscardPileTap: _takeDiscardTopCard,
                              onDiscardSelectedTap: _discardSelectedCards,
                              onSubmitSelectedTap: _submitSelectedCards,
                              onClearSelectionTap: _clearSelectedCards,
                              onArrangeCardsTap: _arrangeHandCards,
                              onDiscardDraggedCard: _discardDraggedCard,
                              onSubmitDraggedCard: _submitDraggedCard,
                              actionsEnabled: _canUseTurnActions,
                              canArrangeAnytime: !_gameEnded && !_handoffRequired,
                              headerScoreWidget: _buildHeaderScoreWidget(),
                              showReshuffleBadge: _showReshuffleBadge,
                              canSubmitSelected: _hasValidSelectedSet,
                              hasInvalidThreeCardSelection:
                                  _hasInvalidThreeCardSelection,
                              canDragSubmitSelectedSet:
                                  _canDragSubmitSelectedSet,
                              shouldPulseDiscard: _shouldPulseDiscardZone,
                              gameEnded: _gameEnded,
                              autoSubmitEnabled: _autoSubmitSets,
                              onAutoSubmitChanged: _setAutoSubmitSets,
                              handHeaderWidget: _buildHandTimerWidget(),
                              opponents: _opponentViews,
                            )
                          : _NarrowGameLayout(
                              theme: _theme,
                              handTitle: _handTitle,
                              submittedTitle: _submittedTitle,
                              handCards: _visibleHandCards,
                              discardPile: _discardPile,
                              submittedSets: _visibleSubmittedSets,
                              selectedHandIndexes: _selectedHandIndexes,
                              hoveredHandIndex: _hoveredHandIndex,
                              onCardTap: _toggleSelectedCard,
                              onCardHoverChanged: _setHoveredHandIndex,
                              onDrawTap: _drawCard,
                              onDiscardPileTap: _takeDiscardTopCard,
                              onDiscardSelectedTap: _discardSelectedCards,
                              onSubmitSelectedTap: _submitSelectedCards,
                              onClearSelectionTap: _clearSelectedCards,
                              onArrangeCardsTap: _arrangeHandCards,
                              onDiscardDraggedCard: _discardDraggedCard,
                              onSubmitDraggedCard: _submitDraggedCard,
                              actionsEnabled: _canUseTurnActions,
                              canArrangeAnytime: !_gameEnded && !_handoffRequired,
                              headerScoreWidget: _buildHeaderScoreWidget(),
                              showReshuffleBadge: _showReshuffleBadge,
                              canSubmitSelected: _hasValidSelectedSet,
                              hasInvalidThreeCardSelection:
                                  _hasInvalidThreeCardSelection,
                              canDragSubmitSelectedSet:
                                  _canDragSubmitSelectedSet,
                              shouldPulseDiscard: _shouldPulseDiscardZone,
                              gameEnded: _gameEnded,
                              autoSubmitEnabled: _autoSubmitSets,
                              onAutoSubmitChanged: _setAutoSubmitSets,
                              handHeaderWidget: _buildHandTimerWidget(),
                              opponents: _opponentViews,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_shouldShowDangerBorder)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _dangerBorderController,
                  builder: (context, _) {
                    final opacity = 0.28 + (_dangerBorderController.value * 0.72);

                    return Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.redAccent.withOpacity(opacity),
                          width: 6,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.redAccent.withOpacity(opacity * 0.45),
                            blurRadius: 18,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          if (_gameEnded)
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _celebrationController,
                builder: (context, _) {
                  return _CelebrationOverlay(
                    progress: _celebrationController.value,
                    items: _celebrationItems,
                  );
                },
              ),
            ),
          if (_showPassDecision &&
              _isPassAndPlay &&
              !_gameEnded &&
              _pendingNextPlayerIndex != null)
            _TurnEndedOverlay(
              theme: _theme,
              currentPlayerLabel: _labelForPlayer(_currentPlayerIndex),
              nextPlayerLabel: _labelForPlayer(_pendingNextPlayerIndex!),
              onStay: _stayOnCurrentScreen,
              onPass: _passToNextPlayer,
            ),
          if (!_showPassDecision &&
              _isPassAndPlay &&
              !_gameEnded &&
              _pendingNextPlayerIndex != null)
            Positioned(
              right: 18,
              bottom: 18,
              child: _PassTurnButton(
                theme: _theme,
                label: 'Pass to ${_labelForPlayer(_pendingNextPlayerIndex!)}',
                onTap: _passToNextPlayer,
              ),
            ),
          if (_handoffRequired && _isPassAndPlay && !_gameEnded)
            _PassAndPlayOverlay(
              theme: _theme,
              playerLabel: _labelForPlayer(_currentPlayerIndex),
              onStartTurn: _startPassAndPlayTurn,
            ),
        ],
      ),
    );
  }
}

Color _bestTextColor(Color a, Color b) {
  final brightnessA = ThemeData.estimateBrightnessForColor(a);
  final brightnessB = ThemeData.estimateBrightnessForColor(b);
  final darkCount = [brightnessA, brightnessB]
      .where((brightness) => brightness == Brightness.dark)
      .length;

  return darkCount >= 1 ? Colors.white : Colors.black87;
}