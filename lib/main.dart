// /Users/mehekpatel/Documents/Websites/Card Game/card_game_app/lib/main.dart
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'data/themes/all_theme_cards.dart';
import 'models/theme_card.dart';
import 'screens/game_page.dart';
import 'screens/game_rules_page.dart';

void main() {
  runApp(const CardGameApp());
}

class CardGameApp extends StatelessWidget {
  const CardGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Card Carnival',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF090B1A),
        textTheme: GoogleFonts.playfairDisplayTextTheme(),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _PassAndPlaySetupResult {
  const _PassAndPlaySetupResult({
    required this.playerCount,
    required this.playerNames,
  });

  final int playerCount;
  final List<String> playerNames;
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _heroRotationTimer;

  String _selectedThemeId = 'the_royal';
  int _heroStartIndex = 0;
  GameMode _selectedGameMode = GameMode.soloBot;
  GameTimerMode _selectedTimerMode = GameTimerMode.relaxed;
  int _selectedPlayerCount = 3;

  ThemeCardSet get _selectedTheme => getThemeCardSetById(_selectedThemeId);

  void _showComingSoon(String label) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$label coming soon')));
  }

  void _startHeroRotation() {
    _heroRotationTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) {
        return;
      }

      final cardCount = _selectedTheme.cards.length;
      if (cardCount == 0) {
        return;
      }

      setState(() {
        _heroStartIndex = (_heroStartIndex + 1) % cardCount;
      });
    });
  }

  void _startSelectedMode() async {
    switch (_selectedGameMode) {
      case GameMode.soloBot:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => GamePage(
              themeId: _selectedThemeId,
              mode: _selectedGameMode,
              timerMode: _selectedTimerMode,
              playerCount: 2,
              playerNames: const ['You', 'Bot'],
            ),
          ),
        );
        break;

      case GameMode.passAndPlay:
        final setup = await _showPassAndPlaySetupDialog(
          initialPlayerCount: _selectedPlayerCount,
        );
        if (!mounted || setup == null) {
          return;
        }

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => GamePage(
              themeId: _selectedThemeId,
              mode: _selectedGameMode,
              timerMode: _selectedTimerMode,
              playerCount: setup.playerCount,
              playerNames: setup.playerNames,
            ),
          ),
        );
        break;

      case GameMode.onlineComingSoon:
        _showComingSoon('Online Multiplayer');
        break;
    }
  }

  String _modeSubtitle(GameMode mode) {
    switch (mode) {
      case GameMode.soloBot:
        return 'Play against the bot';
      case GameMode.passAndPlay:
        return '2 to 4 players on one device';
      case GameMode.onlineComingSoon:
        return 'Play with friends online';
    }
  }

  String _timerSubtitle(GameTimerMode mode) {
    switch (mode) {
      case GameTimerMode.quick:
        return '10 min each';
      case GameTimerMode.standard:
        return '15 min each';
      case GameTimerMode.relaxed:
        return 'No timer';
    }
  }

  String _playerCountSubtitle(int count) {
    if (count == 2) {
      return 'Classic head-to-head';
    }
    if (count == 3) {
      return 'Three player table';
    }
    return 'Four player table';
  }

  Future<_PassAndPlaySetupResult?> _showPassAndPlaySetupDialog({
    required int initialPlayerCount,
  }) async {
    var playerCount = initialPlayerCount;

    final controllers = List<TextEditingController>.generate(
      5,
      (index) => TextEditingController(text: 'Player ${index + 1}'),
    );

    final result = await showDialog<_PassAndPlaySetupResult>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setLocalState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 520),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.alphaBlend(
                        _selectedTheme.primaryColor.withOpacity(0.22),
                        const Color(0xFF14192C),
                      ),
                      Color.alphaBlend(
                        _selectedTheme.secondaryColor.withOpacity(0.18),
                        const Color(0xFF0F1426),
                      ),
                    ],
                  ),
                  border: Border.all(color: Colors.white.withOpacity(0.10)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pass-and-Play Setup',
                      style: GoogleFonts.playfairDisplay(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Choose the number of players and enter their names.',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 18),
                    DropdownButtonFormField<int>(
                      value: playerCount,
                      dropdownColor: const Color(0xFF1A2034),
                      decoration: InputDecoration(
                        labelText: 'Players',
                        labelStyle: const TextStyle(color: Colors.white70),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.06),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: Colors.white.withOpacity(0.10),
                          ),
                        ),
                      ),
                      style: const TextStyle(color: Colors.white),
                      items: List<DropdownMenuItem<int>>.generate(
                        3,
                        (index) => DropdownMenuItem<int>(
                          value: index + 2,
                          child: Text('${index + 2} players'),
                        ),
                      ),
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        setLocalState(() {
                          playerCount = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Player Names',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < playerCount; i++) ...[
                      TextField(
                        controller: controllers[i],
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Player ${i + 1} name',
                          labelStyle: const TextStyle(color: Colors.white70),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.06),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Colors.white.withOpacity(0.10),
                            ),
                          ),
                        ),
                      ),
                      if (i != playerCount - 1) const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.of(dialogContext).pop(),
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
                              final names = List<String>.generate(playerCount, (i) {
                                final value = controllers[i].text.trim();
                                return value.isEmpty ? 'Player ${i + 1}' : value;
                              });

                              Navigator.of(dialogContext).pop(
                                _PassAndPlaySetupResult(
                                  playerCount: playerCount,
                                  playerNames: names,
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _selectedTheme.primaryColor,
                              foregroundColor: _bestTextColor(
                                _selectedTheme.primaryColor,
                                _selectedTheme.secondaryColor,
                              ),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text('Start'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    for (final controller in controllers) {
      controller.dispose();
    }

    return result;
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
    _startHeroRotation();
  }

  @override
  void dispose() {
    _heroRotationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  List<Widget> _buildBubbles(Size size) {
    double w(double percent) => size.width * percent;
    double h(double percent) => size.height * percent;

    return [
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.02),
        top: h(0.06),
        size: 90,
        dx: 18,
        dy: 16,
        phase: 0.2,
        color: const Color(0x22FFFFFF),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.18),
        top: h(0.12),
        size: 58,
        dx: 12,
        dy: 14,
        phase: 1.0,
        color: const Color(0x22BFDBFE),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.34),
        top: h(0.08),
        size: 72,
        dx: 15,
        dy: 12,
        phase: 2.1,
        color: const Color(0x22DDD6FE),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.56),
        top: h(0.10),
        size: 54,
        dx: 11,
        dy: 13,
        phase: 0.7,
        color: const Color(0x22F9A8D4),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.76),
        top: h(0.07),
        size: 84,
        dx: 16,
        dy: 18,
        phase: 1.8,
        color: const Color(0x22C084FC),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.10),
        top: h(0.28),
        size: 64,
        dx: 12,
        dy: 15,
        phase: 2.7,
        color: const Color(0x22A5F3FC),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.28),
        top: h(0.32),
        size: 42,
        dx: 10,
        dy: 10,
        phase: 0.4,
        color: const Color(0x22FFFFFF),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.47),
        top: h(0.26),
        size: 110,
        dx: 18,
        dy: 16,
        phase: 1.5,
        color: const Color(0x223B82F6),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.70),
        top: h(0.30),
        size: 50,
        dx: 11,
        dy: 12,
        phase: 2.4,
        color: const Color(0x22FBCFE8),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.84),
        top: h(0.24),
        size: 62,
        dx: 13,
        dy: 14,
        phase: 0.9,
        color: const Color(0x22E9D5FF),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.06),
        top: h(0.52),
        size: 76,
        dx: 14,
        dy: 16,
        phase: 2.0,
        color: const Color(0x2293C5FD),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.22),
        top: h(0.58),
        size: 46,
        dx: 10,
        dy: 10,
        phase: 0.6,
        color: const Color(0x22FFFFFF),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.40),
        top: h(0.56),
        size: 60,
        dx: 12,
        dy: 13,
        phase: 1.6,
        color: const Color(0x22DDD6FE),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.58),
        top: h(0.60),
        size: 40,
        dx: 9,
        dy: 11,
        phase: 2.8,
        color: const Color(0x22FFFFFF),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.76),
        top: h(0.56),
        size: 92,
        dx: 16,
        dy: 15,
        phase: 1.1,
        color: const Color(0x2238BDF8),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.14),
        top: h(0.78),
        size: 56,
        dx: 11,
        dy: 13,
        phase: 0.3,
        color: const Color(0x22F9A8D4),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.34),
        top: h(0.82),
        size: 74,
        dx: 14,
        dy: 16,
        phase: 2.2,
        color: const Color(0x22BFDBFE),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.56),
        top: h(0.80),
        size: 48,
        dx: 10,
        dy: 11,
        phase: 1.3,
        color: const Color(0x22FFFFFF),
      ),
      _FloatingBubble(
        progress: _controller.value,
        left: w(0.78),
        top: h(0.76),
        size: 66,
        dx: 13,
        dy: 14,
        phase: 2.6,
        color: const Color(0x22C4B5FD),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _selectedTheme.primaryColor.withOpacity(0.28),
              _selectedTheme.secondaryColor.withOpacity(0.18),
              const Color(0xFF090B1A),
            ],
          ),
        ),
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final size = MediaQuery.of(context).size;
                return Stack(children: _buildBubbles(size));
              },
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isWide ? 980 : double.infinity,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _CircleIconButton(
                              icon: Icons.person_rounded,
                              onTap: () => _showComingSoon('Login'),
                            ),
                            const Spacer(),
                            _CircleIconButton(
                              icon: Icons.settings_rounded,
                              onTap: () => _showComingSoon('Settings'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        _HeroArtwork(
                          progress: _controller.value,
                          theme: _selectedTheme,
                          startIndex: _heroStartIndex,
                        ),
                        const SizedBox(height: 27),
                        Text(
                          'Welcome to Card Carnival!',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.playfairDisplay(
                            color: Colors.white,
                            fontSize: 44,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Fun and full of surprises.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cormorantGaramond(
                            color: const Color(0xFFD8DDF8),
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 25),
                        _ModeSelectorCard(
                          selectedMode: _selectedGameMode,
                          onModeSelected: (mode) {
                            setState(() {
                              _selectedGameMode = mode;
                            });
                          },
                          subtitleBuilder: _modeSubtitle,
                        ),
                        const SizedBox(height: 18),
                        _TimerSelectorCard(
                          selectedMode: _selectedTimerMode,
                          onModeSelected: (mode) {
                            setState(() {
                              _selectedTimerMode = mode;
                            });
                          },
                          subtitleBuilder: _timerSubtitle,
                        ),
                        if (_selectedGameMode == GameMode.passAndPlay) ...[
                          const SizedBox(height: 18),
                          _PlayerCountSelectorCard(
                            selectedCount: _selectedPlayerCount,
                            onCountSelected: (count) {
                              setState(() {
                                _selectedPlayerCount = count;
                              });
                            },
                            subtitleBuilder: _playerCountSubtitle,
                          ),
                        ],
                        const SizedBox(height: 25),
                        SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: ElevatedButton(
                            onPressed: _startSelectedMode,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _selectedTheme.primaryColor,
                              foregroundColor: _selectedTheme.id == 'summer'
                                  ? const Color(0xFF1F2A37)
                                  : Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text(
                              _selectedGameMode == GameMode.soloBot
                                  ? 'Play Solo'
                                  : _selectedGameMode == GameMode.passAndPlay
                                      ? 'Start Pass-and-Play'
                                      : 'Online Multiplayer',
                              style: GoogleFonts.playfairDisplay(
                                color: _selectedTheme.id == 'summer'
                                    ? const Color(0xFF1F2A37)
                                    : Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _SecondaryButton(
                                label: 'How to Play',
                                icon: Icons.menu_book_rounded,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => GameRulesPage(
                                        themeId: _selectedThemeId,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _SecondaryButton(
                                label: 'Themes',
                                icon: Icons.auto_awesome_rounded,
                                onTap: () async {
                                  final selectedThemeId =
                                      await Navigator.of(context).push<String>(
                                    MaterialPageRoute(
                                      builder: (_) => ThemesPage(
                                        selectedThemeId: _selectedThemeId,
                                      ),
                                    ),
                                  );

                                  if (selectedThemeId != null) {
                                    setState(() {
                                      _selectedThemeId = selectedThemeId;
                                      _heroStartIndex = 0;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _SupportButton(
                          onTap: () => _showComingSoon('Support Us'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeSelectorCard extends StatelessWidget {
  const _ModeSelectorCard({
    required this.selectedMode,
    required this.onModeSelected,
    required this.subtitleBuilder,
  });

  final GameMode selectedMode;
  final ValueChanged<GameMode> onModeSelected;
  final String Function(GameMode mode) subtitleBuilder;

  @override
  Widget build(BuildContext context) {
    return _SelectionCardShell(
      title: 'Choose Game Mode',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tileWidth = (constraints.maxWidth - 24) / 3;

          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: tileWidth,
                child: _ModeOptionTile(
                  title: 'Solo',
                  subtitle: subtitleBuilder(GameMode.soloBot),
                  isSelected: selectedMode == GameMode.soloBot,
                  onTap: () => onModeSelected(GameMode.soloBot),
                  icon: Icons.smart_toy_rounded,
                ),
              ),
              SizedBox(
                width: tileWidth,
                child: _ModeOptionTile(
                  title: 'Pass & Play',
                  subtitle: subtitleBuilder(GameMode.passAndPlay),
                  isSelected: selectedMode == GameMode.passAndPlay,
                  onTap: () => onModeSelected(GameMode.passAndPlay),
                  icon: Icons.people_alt_rounded,
                ),
              ),
              SizedBox(
                width: tileWidth,
                child: _ModeOptionTile(
                  title: 'Online',
                  subtitle: subtitleBuilder(GameMode.onlineComingSoon),
                  isSelected: selectedMode == GameMode.onlineComingSoon,
                  onTap: () => onModeSelected(GameMode.onlineComingSoon),
                  icon: Icons.public_rounded,
                  trailing: 'Soon',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TimerSelectorCard extends StatelessWidget {
  const _TimerSelectorCard({
    required this.selectedMode,
    required this.onModeSelected,
    required this.subtitleBuilder,
  });

  final GameTimerMode selectedMode;
  final ValueChanged<GameTimerMode> onModeSelected;
  final String Function(GameTimerMode mode) subtitleBuilder;

  @override
  Widget build(BuildContext context) {
    return _SelectionCardShell(
      title: 'Choose Timer',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tileWidth = (constraints.maxWidth - 24) / 3;

          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: tileWidth,
                child: _TimerOptionTile(
                  title: 'Quick',
                  subtitle: subtitleBuilder(GameTimerMode.quick),
                  isSelected: selectedMode == GameTimerMode.quick,
                  onTap: () => onModeSelected(GameTimerMode.quick),
                  icon: Icons.flash_on_rounded,
                ),
              ),
              SizedBox(
                width: tileWidth,
                child: _TimerOptionTile(
                  title: 'Standard',
                  subtitle: subtitleBuilder(GameTimerMode.standard),
                  isSelected: selectedMode == GameTimerMode.standard,
                  onTap: () => onModeSelected(GameTimerMode.standard),
                  icon: Icons.schedule_rounded,
                ),
              ),
              SizedBox(
                width: tileWidth,
                child: _TimerOptionTile(
                  title: 'Relaxed',
                  subtitle: subtitleBuilder(GameTimerMode.relaxed),
                  isSelected: selectedMode == GameTimerMode.relaxed,
                  onTap: () => onModeSelected(GameTimerMode.relaxed),
                  icon: Icons.spa_rounded,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PlayerCountSelectorCard extends StatelessWidget {
  const _PlayerCountSelectorCard({
    required this.selectedCount,
    required this.onCountSelected,
    required this.subtitleBuilder,
  });

  final int selectedCount;
  final ValueChanged<int> onCountSelected;
  final String Function(int count) subtitleBuilder;

  @override
  Widget build(BuildContext context) {
    return _SelectionCardShell(
      title: 'Choose Players',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tileWidth = (constraints.maxWidth - 24) / 3;

          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: tileWidth,
                child: _PlayerCountTile(
                  title: '2 Players',
                  subtitle: subtitleBuilder(2),
                  isSelected: selectedCount == 2,
                  onTap: () => onCountSelected(2),
                  icon: Icons.person_2_rounded,
                ),
              ),
              SizedBox(
                width: tileWidth,
                child: _PlayerCountTile(
                  title: '3 Players',
                  subtitle: subtitleBuilder(3),
                  isSelected: selectedCount == 3,
                  onTap: () => onCountSelected(3),
                  icon: Icons.groups_2_rounded,
                ),
              ),
              SizedBox(
                width: tileWidth,
                child: _PlayerCountTile(
                  title: '4 Players',
                  subtitle: subtitleBuilder(4),
                  isSelected: selectedCount == 4,
                  onTap: () => onCountSelected(4),
                  icon: Icons.groups_rounded,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SelectionCardShell extends StatelessWidget {
  const _SelectionCardShell({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.playfairDisplay(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _ModeOptionTile extends StatelessWidget {
  const _ModeOptionTile({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
    required this.icon,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData icon;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return _SelectorTileBase(
      title: title,
      subtitle: subtitle,
      isSelected: isSelected,
      onTap: onTap,
      icon: icon,
      height: 128,
      trailing: trailing,
    );
  }
}

class _TimerOptionTile extends StatelessWidget {
  const _TimerOptionTile({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return _SelectorTileBase(
      title: title,
      subtitle: subtitle,
      isSelected: isSelected,
      onTap: onTap,
      icon: icon,
      height: 112,
    );
  }
}

class _PlayerCountTile extends StatelessWidget {
  const _PlayerCountTile({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return _SelectorTileBase(
      title: title,
      subtitle: subtitle,
      isSelected: isSelected,
      onTap: onTap,
      icon: icon,
      height: 112,
    );
  }
}

class _SelectorTileBase extends StatelessWidget {
  const _SelectorTileBase({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
    required this.icon,
    required this.height,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData icon;
  final double height;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? Colors.white.withOpacity(0.10)
          : Colors.white.withOpacity(0.04),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected
                  ? Colors.white.withOpacity(0.24)
                  : Colors.white.withOpacity(0.08),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Icon(icon, color: Colors.white.withOpacity(0.92), size: 18),
                  const Spacer(),
                  if (trailing != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.10),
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
              const Spacer(),
              Text(
                title,
                style: GoogleFonts.playfairDisplay(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFD8DDF8),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroArtwork extends StatelessWidget {
  const _HeroArtwork({
    required this.progress,
    required this.theme,
    required this.startIndex,
  });

  final double progress;
  final ThemeCardSet theme;
  final int startIndex;

  @override
  Widget build(BuildContext context) {
    final t = progress * math.pi * 2;
    final floatY = math.sin(t) * 7;
    final sway = math.sin(t * 0.8) * 0.025;

    final cards = theme.cards;

    ThemeCardItem? cardAtOffset(int offset) {
      if (cards.isEmpty) {
        return null;
      }

      final index = (startIndex + offset) % cards.length;
      return cards[index];
    }

    final leftCard = cardAtOffset(0);
    final centerCard = cardAtOffset(1);
    final rightCard = cardAtOffset(2);

    return Transform.translate(
      offset: Offset(0, floatY),
      child: Transform.rotate(
        angle: sway,
        child: SizedBox(
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const _AccentOrb(
                top: 10,
                left: 56,
                size: 16,
                color: Color(0x55FFFFFF),
              ),
              const _AccentOrb(
                top: 30,
                right: 76,
                size: 12,
                color: Color(0x55C084FC),
              ),
              const _AccentOrb(
                bottom: 26,
                left: 92,
                size: 14,
                color: Color(0x5538BDF8),
              ),
              _TiltedCard(
                angle: -0.24,
                offsetX: -78,
                offsetY: 12,
                colors: [theme.primaryColor, theme.secondaryColor],
                icon: leftCard?.icon ?? Icons.auto_awesome_rounded,
                label: leftCard?.name ?? 'Card',
                frontAssetPath: leftCard?.frontAssetPath,
              ),
              _TiltedCard(
                angle: 0.0,
                offsetX: 0,
                offsetY: 0,
                colors: [theme.secondaryColor, theme.primaryColor],
                icon: centerCard?.icon ?? Icons.style_rounded,
                label: centerCard?.name ?? 'Card',
                frontAssetPath: centerCard?.frontAssetPath,
                isCenter: true,
              ),
              _TiltedCard(
                angle: 0.24,
                offsetX: 78,
                offsetY: 12,
                colors: [theme.primaryColor, theme.secondaryColor],
                icon: rightCard?.icon ?? Icons.casino_rounded,
                label: rightCard?.name ?? 'Card',
                frontAssetPath: rightCard?.frontAssetPath,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TiltedCard extends StatelessWidget {
  const _TiltedCard({
    required this.angle,
    required this.offsetX,
    required this.offsetY,
    required this.colors,
    required this.icon,
    required this.label,
    this.frontAssetPath,
    this.isCenter = false,
  });

  final double angle;
  final double offsetX;
  final double offsetY;
  final List<Color> colors;
  final IconData icon;
  final String label;
  final String? frontAssetPath;
  final bool isCenter;

  @override
  Widget build(BuildContext context) {
    final cardTextColor = _bestTextColor(colors[0], colors[1]);
    final hasImage = (frontAssetPath ?? '').isNotEmpty;

    return Transform.translate(
      offset: Offset(offsetX, offsetY),
      child: Transform.rotate(
        angle: angle,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 0.3, sigmaY: 0.3),
            child: Container(
              width: isCenter ? 144 : 124,
              height: isCenter ? 184 : 164,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 24,
                    offset: Offset(0, 14),
                  ),
                ],
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (hasImage)
                    Image.asset(
                      frontAssetPath!,
                      fit: BoxFit.cover,
                    ),
                  if (!hasImage)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: cardTextColor,
                            fontSize: isCenter ? 22 : 18,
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

class _FloatingBubble extends StatelessWidget {
  const _FloatingBubble({
    required this.progress,
    required this.size,
    required this.color,
    this.left,
    this.top,
    this.dx = 0,
    this.dy = 0,
    this.phase = 0,
  });

  final double progress;
  final double size;
  final Color color;
  final double? left;
  final double? top;
  final double dx;
  final double dy;
  final double phase;

  @override
  Widget build(BuildContext context) {
    final t = (progress * math.pi * 2) + phase;
    final offsetX = math.sin(t) * dx;
    final offsetY = math.cos(t) * dy;
    final scale = 0.97 + (math.sin(t) * 0.03);

    return Positioned(
      left: left,
      top: top,
      child: IgnorePointer(
        child: Transform.translate(
          offset: Offset(offsetX, offsetY),
          child: Transform.scale(
            scale: scale,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.08),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withOpacity(0.12)),
          backgroundColor: Colors.white.withOpacity(0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        label: Text(
          label,
          style: GoogleFonts.cormorantGaramond(
            fontSize: 19,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SupportButton extends StatelessWidget {
  const _SupportButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.04),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Text(
          'Support Us',
          style: GoogleFonts.cormorantGaramond(
            color: const Color(0xFFE5EAFF),
            fontSize: 21,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _AccentOrb extends StatelessWidget {
  const _AccentOrb({
    this.top,
    this.right,
    this.bottom,
    this.left,
    required this.size,
    required this.color,
  });

  final double? top;
  final double? right;
  final double? bottom;
  final double? left;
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
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class ThemesPage extends StatefulWidget {
  const ThemesPage({
    super.key,
    required this.selectedThemeId,
  });

  final String selectedThemeId;

  @override
  State<ThemesPage> createState() => _ThemesPageState();
}

class _ThemesPageState extends State<ThemesPage> {
  String? _hoveredThemeId;

  @override
  Widget build(BuildContext context) {
    final themes = allThemeCardSets
        .map(
          (theme) => _ThemeCardData(
            id: theme.id,
            name: theme.displayName,
            colors: [theme.primaryColor, theme.secondaryColor],
            icon: theme.cards.isNotEmpty
                ? theme.cards.first.icon
                : Icons.style_rounded,
            backAssetPath: theme.backAssetPath,
          ),
        )
        .toList();

    final visibleThemes = themes.take(6).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF090B1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text(
          'Themes',
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            const crossAxisCount = 3;
            const rowCount = 2;
            const crossAxisSpacing = 12.0;
            const mainAxisSpacing = 12.0;

            final totalHorizontalSpacing =
                crossAxisSpacing * (crossAxisCount - 1);
            final totalVerticalSpacing = mainAxisSpacing * (rowCount - 1);
            final tileWidth =
                (constraints.maxWidth - totalHorizontalSpacing) /
                    crossAxisCount;
            final tileHeight =
                (constraints.maxHeight - totalVerticalSpacing) / rowCount;
            final childAspectRatio = tileWidth / tileHeight;

            return GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visibleThemes.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: crossAxisSpacing,
                mainAxisSpacing: mainAxisSpacing,
                childAspectRatio: childAspectRatio,
              ),
              itemBuilder: (context, index) {
                final theme = visibleThemes[index];
                return _ThemeTile(
                  theme: theme,
                  isSelected: theme.id == widget.selectedThemeId,
                  isHovered: _hoveredThemeId == theme.id,
                  hasHoveredTile: _hoveredThemeId != null,
                  onHoverChanged: (hovered) {
                    setState(() {
                      if (hovered) {
                        _hoveredThemeId = theme.id;
                      } else if (_hoveredThemeId == theme.id) {
                        _hoveredThemeId = null;
                      }
                    });
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _ThemeCardData {
  const _ThemeCardData({
    required this.id,
    required this.name,
    required this.colors,
    required this.icon,
    this.backAssetPath,
  });

  final String id;
  final String name;
  final List<Color> colors;
  final IconData icon;
  final String? backAssetPath;
}

class _ThemeTile extends StatefulWidget {
  const _ThemeTile({
    required this.theme,
    required this.isSelected,
    required this.isHovered,
    required this.hasHoveredTile,
    required this.onHoverChanged,
  });

  final _ThemeCardData theme;
  final bool isSelected;
  final bool isHovered;
  final bool hasHoveredTile;
  final ValueChanged<bool> onHoverChanged;

  @override
  State<_ThemeTile> createState() => _ThemeTileState();
}

class _ThemeTileState extends State<_ThemeTile> {
  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final isSelected = widget.isSelected;
    final isHovered = widget.isHovered;
    final isDimmed = widget.hasHoveredTile && !isHovered;
    final hasBackImage = (theme.backAssetPath ?? '').isNotEmpty;

    final showGlow = isHovered;
    final borderColor = isSelected
        ? Colors.white.withOpacity(showGlow ? 0.95 : 0.55)
        : (isHovered
            ? Colors.white.withOpacity(0.22)
            : Colors.transparent);

    final glowColor = theme.colors.first.withOpacity(showGlow ? 0.45 : 0.0);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => widget.onHoverChanged(true),
      onExit: (_) => widget.onHoverChanged(false),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: isDimmed ? 0.9 : 0),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        builder: (context, blurSigma, child) {
          return ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
            child: child,
          );
        },
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          opacity: isDimmed ? 0.7 : 1.0,
          child: AnimatedScale(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            scale: isHovered ? 1.015 : (isDimmed ? 0.99 : 1.0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  const BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  ),
                  if (showGlow)
                    BoxShadow(
                      color: glowColor,
                      blurRadius: 24,
                      spreadRadius: 2,
                      offset: const Offset(0, 0),
                    ),
                ],
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  Navigator.of(context).pop(theme.id);
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: hasBackImage ? const Color(0xFF0F0A08) : null,
                    border: Border.all(
                      color: borderColor,
                      width: isSelected ? 2.0 : 1.2,
                    ),
                    gradient: hasBackImage
                        ? null
                        : LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: theme.colors,
                          ),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: hasBackImage
                              ? Container(
                                  color: const Color(0xFF0F0A08),
                                  padding: const EdgeInsets.all(10),
                                  child: Image.asset(
                                    theme.backAssetPath!,
                                    fit: BoxFit.contain,
                                    alignment: Alignment.center,
                                  ),
                                )
                              : Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: theme.colors,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.transparent,
                                Colors.black.withOpacity(0.30),
                              ],
                              stops: const [0.0, 0.6, 1.0],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Stack(
                          children: [
                            if (isSelected)
                              Positioned(
                                top: 0,
                                left: 0,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.92),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: theme.colors.first,
                                  ),
                                ),
                              ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Text(
                                theme.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.playfairDisplay(
                                  color: theme.id == 'easter'
                                      ? const Color(0xFFE43F8E)
                                      : theme.id == 'summer'
                                      ? const Color(0xFF6ED1FF)
                                      : theme.id == 'halloween'
                                        ? const Color.fromARGB(255, 208, 68, 3)
                                        : theme.id == 'christmas'
                                          ? const Color(0xFFFFD9D9)
                                          : theme.id == 'forest'
                                            ? const Color.fromARGB(255, 56, 183, 36)
                                            : theme.id == 'the_royal'
                                              ? const Color(0xFFFFE7A8)
                                              : Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  height: 1.0,
                                  shadows: const [
                                    Shadow(
                                      color: Colors.black87,
                                      blurRadius: 8,
                                    ),
                                  ],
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
            ),
          ),
        ),
      ),
    );
  }
}

Color _bestTextColor(Color a, Color b) {
  final brightnessA = ThemeData.estimateBrightnessForColor(a);
  final brightnessB = ThemeData.estimateBrightnessForColor(b);
  final darkCount = [
    brightnessA,
    brightnessB,
  ].where((brightness) => brightness == Brightness.dark).length;

  return darkCount >= 1 ? Colors.white : Colors.black87;
}
