// /Users/mehekpatel/Documents/Websites/Card Game/card_game_app/lib/screens/game_rules_page.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/themes/all_theme_cards.dart';
import 'game_rules.dart';
import '../models/theme_card.dart';

class GameRulesPage extends StatelessWidget {
  const GameRulesPage({
    super.key,
    required this.themeId,
  });

  final String themeId;

  @override
  Widget build(BuildContext context) {
    final theme = getThemeCardSetById(themeId);
    final textColor = _bestTextColor(theme.primaryColor, theme.secondaryColor);
    final discardedCount =
        GameRules.penaltyHandCount - GameRules.handCountAfterPenalty;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.primaryColor.withOpacity(0.28),
              theme.secondaryColor.withOpacity(0.16),
              const Color(0xFF090B1A),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            child: Column(
              children: [
                Row(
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
                            'How to Play',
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
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                    ),
                    child: ListView(
                      children: [
                        _SectionTitle(
                          title: 'Quick Demo',
                        ),
                        const SizedBox(height: 12),
                        _RulesDemoPlayer(theme: theme),
                        const SizedBox(height: 22),
                        _RulesSection(
                          title: 'Goal',
                          children: [
                            'Make ${GameRules.setsToWin} completed sets to win.',
                            'A set must contain exactly 3 matching cards of the same type.',
                          ],
                        ),
                        _RulesSection(
                          title: 'Starting Hand',
                          children: [
                            'Each player starts with ${GameRules.initialHandSize} cards.',
                          ],
                        ),
                        const _RulesSection(
                          title: 'Turn Flow',
                          children: [
                            'Select cards by tapping them.',
                            'Arrange Cards helps you group similar cards faster.',
                            'You may submit exactly 3 matching selected cards as a set.',
                            'You may discard exactly 1 selected card to end your turn.',
                            'If you press Draw, you draw 1 card from the draw pile and your turn ends immediately.',
                            'You cannot draw from the discard pile.',
                          ],
                        ),
                        _RulesSection(
                          title: 'Winning',
                          children: [
                            'A player finishes after completing ${GameRules.setsToWin} sets.',
                            'In solo and 2-player games, the first player to finish wins.',
                            'In local multiplayer with 3 or more players, the first player who finishes is out, and the game ends after the second player finishes.',
                          ],
                        ),
                        _RulesSection(
                          title: 'Hand Limit Penalty',
                          children: [
                            'If you have 0 completed sets and reach ${GameRules.warningHandCount} cards, you get a warning.',
                            'If you have 0 completed sets and reach ${GameRules.penaltyHandCount} cards, the penalty triggers.',
                            'The penalty discards $discardedCount random cards and reduces your hand to ${GameRules.handCountAfterPenalty} cards.',
                          ],
                        ),
                        const _RulesSection(
                          title: 'Timer',
                          children: [
                            'Quick mode gives each player 10 minutes.',
                            'Standard mode gives each player 15 minutes.',
                            'Relaxed mode has no timer.',
                            'If your time runs out, you lose the match.',
                          ],
                        ),
                        _RulesSection(
                          title: 'Tips',
                          children: [
                            'Keep Auto Submit on if you want the game to catch completed sets for you.',
                            'Use Arrange Cards often to spot matching groups quickly.',
                            'Do not hold random cards too long if you still have 0 sets.',
                            'When only 1 card is selected, discard it quickly if it does not help a future set.',
                            'Watch the timer badge in Quick and Standard mode.',
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                theme.primaryColor.withOpacity(0.22),
                                theme.secondaryColor.withOpacity(0.18),
                              ],
                            ),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.10),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(0.12),
                                ),
                                child: Icon(
                                  Icons.tips_and_updates_rounded,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Best beginner setup: keep Auto Submit turned on, use Arrange Cards often, and avoid reaching ${GameRules.warningHandCount} cards with 0 sets.',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.playfairDisplay(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    );
  }
}

class _RulesDemoPlayer extends StatefulWidget {
  const _RulesDemoPlayer({
    required this.theme,
  });

  final ThemeCardSet theme;

  @override
  State<_RulesDemoPlayer> createState() => _RulesDemoPlayerState();
}

class _RulesDemoPlayerState extends State<_RulesDemoPlayer> {
  late final PageController _pageController;
  Timer? _timer;
  int _pageIndex = 0;

  late final List<_DemoStepData> _steps;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 1);
    _steps = _buildSteps();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients) {
        return;
      }

      final nextPage = (_pageIndex + 1) % _steps.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  List<_DemoStepData> _buildSteps() {
    final cards = widget.theme.cards;
    final fallback = cards.isNotEmpty ? cards.first.name : 'Card';

    String nameAt(int index, String fallbackName) {
      if (cards.isEmpty) {
        return fallbackName;
      }
      return cards[index % cards.length].name;
    }

    final matchName = nameAt(0, fallback);
    final otherA = nameAt(1, 'Other');
    final otherB = nameAt(2, 'Other');
    final otherC = nameAt(3, 'Other');

    return [
      _DemoStepData(
        title: '1. Draw',
        subtitle: 'Tap Draw to take 1 card from the draw pile. Your turn ends immediately after drawing.',
        handLabels: [matchName, otherA, otherB, otherC, matchName],
        selectedIndexes: const [],
        submittedLabels: const [],
        handCountLabel: '5 → 6 cards',
        badge: 'Turn ends after draw',
        demoType: _DemoType.draw,
      ),
      _DemoStepData(
        title: '2. Make a Set',
        subtitle: 'Select exactly 3 matching cards, then submit them as a completed set.',
        handLabels: [matchName, matchName, matchName, otherA, otherB],
        selectedIndexes: const [0, 1, 2],
        submittedLabels: const [],
        handCountLabel: '3 selected',
        badge: 'Submit 3 matching cards',
        demoType: _DemoType.submit,
      ),
      _DemoStepData(
        title: '3. Discard',
        subtitle: 'Select exactly 1 card, then discard it to end your turn.',
        handLabels: [otherA, matchName, otherB, otherC, matchName],
        selectedIndexes: const [2],
        submittedLabels: [matchName, matchName, matchName],
        handCountLabel: '1 selected',
        badge: 'Discard 1 selected card',
        demoType: _DemoType.discard,
      ),
      _DemoStepData(
        title: '4. Penalty',
        subtitle: 'If you still have 0 sets and reach 12 cards, 5 random cards are discarded and your hand goes back to 7.',
        handLabels: [
          matchName,
          otherA,
          otherB,
          otherC,
          nameAt(4, 'Card'),
          nameAt(5, 'Card'),
          nameAt(6, 'Card'),
        ],
        selectedIndexes: const [],
        submittedLabels: const [],
        handCountLabel: '12 → 7 cards',
        badge: 'Penalty at 12 cards',
        demoType: _DemoType.penalty,
      ),
      _DemoStepData(
        title: '5. Win',
        subtitle: 'Complete 3 sets to finish. In bigger local games, the next finisher decides the final end.',
        handLabels: [otherA, otherB],
        selectedIndexes: const [],
        submittedLabels: [
          matchName,
          matchName,
          matchName,
          otherA,
          otherA,
          otherA,
          otherB,
          otherB,
          otherB,
        ],
        handCountLabel: '3 sets complete',
        badge: 'Winner',
        demoType: _DemoType.win,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;

    return Column(
      children: [
        SizedBox(
          height: 690,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: PageView.builder(
              controller: _pageController,
              itemCount: _steps.length,
              onPageChanged: (value) {
                setState(() {
                  _pageIndex = value;
                });
              },
              itemBuilder: (context, index) {
                return _RulesDemoCard(
                  theme: theme,
                  step: _steps[index],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List<Widget>.generate(_steps.length, (index) {
            final active = index == _pageIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: active ? 20 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: active
                    ? Colors.white
                    : Colors.white.withOpacity(0.28),
                borderRadius: BorderRadius.circular(999),
              ),
            );
          }),
        ),
      ],
    );
  }
}

enum _DemoType {
  draw,
  submit,
  discard,
  penalty,
  win,
}

class _DemoStepData {
  const _DemoStepData({
    required this.title,
    required this.subtitle,
    required this.handLabels,
    required this.selectedIndexes,
    required this.submittedLabels,
    required this.handCountLabel,
    required this.badge,
    required this.demoType,
  });

  final String title;
  final String subtitle;
  final List<String> handLabels;
  final List<int> selectedIndexes;
  final List<String> submittedLabels;
  final String handCountLabel;
  final String badge;
  final _DemoType demoType;
}

class _RulesDemoCard extends StatelessWidget {
  const _RulesDemoCard({
    required this.theme,
    required this.step,
  });

  final ThemeCardSet theme;
  final _DemoStepData step;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withOpacity(0.04),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        step.title,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: theme.primaryColor.withOpacity(0.18),
                          border: Border.all(
                            color: theme.primaryColor.withOpacity(0.44),
                          ),
                        ),
                        child: Text(
                          step.badge,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    step.subtitle,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          theme.primaryColor.withOpacity(0.10),
                          theme.secondaryColor.withOpacity(0.08),
                          Colors.white.withOpacity(0.03),
                        ],
                      ),
                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _DemoMiniPanel(
                                title: 'Draw Pile',
                                child: _DemoPile(
                                  theme: theme,
                                  label: 'Draw',
                                  icon: Icons.layers_rounded,
                                  highlighted: step.demoType == _DemoType.draw,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _DemoMiniPanel(
                                title: 'Discard',
                                child: _DemoPile(
                                  theme: theme,
                                  label: 'Discard',
                                  icon: Icons.delete_outline_rounded,
                                  highlighted: step.demoType == _DemoType.discard,
                                  destructive: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _DemoMiniPanel(
                          title: 'Visible Completed Sets',
                          trailing: step.demoType == _DemoType.win
                              ? '3 / ${GameRules.setsToWin}'
                              : '${(step.submittedLabels.length / 3).floor()} / ${GameRules.setsToWin}',
                          child: step.submittedLabels.isEmpty
                              ? const Center(
                                  child: Text(
                                    'No completed sets yet',
                                    style: TextStyle(
                                      color: Colors.white60,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                )
                              : Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: step.submittedLabels
                                      .map(
                                        (label) => _DemoCardChip(
                                          label: label,
                                          theme: theme,
                                          compact: true,
                                        ),
                                      )
                                      .toList(),
                                ),
                        ),
                        const SizedBox(height: 14),
                        _DemoMiniPanel(
                          title: 'Your Hand',
                          trailing: step.handCountLabel,
                          child: Column(
                            children: [
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: List<Widget>.generate(
                                  step.handLabels.length,
                                  (index) => _DemoCardChip(
                                    label: step.handLabels[index],
                                    theme: theme,
                                    selected: step.selectedIndexes.contains(index),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              _buildActionHint(theme),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionHint(ThemeCardSet theme) {
    switch (step.demoType) {
      case _DemoType.draw:
        return _DemoHintBar(
          icon: Icons.arrow_downward_rounded,
          text: 'Tap Draw → receive 1 card → turn ends',
          color: theme.primaryColor,
        );
      case _DemoType.submit:
        return _DemoHintBar(
          icon: Icons.check_circle_rounded,
          text: '3 matching selected cards can be submitted as 1 set',
          color: theme.secondaryColor,
        );
      case _DemoType.discard:
        return _DemoHintBar(
          icon: Icons.delete_rounded,
          text: 'Select exactly 1 card and discard it to end the turn',
          color: const Color(0xFFEF9A9A),
        );
      case _DemoType.penalty:
        return _DemoHintBar(
          icon: Icons.warning_amber_rounded,
          text: 'At 12 cards with 0 sets, random cards are removed until 7 remain',
          color: const Color(0xFFFFD54F),
        );
      case _DemoType.win:
        return _DemoHintBar(
          icon: Icons.emoji_events_rounded,
          text: 'Complete 3 sets to finish the round',
          color: const Color(0xFFFFD54F),
        );
    }
  }
}

class _DemoMiniPanel extends StatelessWidget {
  const _DemoMiniPanel({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final String? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(18),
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
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              if (trailing != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    trailing!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _DemoPile extends StatelessWidget {
  const _DemoPile({
    required this.theme,
    required this.label,
    required this.icon,
    required this.highlighted,
    this.destructive = false,
  });

  final ThemeCardSet theme;
  final String label;
  final IconData icon;
  final bool highlighted;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = destructive
        ? <Color>[const Color(0xFF9C4A58), const Color(0xFFD2A1AC)]
        : <Color>[theme.primaryColor, theme.secondaryColor];

    final textColor = _bestTextColor(colors[0], colors[1]);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 100,
      height: 128,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        border: Border.all(
          color: highlighted
              ? Colors.white.withOpacity(0.70)
              : Colors.white.withOpacity(0.12),
          width: highlighted ? 2 : 1,
        ),
        boxShadow: [
          if (highlighted)
            BoxShadow(
              color: Colors.white.withOpacity(0.20),
              blurRadius: 18,
              spreadRadius: 1,
            ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Icon(icon, color: textColor, size: 22),
            ),
            const Spacer(),
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoCardChip extends StatelessWidget {
  const _DemoCardChip({
    required this.label,
    required this.theme,
    this.selected = false,
    this.compact = false,
  });

  final String label;
  final ThemeCardSet theme;
  final bool selected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final width = compact ? 74.0 : 92.0;
    final height = compact ? 94.0 : 118.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: width,
      height: height,
      transform: Matrix4.translationValues(0, selected ? -6 : 0, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.secondaryColor.withOpacity(0.90),
            theme.primaryColor.withOpacity(0.90),
          ],
        ),
        border: Border.all(
          color: selected
              ? Colors.white.withOpacity(0.88)
              : Colors.white.withOpacity(0.12),
          width: selected ? 2.0 : 1.0,
        ),
        boxShadow: [
          if (selected)
            BoxShadow(
              color: Colors.white.withOpacity(0.18),
              blurRadius: 16,
              spreadRadius: 1,
            ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(compact ? 8 : 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (selected)
              const Align(
                alignment: Alignment.topRight,
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              )
            else
              const SizedBox(height: 18),
            const Spacer(),
            Text(
              label,
              maxLines: compact ? 2 : 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: compact ? 13 : 14,
                fontWeight: FontWeight.w700,
                height: 1.05,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoHintBar extends StatelessWidget {
  const _DemoHintBar({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: color.withOpacity(0.14),
        border: Border.all(color: color.withOpacity(0.34)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RulesSection extends StatelessWidget {
  const _RulesSection({
    required this.title,
    required this.children,
  });

  final String title;
  final List<String> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.playfairDisplay(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          ...children.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Icon(
                      Icons.circle,
                      size: 8,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        height: 1.45,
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

Color _bestTextColor(Color a, Color b) {
  final brightnessA = ThemeData.estimateBrightnessForColor(a);
  final brightnessB = ThemeData.estimateBrightnessForColor(b);
  final darkCount = [brightnessA, brightnessB]
      .where((brightness) => brightness == Brightness.dark)
      .length;

  return darkCount >= 1 ? Colors.white : Colors.black87;
}