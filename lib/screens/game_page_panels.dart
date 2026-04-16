// /Users/mehekpatel/Documents/Websites/Card Game/card_game_app/lib/screens/game_page_panels.dart
part of 'game_page.dart';

/// Main table panels and board layout widgets for GamePage.
///
/// This file contains:
/// - wide and narrow gameplay layouts
/// - opponent panels
/// - shared table panel containers
/// - top bar, score badges, timer badge
/// - draw pile, discard pile, and card back widgets

class _WideGameLayout extends StatelessWidget {
  const _WideGameLayout({
    required this.theme,
    required this.handTitle,
    required this.submittedTitle,
    required this.handCards,
    required this.discardPile,
    required this.submittedSets,
    required this.selectedHandIndexes,
    required this.hoveredHandIndex,
    required this.onCardTap,
    required this.onCardHoverChanged,
    required this.onDrawTap,
    required this.onDiscardPileTap,
    required this.onDiscardSelectedTap,
    required this.onSubmitSelectedTap,
    required this.onClearSelectionTap,
    required this.onArrangeCardsTap,
    required this.onDiscardDraggedCard,
    required this.onSubmitDraggedCard,
    required this.actionsEnabled,
    required this.canArrangeAnytime,
    required this.headerScoreWidget,
    required this.showReshuffleBadge,
    required this.canSubmitSelected,
    required this.hasInvalidThreeCardSelection,
    required this.canDragSubmitSelectedSet,
    required this.shouldPulseDiscard,
    required this.gameEnded,
    required this.autoSubmitEnabled,
    required this.onAutoSubmitChanged,
    required this.handHeaderWidget,
    required this.opponents,
  });

  final ThemeCardSet theme;
  final String handTitle;
  final String submittedTitle;
  final List<_GameCardInstance> handCards;
  final List<_GameCardInstance> discardPile;
  final List<List<_GameCardInstance>> submittedSets;
  final Set<int> selectedHandIndexes;
  final int? hoveredHandIndex;
  final ValueChanged<int> onCardTap;
  final ValueChanged<int?> onCardHoverChanged;
  final VoidCallback onDrawTap;
  final VoidCallback onDiscardPileTap;
  final bool autoSubmitEnabled;
  final ValueChanged<bool> onAutoSubmitChanged;
  final VoidCallback onDiscardSelectedTap;
  final VoidCallback onSubmitSelectedTap;
  final VoidCallback onClearSelectionTap;
  final VoidCallback onArrangeCardsTap;
  final ValueChanged<_GameCardInstance> onDiscardDraggedCard;
  final ValueChanged<_GameCardInstance> onSubmitDraggedCard;
  final bool actionsEnabled;
  final bool canArrangeAnytime;
  final Widget? headerScoreWidget;
  final bool showReshuffleBadge;
  final bool canSubmitSelected;
  final bool hasInvalidThreeCardSelection;
  final bool canDragSubmitSelectedSet;
  final bool shouldPulseDiscard;
  final bool gameEnded;
  final Widget? handHeaderWidget;
  final List<_OpponentViewData> opponents;

  @override
  Widget build(BuildContext context) {
    final orderedSelectedIndexes = selectedHandIndexes.toList()..sort();
    final compactOpponents = opponents.length > 1;

    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 6,
                child: _OpponentPanelsArea(
                  theme: theme,
                  opponents: opponents,
                  compact: compactOpponents,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                flex: 4,
                child: _TablePanel(
                  title: 'Draw & Discard',
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _DrawPileCard(
                            theme: theme,
                            onTap: onDrawTap,
                            enabled: actionsEnabled,
                            showReshuffleBadge: showReshuffleBadge,
                          ),
                          const SizedBox(width: 14),
                          _DiscardDropZone(
                            theme: theme,
                            discardPile: discardPile,
                            onTap: onDiscardPileTap,
                            onAcceptCard: onDiscardDraggedCard,
                            canPickup: false,
                            canDiscardDrop: shouldPulseDiscard,
                            shouldPulseDiscard: shouldPulseDiscard,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 7,
                child: _TablePanel(
                  title: handTitle,
                  headerTrailing: handHeaderWidget,
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _HandActionBar(
                          selectedCount: selectedHandIndexes.length,
                          onDiscardSelectedTap: onDiscardSelectedTap,
                          onSubmitSelectedTap: onSubmitSelectedTap,
                          onClearSelectionTap: onClearSelectionTap,
                          onArrangeCardsTap: onArrangeCardsTap,
                          enabled: actionsEnabled,
                          canArrangeAnytime: canArrangeAnytime,
                          canSubmitSelected: canSubmitSelected,
                          hasInvalidThreeCardSelection:
                              hasInvalidThreeCardSelection,
                          theme: theme,
                          autoSubmitEnabled: autoSubmitEnabled,
                          onAutoSubmitChanged: onAutoSubmitChanged,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                for (var i = 0; i < handCards.length; i++) ...[
                                  _SelectableHandCard(
                                    key: ValueKey(handCards[i].instanceId),
                                    card: handCards[i],
                                    theme: theme,
                                    index: i,
                                    isSelected: selectedHandIndexes.contains(i),
                                    isHovered: hoveredHandIndex == i,
                                    enabled: actionsEnabled,
                                    onTap: () => onCardTap(i),
                                    onHoverChanged: onCardHoverChanged,
                                    width: 118,
                                    height: 156,
                                    selectionOrder:
                                        selectedHandIndexes.contains(i)
                                            ? orderedSelectedIndexes.indexOf(i) + 1
                                            : null,
                                    gameEnded: gameEnded,
                                    isGroupedWithPrevious: i > 0 &&
                                        handCards[i - 1].card.id.split('_').last ==
                                            handCards[i].card.id.split('_').last,
                                    isGroupedWithNext: i < handCards.length - 1 &&
                                        handCards[i + 1].card.id.split('_').last ==
                                            handCards[i].card.id.split('_').last,
                                  ),
                                  const SizedBox(width: 10),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                flex: 3,
                child: _TablePanel(
                  title: submittedTitle,
                  headerTrailing: headerScoreWidget,
                  child: _SubmitSetDropZone(
                    enabled: canDragSubmitSelectedSet,
                    onAcceptCard: onSubmitDraggedCard,
                    child: _PlayerSubmittedSetsPanel(
                      theme: theme,
                      submittedSets: submittedSets,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NarrowGameLayout extends StatelessWidget {
  const _NarrowGameLayout({
    required this.theme,
    required this.handTitle,
    required this.submittedTitle,
    required this.handCards,
    required this.discardPile,
    required this.submittedSets,
    required this.selectedHandIndexes,
    required this.hoveredHandIndex,
    required this.onCardTap,
    required this.onCardHoverChanged,
    required this.onDrawTap,
    required this.onDiscardPileTap,
    required this.onDiscardSelectedTap,
    required this.onSubmitSelectedTap,
    required this.onClearSelectionTap,
    required this.onArrangeCardsTap,
    required this.onDiscardDraggedCard,
    required this.onSubmitDraggedCard,
    required this.actionsEnabled,
    required this.canArrangeAnytime,
    required this.headerScoreWidget,
    required this.showReshuffleBadge,
    required this.canSubmitSelected,
    required this.hasInvalidThreeCardSelection,
    required this.canDragSubmitSelectedSet,
    required this.shouldPulseDiscard,
    required this.gameEnded,
    required this.autoSubmitEnabled,
    required this.onAutoSubmitChanged,
    required this.handHeaderWidget,
    required this.opponents,
  });

  final ThemeCardSet theme;
  final String handTitle;
  final String submittedTitle;
  final List<_GameCardInstance> handCards;
  final List<_GameCardInstance> discardPile;
  final List<List<_GameCardInstance>> submittedSets;
  final Set<int> selectedHandIndexes;
  final int? hoveredHandIndex;
  final ValueChanged<int> onCardTap;
  final ValueChanged<int?> onCardHoverChanged;
  final VoidCallback onDrawTap;
  final VoidCallback onDiscardPileTap;
  final bool autoSubmitEnabled;
  final ValueChanged<bool> onAutoSubmitChanged;
  final VoidCallback onDiscardSelectedTap;
  final VoidCallback onSubmitSelectedTap;
  final VoidCallback onClearSelectionTap;
  final VoidCallback onArrangeCardsTap;
  final ValueChanged<_GameCardInstance> onDiscardDraggedCard;
  final ValueChanged<_GameCardInstance> onSubmitDraggedCard;
  final bool actionsEnabled;
  final bool canArrangeAnytime;
  final Widget? headerScoreWidget;
  final bool showReshuffleBadge;
  final bool canSubmitSelected;
  final bool hasInvalidThreeCardSelection;
  final bool canDragSubmitSelectedSet;
  final bool shouldPulseDiscard;
  final bool gameEnded;
  final Widget? handHeaderWidget;
  final List<_OpponentViewData> opponents;

  @override
  Widget build(BuildContext context) {
    final orderedSelectedIndexes = selectedHandIndexes.toList()..sort();

    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(
            height: 230,
            child: _TablePanel(
              title: 'Other Players',
              child: _OpponentPanelsArea(
                theme: theme,
                opponents: opponents,
                compact: true,
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 220,
            child: _TablePanel(
              title: 'Draw & Discard',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _DrawPileCard(
                    theme: theme,
                    onTap: onDrawTap,
                    enabled: actionsEnabled,
                    showReshuffleBadge: showReshuffleBadge,
                  ),
                  const SizedBox(width: 14),
                  _DiscardDropZone(
                    theme: theme,
                    discardPile: discardPile,
                    onTap: onDiscardPileTap,
                    onAcceptCard: onDiscardDraggedCard,
                    canPickup: false,
                    canDiscardDrop: shouldPulseDiscard,
                    shouldPulseDiscard: shouldPulseDiscard,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 260,
            child: _TablePanel(
              title: submittedTitle,
              headerTrailing: headerScoreWidget,
              child: _SubmitSetDropZone(
                enabled: canDragSubmitSelectedSet,
                onAcceptCard: onSubmitDraggedCard,
                child: _PlayerSubmittedSetsPanel(
                  theme: theme,
                  submittedSets: submittedSets,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 360,
            child: _TablePanel(
              title: handTitle,
              headerTrailing: handHeaderWidget,
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _HandActionBar(
                      selectedCount: selectedHandIndexes.length,
                      onDiscardSelectedTap: onDiscardSelectedTap,
                      onSubmitSelectedTap: onSubmitSelectedTap,
                      onClearSelectionTap: onClearSelectionTap,
                      onArrangeCardsTap: onArrangeCardsTap,
                      enabled: actionsEnabled,
                      canArrangeAnytime: canArrangeAnytime,
                      canSubmitSelected: canSubmitSelected,
                      hasInvalidThreeCardSelection:
                          hasInvalidThreeCardSelection,
                      theme: theme,
                      autoSubmitEnabled: autoSubmitEnabled,
                      onAutoSubmitChanged: onAutoSubmitChanged,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < handCards.length; i++) ...[
                            _SelectableHandCard(
                              key: ValueKey(handCards[i].instanceId),
                              card: handCards[i],
                              theme: theme,
                              index: i,
                              isSelected: selectedHandIndexes.contains(i),
                              isHovered: hoveredHandIndex == i,
                              enabled: actionsEnabled,
                              onTap: () => onCardTap(i),
                              onHoverChanged: onCardHoverChanged,
                              width: 118,
                              height: 156,
                              selectionOrder: selectedHandIndexes.contains(i)
                                  ? orderedSelectedIndexes.indexOf(i) + 1
                                  : null,
                              gameEnded: gameEnded,
                              isGroupedWithPrevious: i > 0 &&
                                  handCards[i - 1].card.id.split('_').last ==
                                      handCards[i].card.id.split('_').last,
                              isGroupedWithNext: i < handCards.length - 1 &&
                                  handCards[i + 1].card.id.split('_').last ==
                                      handCards[i].card.id.split('_').last,
                            ),
                            const SizedBox(width: 10),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OpponentPanelsArea extends StatelessWidget {
  const _OpponentPanelsArea({
    required this.theme,
    required this.opponents,
    required this.compact,
  });

  final ThemeCardSet theme;
  final List<_OpponentViewData> opponents;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (opponents.isEmpty) {
      return const SizedBox.shrink();
    }

    if (compact) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          final tileWidth = maxWidth > 520 ? 220.0 : 180.0;

          return SingleChildScrollView(
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final opponent in opponents)
                  SizedBox(
                    width: tileWidth,
                    height: 150,
                    child: _CompactOpponentPanel(
                      theme: theme,
                      opponent: opponent,
                    ),
                  ),
              ],
            ),
          );
        },
      );
    }

    if (opponents.length == 1) {
      return _MediumOpponentPanel(
        theme: theme,
        opponent: opponents.first,
      );
    }

    return Row(
      children: [
        for (var i = 0; i < opponents.length; i++) ...[
          Expanded(
            child: _CompactOpponentPanel(
              theme: theme,
              opponent: opponents[i],
            ),
          ),
          if (i != opponents.length - 1) const SizedBox(width: 12),
        ],
      ],
    );
  }
}

class _MediumOpponentPanel extends StatelessWidget {
  const _MediumOpponentPanel({
    required this.theme,
    required this.opponent,
  });

  final ThemeCardSet theme;
  final _OpponentViewData opponent;

  @override
  Widget build(BuildContext context) {
    return _TablePanel(
      title: opponent.label,
      headerTrailing: _OpponentHeaderBadges(opponent: opponent),
      child: Center(
        child: opponent.isFinished
            ? const _WinnerCrownTile(
                width: 94,
                height: 126,
                fontSize: 54,
              )
            : Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: List.generate(
                  opponent.handCount.clamp(1, 8),
                  (index) => _CardBack(theme: theme),
                ),
              ),
      ),
    );
  }
}

class _CompactOpponentPanel extends StatelessWidget {
  const _CompactOpponentPanel({
    required this.theme,
    required this.opponent,
  });

  final ThemeCardSet theme;
  final _OpponentViewData opponent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  opponent.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              if (opponent.remainingTime != null)
                _TimerCornerBadge(
                  label: _formatDuration(opponent.remainingTime!),
                  isUrgent: opponent.remainingTime! > Duration.zero &&
                      opponent.remainingTime! <= const Duration(seconds: 15),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              opponent.isFinished
                  ? const _WinnerCrownTile(
                      width: 60,
                      height: 82,
                      fontSize: 34,
                    )
                  : _CardBack(theme: theme, width: 60, height: 82),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CompactInfoLine(
                      label: 'Cards',
                      value: '${opponent.handCount}',
                    ),
                    const SizedBox(height: 6),
                    _CompactInfoLine(
                      label: 'Sets',
                      value: '${opponent.setCount}',
                    ),
                    const SizedBox(height: 6),
                    Text(
                      opponent.isFinished ? 'Winner' : 'In Match',
                      style: TextStyle(
                        color: opponent.isFinished
                            ? const Color(0xFFFFD54F)
                            : Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _WinnerCrownTile extends StatelessWidget {
  const _WinnerCrownTile({
    required this.width,
    required this.height,
    required this.fontSize,
  });

  final double width;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.06),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: Text(
        '👑',
        style: TextStyle(fontSize: fontSize),
      ),
    );
  }
}

class _CompactInfoLine extends StatelessWidget {
  const _CompactInfoLine({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label: $value',
      style: const TextStyle(
        color: Colors.white70,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _OpponentHeaderBadges extends StatelessWidget {
  const _OpponentHeaderBadges({
    required this.opponent,
  });

  final _OpponentViewData opponent;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (opponent.remainingTime != null)
          _TimerCornerBadge(
            label: _formatDuration(opponent.remainingTime!),
            isUrgent: opponent.remainingTime! > Duration.zero &&
                opponent.remainingTime! <= const Duration(seconds: 15),
          ),
        if (opponent.remainingTime != null) const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withOpacity(0.10)),
          ),
          child: Text(
            '${opponent.setCount} set${opponent.setCount == 1 ? '' : 's'}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  static String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _GameTopBar extends StatelessWidget {
  const _GameTopBar({
    required this.theme,
    required this.statusLabel,
    required this.isPlayerTurn,
    required this.onQuit,
    required this.onRules,
  });

  final ThemeCardSet theme;
  final String statusLabel;
  final bool isPlayerTurn;
  final VoidCallback onQuit;
  final VoidCallback onRules;

  @override
  Widget build(BuildContext context) {
    final textColor = _bestTextColor(theme.primaryColor, theme.secondaryColor);

    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
          color: Colors.white,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Game Table',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                theme.displayName,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.82),
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onRules,
          child: const Text(
            'Rules',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 4),
        TextButton(
          onPressed: onQuit,
          child: const Text(
            'Quit',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 8),
        _StatusPill(
          label: statusLabel,
          background: isPlayerTurn ? theme.primaryColor : Colors.white,
          foreground: isPlayerTurn ? textColor : const Color(0xFF090B1A),
        ),
      ],
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: Text(
        '$score / ${GameRules.setsToWin}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DualScoreBadge extends StatelessWidget {
  const _DualScoreBadge({
    required this.leftLabel,
    required this.leftScore,
    required this.rightLabel,
    required this.rightScore,
  });

  final String leftLabel;
  final int leftScore;
  final String rightLabel;
  final int rightScore;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: Text(
        '$leftLabel $leftScore  •  $rightLabel $rightScore',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _TimerCornerBadge extends StatelessWidget {
  const _TimerCornerBadge({
    required this.label,
    required this.isUrgent,
  });

  final String label;
  final bool isUrgent;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isUrgent
            ? Colors.redAccent.withOpacity(0.18)
            : Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isUrgent
              ? Colors.redAccent.withOpacity(0.75)
              : Colors.white.withOpacity(0.10),
        ),
        boxShadow: [
          if (isUrgent)
            BoxShadow(
              color: Colors.redAccent.withOpacity(0.28),
              blurRadius: 14,
              spreadRadius: 1,
            ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _TablePanel extends StatelessWidget {
  const _TablePanel({
    required this.title,
    required this.child,
    this.headerTrailing,
  });

  final String title;
  final Widget child;
  final Widget? headerTrailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              if (headerTrailing != null) headerTrailing!,
            ],
          ),
          const SizedBox(height: 14),
          Flexible(
            fit: FlexFit.loose,
            child: ClipRect(
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawPileCard extends StatelessWidget {
  const _DrawPileCard({
    required this.theme,
    required this.onTap,
    required this.enabled,
    this.showReshuffleBadge = false,
  });

  final ThemeCardSet theme;
  final VoidCallback onTap;
  final bool enabled;
  final bool showReshuffleBadge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.65,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _CardBack(
              theme: theme,
              width: 110,
              height: 146,
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Icon(
                Icons.layers_rounded,
                color: Colors.white.withOpacity(0.92),
                size: 24,
              ),
            ),
            if (showReshuffleBadge)
              const Positioned(
                top: -10,
                right: -10,
                child: _ReshuffleBadge(),
              ),
          ],
        ),
      ),
    );
  }
}

class _PileCard extends StatefulWidget {
  const _PileCard({
    required this.label,
    required this.theme,
    required this.icon,
    required this.onTap,
    required this.enabled,
    this.rotated = false,
  });

  final String label;
  final ThemeCardSet theme;
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;
  final bool rotated;

  @override
  State<_PileCard> createState() => _PileCardState();
}

class _PileCardState extends State<_PileCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final textColor = _bestTextColor(
      widget.theme.primaryColor,
      widget.theme.secondaryColor,
    );
    final showHover = widget.enabled && _isHovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: widget.enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: widget.enabled ? widget.onTap : null,
        child: Opacity(
          opacity: widget.enabled ? 1.0 : 0.65,
          child: AnimatedScale(
            duration: const Duration(milliseconds: 160),
            scale: showHover ? 1.03 : 1.0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  if (showHover)
                    BoxShadow(
                      color: widget.theme.primaryColor.withOpacity(0.30),
                      blurRadius: 22,
                      spreadRadius: 2,
                    ),
                ],
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Transform.rotate(
                    angle: widget.rotated ? 0.08 : 0,
                    child: Container(
                      width: 110,
                      height: 146,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            widget.theme.primaryColor,
                            widget.theme.secondaryColor,
                          ],
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 18,
                            offset: Offset(0, 10),
                          ),
                        ],
                        border: Border.all(color: Colors.white24, width: 1.2),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Align(
                              alignment: Alignment.topRight,
                              child: Icon(widget.icon, color: textColor, size: 24),
                            ),
                            const Spacer(),
                            Text(
                              widget.label,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (showHover && widget.label == 'Draw')
                    Positioned(
                      top: -10,
                      left: -8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x33000000),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Text(
                          'Use turn',
                          style: TextStyle(
                            color: Color(0xFF090B1A),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack({
    required this.theme,
    this.width = 94,
    this.height = 126,
  });

  final ThemeCardSet theme;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final hasBackImage = (theme.backAssetPath ?? '').isNotEmpty;
    final textColor = _bestTextColor(theme.primaryColor, theme.secondaryColor);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: hasBackImage
            ? ClipRect(
                child: FittedBox(
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: width * 0.38,
                    height: height * 0.38,
                    child: Image.asset(theme.backAssetPath!),
                  ),
                ),
              )
            : Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [theme.secondaryColor, theme.primaryColor],
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.style_rounded,
                    color: textColor.withOpacity(0.85),
                    size: 28,
                  ),
                ),
              ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}