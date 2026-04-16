import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/theme_card.dart';

class GameCard extends StatefulWidget {
  const GameCard({
    super.key,
    required this.card,
    required this.theme,
    this.isSelected = false,
    this.width = 124,
    this.height = 164,
  });

  final ThemeCardItem card;
  final ThemeCardSet theme;
  final bool isSelected;
  final double width;
  final double height;

  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool get _hasFrontImage => (widget.card.frontAssetPath ?? '').isNotEmpty;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = _bestTextColor(
      widget.theme.primaryColor,
      widget.theme.secondaryColor,
    );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final isKing = widget.card.id == 'the_royal_king';
        final floatY =
            math.sin(t * math.pi * 2) * (widget.isSelected ? 1.2 : 0.6);
        final artOffsetX = isKing ? math.sin(t * math.pi * 2) * 2.2 : 0.0;
        final artOffsetY = isKing ? math.cos(t * math.pi * 2) * 1.2 : 0.0;

        return Transform.translate(
          offset: Offset(0, floatY),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(widget.isSelected ? 0.26 : 0.18),
                  blurRadius: widget.isSelected ? 26 : 18,
                  offset: Offset(0, widget.isSelected ? 14 : 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_hasFrontImage)
                    Transform.translate(
                      offset: Offset(artOffsetX, artOffsetY),
                      child: Image.asset(
                        widget.card.frontAssetPath!,
                        fit: BoxFit.cover,
                        alignment: widget.card.id == 'summer_lighthouse'
                            ? const Alignment(-0.75, -1.05)
                            : Alignment.center,
                      ),
                    )
                  else
                    _TextFallbackFront(
                      card: widget.card,
                      theme: widget.theme,
                      textColor: textColor,
                    ),
                  _CardArtOverlay(
                    textColor: textColor,
                    title: widget.card.name,
                    showTitleBar: _hasFrontImage,
                    isSelected: widget.isSelected,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TextFallbackFront extends StatelessWidget {
  const _TextFallbackFront({
    required this.card,
    required this.theme,
    required this.textColor,
  });

  final ThemeCardItem card;
  final ThemeCardSet theme;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [theme.primaryColor, theme.secondaryColor],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            card.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textColor,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}

class _CardArtOverlay extends StatelessWidget {
  const _CardArtOverlay({
    required this.textColor,
    required this.title,
    required this.showTitleBar,
    required this.isSelected,
  });

  final Color textColor;
  final String title;
  final bool showTitleBar;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.00),
                  Colors.transparent,
                  Colors.black.withOpacity(showTitleBar ? 0.42 : 0.08),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),
        ),
        if (showTitleBar)
          Positioned(
            left: 8,
            right: 8,
            bottom: 10,
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                height: 1.0,
                shadows: const [
                  Shadow(color: Colors.black87, blurRadius: 10),
                  Shadow(color: Colors.black54, blurRadius: 18),
                ],
              ),
            ),
          ),
      ],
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