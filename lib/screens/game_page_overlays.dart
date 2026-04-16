part of 'game_page.dart';

/// Overlay and dialog-style widgets for GamePage.
///
/// This file contains:
/// - the pass-and-play privacy screen
/// - the turn-ended / pass decision overlay
/// - the floating pass button
/// - celebration overlay and particles
/// - small overlay badges and shared dialog rows

class _PassAndPlayOverlay extends StatelessWidget {
  const _PassAndPlayOverlay({
    required this.theme,
    required this.playerLabel,
    required this.onStartTurn,
  });

  final ThemeCardSet theme;
  final String playerLabel;
  final VoidCallback onStartTurn;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black.withOpacity(0.82),
        child: Center(
          child: Container(
            width: 420,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.alphaBlend(
                    theme.primaryColor.withOpacity(0.22),
                    const Color(0xFF14192C),
                  ),
                  Color.alphaBlend(
                    theme.secondaryColor.withOpacity(0.18),
                    const Color(0xFF0F1426),
                  ),
                ],
              ),
              border: Border.all(color: Colors.white.withOpacity(0.10)),
              boxShadow: [
                BoxShadow(
                  color: theme.primaryColor.withOpacity(0.24),
                  blurRadius: 32,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.screen_lock_portrait_rounded,
                  color: Colors.white,
                  size: 42,
                ),
                const SizedBox(height: 16),
                Text(
                  'Pass to $playerLabel',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.playfairDisplay(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Hand the device to $playerLabel.\nPress Pass when they are ready.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 17,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                  ),
                  child: Text(
                    'Next up: $playerLabel',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: onStartTurn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: _bestTextColor(
                        theme.primaryColor,
                        theme.secondaryColor,
                      ),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      'Pass',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 24,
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
    );
  }
}

class _TurnEndedOverlay extends StatelessWidget {
  const _TurnEndedOverlay({
    required this.theme,
    required this.currentPlayerLabel,
    required this.nextPlayerLabel,
    required this.onStay,
    required this.onPass,
  });

  final ThemeCardSet theme;
  final String currentPlayerLabel;
  final String nextPlayerLabel;
  final VoidCallback onStay;
  final VoidCallback onPass;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black.withOpacity(0.62),
        child: Center(
          child: Container(
            width: 440,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.alphaBlend(
                    theme.primaryColor.withOpacity(0.22),
                    const Color(0xFF14192C),
                  ),
                  Color.alphaBlend(
                    theme.secondaryColor.withOpacity(0.18),
                    const Color(0xFF0F1426),
                  ),
                ],
              ),
              border: Border.all(color: Colors.white.withOpacity(0.10)),
              boxShadow: [
                BoxShadow(
                  color: theme.primaryColor.withOpacity(0.22),
                  blurRadius: 28,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "$currentPlayerLabel's turn is done",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.playfairDisplay(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'You can stay and review the screen, or pass to $nextPlayerLabel when ready.',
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
                      child: _GameOverActionButton(
                        label: 'Stay',
                        color: Color.alphaBlend(
                          theme.secondaryColor.withOpacity(0.35),
                          theme.primaryColor,
                        ),
                        onPressed: onStay,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _GameOverActionButton(
                        label: 'Pass',
                        color: theme.primaryColor,
                        onPressed: onPass,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PassTurnButton extends StatelessWidget {
  const _PassTurnButton({
    required this.theme,
    required this.label,
    required this.onTap,
  });

  final ThemeCardSet theme;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Color.alphaBlend(
              theme.primaryColor.withOpacity(0.88),
              const Color(0xFF14192C),
            ),
            border: Border.all(color: Colors.white.withOpacity(0.10)),
            boxShadow: [
              BoxShadow(
                color: theme.primaryColor.withOpacity(0.22),
                blurRadius: 20,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Text(
            label,
            style: GoogleFonts.playfairDisplay(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _CelebrationOverlay extends StatelessWidget {
  const _CelebrationOverlay({
    required this.progress,
    required this.items,
  });

  final double progress;
  final List<_CelebrationItem> items;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Positioned.fill(
      child: Stack(
        children: [
          for (final item in items)
            Positioned(
              left: (size.width * item.leftFactor) +
                  math.sin((progress * math.pi * 2) + item.rotationFactor) *
                      item.swayFactor,
              top:
                  ((size.height + 160) * ((progress * item.durationFactor) % 1.0)) -
                  140,
              child: Transform.rotate(
                angle: progress * math.pi * 2 * item.durationFactor,
                child: item.isBalloon
                    ? _BalloonPiece(
                        size: item.size,
                        color: item.color,
                      )
                    : _ConfettiPiece(
                        size: item.size,
                        color: item.color,
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BalloonPiece extends StatelessWidget {
  const _BalloonPiece({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: size,
          height: size * 1.18,
          decoration: BoxDecoration(
            color: color.withOpacity(0.92),
            borderRadius: BorderRadius.circular(size),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.30),
                blurRadius: 18,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
        Container(
          width: 1.5,
          height: size * 1.4,
          color: Colors.white.withOpacity(0.55),
        ),
      ],
    );
  }
}

class _ConfettiPiece extends StatelessWidget {
  const _ConfettiPiece({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size * 0.55,
      decoration: BoxDecoration(
        color: color.withOpacity(0.92),
        borderRadius: BorderRadius.circular(3),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.22),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}

class _EndGameSparkle extends StatelessWidget {
  const _EndGameSparkle({
    this.top,
    this.right,
    this.bottom,
    this.left,
    required this.icon,
    required this.size,
    required this.color,
  });

  final double? top;
  final double? right;
  final double? bottom;
  final double? left;
  final IconData icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      right: right,
      bottom: bottom,
      left: left,
      child: Container(
        width: size + 12,
        height: size + 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withOpacity(0.10),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.22),
              blurRadius: 18,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(
          icon,
          size: size,
          color: color,
        ),
      ),
    );
  }
}

class _ReshuffleBadge extends StatelessWidget {
  const _ReshuffleBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
        'Reshuffled',
        style: TextStyle(
          color: Color(0xFF090B1A),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DropBadge extends StatelessWidget {
  const _DropBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF090B1A),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SelectionNumberBadge extends StatelessWidget {
  const _SelectionNumberBadge({
    required this.number,
    required this.color,
  });

  final int number;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          '$number',
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _DialogScoreRow extends StatelessWidget {
  const _DialogScoreRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}