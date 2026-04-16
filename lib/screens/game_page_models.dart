part of 'game_page.dart';

/// Private gameplay data models used by GamePage.
///
/// This file contains:
/// - card instance data used for unique cards in a running match
/// - opponent panel view data
/// - celebration/confetti item data

class _GameCardInstance {
  const _GameCardInstance({
    required this.instanceId,
    required this.card,
  });

  final String instanceId;
  final ThemeCardItem card;
}

class _OpponentViewData {
  const _OpponentViewData({
    required this.playerIndex,
    required this.label,
    required this.handCount,
    required this.setCount,
    required this.remainingTime,
    required this.isFinished,
    required this.isCurrentTurn,
  });

  final int playerIndex;
  final String label;
  final int handCount;
  final int setCount;
  final Duration? remainingTime;
  final bool isFinished;
  final bool isCurrentTurn;
}

class _CelebrationItem {
  const _CelebrationItem({
    required this.leftFactor,
    required this.size,
    required this.durationFactor,
    required this.swayFactor,
    required this.rotationFactor,
    required this.color,
    required this.isBalloon,
  });

  final double leftFactor;
  final double size;
  final double durationFactor;
  final double swayFactor;
  final double rotationFactor;
  final Color color;
  final bool isBalloon;
}