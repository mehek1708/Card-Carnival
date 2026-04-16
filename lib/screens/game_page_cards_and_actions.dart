// /Users/mehekpatel/Documents/Websites/Card Game/card_game_app/lib/screens/game_page_cards_and_actions.dart

part of 'game_page.dart';

/// Card interaction, overlays, buttons, and shared gameplay action widgets.
///
/// This file contains:
/// - selectable hand cards
/// - submitted set area
/// - submit/discard drag targets
/// - pass-and-play overlays and pass button
/// - celebration visuals
/// - shared action buttons and helper UI widgets

class _SelectableHandCard extends StatelessWidget {
  const _SelectableHandCard({
    required this.card,
    required this.theme,
    required this.index,
    required this.isSelected,
    required this.isHovered,
    required this.enabled,
    required this.onTap,
    required this.onHoverChanged,
    required this.width,
    required this.height,
    required this.selectionOrder,
    required this.gameEnded,
    required this.isGroupedWithPrevious,
    required this.isGroupedWithNext,
    super.key,
  });

  final _GameCardInstance card;
  final ThemeCardSet theme;
  final int index;
  final bool isSelected;
  final bool isHovered;
  final bool enabled;
  final VoidCallback onTap;
  final ValueChanged<int?> onHoverChanged;
  final double width;
  final double height;
  final int? selectionOrder;
  final bool gameEnded;
  final bool isGroupedWithPrevious;
  final bool isGroupedWithNext;

  @override
  Widget build(BuildContext context) {
    final showWinnerGlow = gameEnded && (isSelected || isHovered);
    final showGroupGlow =
        !showWinnerGlow &&
        !isSelected &&
        !isHovered &&
        (isGroupedWithPrevious || isGroupedWithNext);

    final haloColor = showWinnerGlow
        ? Colors.white.withOpacity(0.38)
        : showGroupGlow
            ? theme.secondaryColor.withOpacity(0.18)
            : theme.primaryColor.withOpacity(isSelected ? 0.34 : 0.12);

    return RepaintBoundary(
      child: MouseRegion(
        onEnter: (_) => enabled ? onHoverChanged(index) : null,
        onExit: (_) => enabled ? onHoverChanged(null) : null,
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: GestureDetector(
          onTap: enabled ? onTap : null,
          child: Draggable<_GameCardInstance>(
            data: card,
            maxSimultaneousDrags: enabled ? 1 : 0,
            feedback: Material(
              color: Colors.transparent,
              child: SizedBox(
                width: width,
                height: height,
                child: GameCard(
                  key: ValueKey('feedback_${card.instanceId}'),
                  card: card.card,
                  theme: theme,
                  width: width,
                  height: height,
                  isSelected: true,
                ),
              ),
            ),
            childWhenDragging: Opacity(
              opacity: 0.25,
              child: GameCard(
                key: ValueKey('dragging_${card.instanceId}'),
                card: card.card,
                theme: theme,
                width: width,
                height: height,
                isSelected: false,
              ),
            ),
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 180),
              offset: isSelected
                  ? const Offset(0, -0.07)
                  : (isHovered ? const Offset(0, -0.02) : Offset.zero),
              child: AnimatedScale(
                duration: const Duration(milliseconds: 180),
                scale: isSelected ? 1.03 : (isHovered ? 1.01 : 1.0),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      if (isHovered || isSelected || showWinnerGlow || showGroupGlow)
                        BoxShadow(
                          color: haloColor,
                          blurRadius: showWinnerGlow
                              ? 30
                              : showGroupGlow
                                  ? 16
                                  : (isSelected ? 22 : 12),
                          spreadRadius: showWinnerGlow
                              ? 2
                              : showGroupGlow
                                  ? 0.5
                                  : (isSelected ? 1 : 0),
                        ),
                    ],
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      GameCard(
                        key: ValueKey(card.instanceId),
                        card: card.card,
                        theme: theme,
                        width: width,
                        height: height,
                        isSelected: isSelected,
                      ),
                      if (selectionOrder != null)
                        Positioned(
                          top: -8,
                          right: -8,
                          child: _SelectionNumberBadge(
                            number: selectionOrder!,
                            color: theme.primaryColor,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayerSubmittedSetsPanel extends StatelessWidget {
  const _PlayerSubmittedSetsPanel({
    required this.theme,
    required this.submittedSets,
  });

  final ThemeCardSet theme;
  final List<List<_GameCardInstance>> submittedSets;

  @override
  Widget build(BuildContext context) {
    if (submittedSets.isEmpty) {
      return Center(
        child: Text(
          'No submitted sets yet',
          textAlign: TextAlign.center,
          style: GoogleFonts.cormorantGaramond(
            color: Colors.white.withOpacity(0.72),
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          for (final set in submittedSets) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final card in set)
                  GameCard(
                    card: card.card,
                    theme: theme,
                    width: 82,
                    height: 110,
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _SubmitSetDropZone extends StatelessWidget {
  const _SubmitSetDropZone({
    required this.enabled,
    required this.onAcceptCard,
    required this.child,
  });

  final bool enabled;
  final ValueChanged<_GameCardInstance> onAcceptCard;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.96, end: enabled ? 1.0 : 0.96),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOut,
      builder: (context, glowValue, _) {
        return DragTarget<_GameCardInstance>(
          onWillAcceptWithDetails: (_) => enabled,
          onAcceptWithDetails: (details) => onAcceptCard(details.data),
          builder: (context, candidateData, rejectedData) {
            final isActive = candidateData.isNotEmpty;
            final pulseStrength = enabled ? glowValue : 0.0;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive
                      ? Colors.white.withOpacity(0.72)
                      : (enabled
                          ? Colors.white.withOpacity(0.20)
                          : Colors.transparent),
                  width: isActive ? 2 : 1.2,
                ),
                boxShadow: [
                  if (enabled || isActive)
                    BoxShadow(
                      color: Colors.white.withOpacity(
                        isActive ? 0.18 : (0.05 + (pulseStrength * 0.08)),
                      ),
                      blurRadius: isActive ? 22 : (8 + (pulseStrength * 10)),
                      spreadRadius: isActive ? 1.5 : (pulseStrength * 0.8),
                    ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned.fill(child: child),
                  if (enabled && !isActive)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Opacity(
                        opacity: 0.72 + (pulseStrength * 0.18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.14),
                            ),
                          ),
                          child: Text(
                            'Ready to submit ${GameRules.setsToWin}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (isActive)
                    Positioned(
                      top: 10,
                      right: 10,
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
                          'Drop to submit',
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
            );
          },
        );
      },
    );
  }
}

class _DiscardDropZone extends StatelessWidget {
  const _DiscardDropZone({
    required this.theme,
    required this.discardPile,
    required this.onTap,
    required this.onAcceptCard,
    required this.canPickup,
    required this.canDiscardDrop,
    required this.shouldPulseDiscard,
  });

  final ThemeCardSet theme;
  final List<_GameCardInstance> discardPile;
  final VoidCallback onTap;
  final ValueChanged<_GameCardInstance> onAcceptCard;
  final bool canPickup;
  final bool canDiscardDrop;
  final bool shouldPulseDiscard;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.96, end: shouldPulseDiscard ? 1.0 : 0.96),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOut,
      builder: (context, pulseValue, _) {
        return DragTarget<_GameCardInstance>(
          onWillAcceptWithDetails: (details) => canDiscardDrop,
          onAcceptWithDetails: (details) => onAcceptCard(details.data),
          builder: (context, candidateData, rejectedData) {
            final isActive = candidateData.isNotEmpty;
            final glowAmount = shouldPulseDiscard ? pulseValue : 0.0;

            return AnimatedScale(
              duration: const Duration(milliseconds: 160),
              scale: isActive ? 1.04 : 1.0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    if (shouldPulseDiscard || isActive)
                      BoxShadow(
                        color: theme.primaryColor.withOpacity(
                          isActive ? 0.34 : (0.08 + (glowAmount * 0.10)),
                        ),
                        blurRadius: isActive ? 22 : (8 + (glowAmount * 10)),
                        spreadRadius: isActive ? 2 : (glowAmount * 0.8),
                      ),
                  ],
                ),
                child: discardPile.isNotEmpty
                    ? GestureDetector(
                        onTap: canPickup ? onTap : null,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            GameCard(
                              card: discardPile.first.card,
                              theme: theme,
                              width: 110,
                              height: 146,
                            ),
                            if (shouldPulseDiscard && !isActive)
                              Positioned(
                                top: -8,
                                left: -8,
                                child: Opacity(
                                  opacity: 0.72 + (glowAmount * 0.18),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.14),
                                      ),
                                    ),
                                    child: const Text(
                                      'Drop to discard',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            if (isActive)
                              const Positioned(
                                top: -8,
                                left: -8,
                                child: _DropBadge(label: 'Drop'),
                              ),
                          ],
                        ),
                      )
                    : Stack(
                        clipBehavior: Clip.none,
                        children: [
                          _PileCard(
                            label: 'Discard',
                            theme: theme,
                            icon: Icons.delete_outline_rounded,
                            onTap: onTap,
                            enabled: canPickup,
                            rotated: true,
                          ),
                          if (shouldPulseDiscard && !isActive)
                            Positioned(
                              top: -8,
                              left: -8,
                              child: Opacity(
                                opacity: 0.72 + (glowAmount * 0.18),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.14),
                                    ),
                                  ),
                                  child: const Text(
                                    'Drop to discard',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (isActive)
                            const Positioned(
                              top: -8,
                              left: -8,
                              child: _DropBadge(label: 'Drop'),
                            ),
                        ],
                      ),
              ),
            );
          },
        );
      },
    );
  }
}

class _GameOverActionButton extends StatefulWidget {
  const _GameOverActionButton({
    required this.label,
    required this.onPressed,
    required this.color,
  });

  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  State<_GameOverActionButton> createState() => _GameOverActionButtonState();
}

class _GameOverActionButtonState extends State<_GameOverActionButton> {
  bool _isHovered = false;

  Color _darken(Color color, [double amount = 0.18]) {
    final hsl = HSLColor.fromColor(color);
    final darkened = hsl.withLightness(
      (hsl.lightness - amount).clamp(0.0, 1.0),
    );
    return darkened.toColor();
  }

  @override
  Widget build(BuildContext context) {
    final buttonColor = _darken(widget.color, 0.18);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            if (_isHovered)
              BoxShadow(
                color: Colors.black.withOpacity(0.32),
                blurRadius: 20,
                spreadRadius: 2,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: _isHovered ? 4 : 0,
              sigmaY: _isHovered ? 4 : 0,
            ),
            child: AnimatedScale(
              duration: const Duration(milliseconds: 180),
              scale: _isHovered ? 1.02 : 1.0,
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: widget.onPressed,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: buttonColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    side: BorderSide(
                      color: Colors.white.withOpacity(0.08),
                    ),
                  ),
                  child: Text(
                    widget.label,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HandActionBar extends StatelessWidget {
  const _HandActionBar({
    required this.selectedCount,
    required this.onDiscardSelectedTap,
    required this.onSubmitSelectedTap,
    required this.onClearSelectionTap,
    required this.onArrangeCardsTap,
    required this.enabled,
    required this.canArrangeAnytime,
    required this.canSubmitSelected,
    required this.hasInvalidThreeCardSelection,
    required this.theme,
    required this.autoSubmitEnabled,
    required this.onAutoSubmitChanged,
  });

  final int selectedCount;
  final VoidCallback onDiscardSelectedTap;
  final VoidCallback onSubmitSelectedTap;
  final VoidCallback onClearSelectionTap;
  final VoidCallback onArrangeCardsTap;
  final bool enabled;
  final bool canArrangeAnytime;
  final bool canSubmitSelected;
  final bool hasInvalidThreeCardSelection;
  final ThemeCardSet theme;
  final bool autoSubmitEnabled;
  final ValueChanged<bool> onAutoSubmitChanged;

  @override
  Widget build(BuildContext context) {
    final canDiscard = enabled && selectedCount == 1;
    final canSubmit = enabled && canSubmitSelected;
    final canClear = enabled && selectedCount > 0;
    final canArrange = canArrangeAnytime;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ElevatedButton(
          onPressed: canDiscard ? onDiscardSelectedTap : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.primaryColor.withOpacity(0.88),
            foregroundColor: _bestTextColor(
              theme.primaryColor,
              theme.secondaryColor,
            ),
            disabledBackgroundColor: Colors.white.withOpacity(0.08),
            disabledForegroundColor: Colors.white.withOpacity(0.38),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text('Discard 1'),
        ),
        ElevatedButton(
          onPressed: canSubmit ? onSubmitSelectedTap : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Color.alphaBlend(
              theme.primaryColor.withOpacity(0.82),
              const Color(0xFF1A1024),
            ),
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.white.withOpacity(0.08),
            disabledForegroundColor: Colors.white.withOpacity(0.38),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text('Submit Selected ${GameRules.setsToWin}'),
        ),
        ElevatedButton(
          onPressed: canArrange ? onArrangeCardsTap : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.primaryColor,
            foregroundColor: _bestTextColor(
              theme.primaryColor,
              theme.secondaryColor,
            ),
            disabledBackgroundColor: Colors.white.withOpacity(0.08),
            disabledForegroundColor: Colors.white.withOpacity(0.38),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text('Arrange Cards'),
        ),
        ElevatedButton(
          onPressed: canClear ? onClearSelectionTap : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white.withOpacity(0.10),
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.white.withOpacity(0.08),
            disabledForegroundColor: Colors.white.withOpacity(0.38),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text('Clear Selection'),
        ),
        OutlinedButton(
          onPressed: enabled ? () => onAutoSubmitChanged(!autoSubmitEnabled) : null,
          style: OutlinedButton.styleFrom(
            backgroundColor: autoSubmitEnabled
                ? theme.primaryColor.withOpacity(0.16)
                : Colors.white.withOpacity(0.08),
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.white.withOpacity(0.08),
            disabledForegroundColor: Colors.white.withOpacity(0.38),
            side: BorderSide(
              color: autoSubmitEnabled
                  ? theme.primaryColor.withOpacity(0.70)
                  : Colors.white.withOpacity(0.10),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            elevation: 0,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                autoSubmitEnabled ? 'Auto Submit: On' : 'Auto Submit: Off',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 8),
              Icon(
                autoSubmitEnabled
                    ? Icons.toggle_on_rounded
                    : Icons.toggle_off_rounded,
                size: 24,
                color: autoSubmitEnabled ? theme.primaryColor : Colors.white70,
              ),
            ],
          ),
        ),
        if (hasInvalidThreeCardSelection)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.14),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.red.withOpacity(0.35)),
            ),
            child: Text(
              'These ${GameRules.setsToWin} cards do not match',
              style: const TextStyle(
                color: Color(0xFFFFCACA),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}