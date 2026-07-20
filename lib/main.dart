import 'package:flutter/material.dart';
import 'dart:ui';

// ─────────────────────────────────────────────────────────────────────────────
// Sample Habit Tracker — THREE UI themes (ui-design-languages skill):
//   • UiMode.minimal → Minimalism     (white, ink, emerald, whitespace)
//   • UiMode.glass   → Glassmorphism  (dark gradient, frosted translucent, gold)
//   • UiMode.clay    → Claymorphism   (puffy 3D pastel, dual soft shadows, big radius)
// Shared data model; theme chosen at runtime via the top-right segmented toggle.
// ─────────────────────────────────────────────────────────────────────────────

enum UiMode { minimal, glass, clay }

void main() => runApp(const HabitApp());

class Habit {
  final String name;
  final String emoji;
  final List<bool> days;
  Habit({required this.name, required this.emoji, required this.days});
  int get doneCount => days.where((d) => d).length;
  int get streak {
    int s = 0;
    for (int i = days.length - 1; i >= 0; i--) {
      if (days[i]) {
        s++;
      } else {
        break;
      }
    }
    return s;
  }
  double get progress => days.isEmpty ? 0 : doneCount / days.length;
}

final List<Habit> _seed = [
  Habit(name: 'Morning Run', emoji: '🏃', days: [true, true, false, true, true, false, true]),
  Habit(name: 'Read 20 min', emoji: '📚', days: [true, true, true, true, false, true, true]),
  Habit(name: 'Drink Water', emoji: '💧', days: [true, false, true, true, true, true, false]),
  Habit(name: 'Meditate', emoji: '🧘', days: [false, true, true, false, true, true, true]),
  Habit(name: 'No Sugar', emoji: '🍎', days: [true, true, true, true, true, false, false]),
];

class HabitApp extends StatefulWidget {
  const HabitApp({super.key});
  @override
  State<HabitApp> createState() => _HabitAppState();
}

class _HabitAppState extends State<HabitApp> {
  UiMode _mode = UiMode.clay;
  final List<Habit> _habits = _seed.map((h) => Habit(name: h.name, emoji: h.emoji, days: List.from(h.days))).toList();

  void _cycle() => setState(() => _mode = UiMode.values[(_mode.index + 1) % UiMode.values.length]);
  void _toggleDay(int h, int d) => setState(() => _habits[h].days[d] = !_habits[h].days[d]);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Habit Tracker',
      theme: _theme(),
      home: _Home(mode: _mode, habits: _habits, onCycle: _cycle, onToggleDay: _toggleDay),
    );
  }

  ThemeData _theme() {
    switch (_mode) {
      case UiMode.minimal:
        const ink = Color(0xFF1A1A1A);
        const accent = Color(0xFF10B981);
        return ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFFAFAFA),
          colorScheme: ColorScheme.fromSeed(seedColor: accent, surface: const Color(0xFFFAFAFA)),
          textTheme: const TextTheme(
            displaySmall: TextStyle(fontWeight: FontWeight.w600, letterSpacing: -0.5, color: ink),
            titleLarge: TextStyle(fontWeight: FontWeight.w600, color: ink),
            bodyMedium: TextStyle(color: Color(0x991A1A1A)),
          ),
          appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFFAFAFA), elevation: 0, foregroundColor: ink),
        );
      case UiMode.glass:
        const gold = Color(0xFFE3C766);
        return ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF0B0B12),
          colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark),
          textTheme: const TextTheme(
            displaySmall: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
            titleLarge: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
            bodyMedium: TextStyle(color: Color(0xB3FFFFFF)),
          ),
          appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0, foregroundColor: Colors.white),
        );
      case UiMode.clay:
        const accent = Color(0xFF7C5CFF); // soft violet
        return ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF3EEFF),
          colorScheme: ColorScheme.fromSeed(seedColor: accent, surface: const Color(0xFFF3EEFF)),
          textTheme: const TextTheme(
            displaySmall: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF3A2E5C)),
            titleLarge: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF3A2E5C)),
            bodyMedium: TextStyle(color: Color(0x993A2E5C)),
          ),
          appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF3EEFF), elevation: 0, foregroundColor: Color(0xFF3A2E5C)),
        );
    }
  }
}

class _Home extends StatelessWidget {
  final UiMode mode;
  final List<Habit> habits;
  final VoidCallback onCycle;
  final void Function(int, int) onToggleDay;
  const _Home({required this.mode, required this.habits, required this.onCycle, required this.onToggleDay});

  static const _labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final isMin = mode == UiMode.minimal;
    final isGlass = mode == UiMode.glass;
    final total = habits.fold(0, (a, h) => a + h.doneCount);
    final possible = habits.length * 7;
    final overall = possible == 0 ? 0.0 : total / possible;

    final String title = isMin ? 'Minimal' : isGlass ? 'Glass' : 'Clay';

    final body = CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          backgroundColor: isMin ? const Color(0xFFFAFAFA) : isGlass ? Colors.transparent : const Color(0xFFF3EEFF),
          title: Text('Habits', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 26)),
          actions: [
            GestureDetector(
              key: const Key('themeToggle'),
              onTap: onCycle,
              child: Container(
                margin: const EdgeInsets.only(right: 14),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: _accent(),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_icon(), size: 18, color: _onAccent()),
                    const SizedBox(width: 6),
                    Text(title, style: TextStyle(color: _onAccent(), fontWeight: FontWeight.w700, fontSize: 13)),
                  ],
                ),
              ),
            ),
          ],
        ),
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(20), child: _SummaryCard(mode: mode, overall: overall, total: total, possible: possible))),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) => _HabitCard(mode: mode, habit: habits[i], onToggleDay: (d) => onToggleDay(i, d)),
            childCount: habits.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );

    if (isMin) return Scaffold(body: body);
    if (isGlass) {
      return Scaffold(
        body: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF1B1340), Color(0xFF0B0B12), Color(0xFF10243A)]),
              ),
            ),
            Positioned(top: -60, left: -40, child: Container(width: 220, height: 220, decoration: BoxDecoration(color: const Color(0x33E3C766), borderRadius: BorderRadius.circular(120)))),
            Positioned(bottom: 40, right: -50, child: Container(width: 260, height: 260, decoration: BoxDecoration(color: const Color(0x224F7CFF), borderRadius: BorderRadius.circular(140)))),
            body,
          ],
        ),
      );
    }
    // Clay: soft pastel background, no harsh gradient
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF6F1FF), Color(0xFFECE3FF)]),
        ),
        child: body,
      ),
    );
  }

  Color _accent() {
    switch (mode) {
      case UiMode.minimal: return const Color(0xFF10B981);
      case UiMode.glass: return const Color(0xFFE3C766);
      case UiMode.clay: return const Color(0xFF7C5CFF);
    }
  }
  Color _onAccent() => Colors.white;
  IconData _icon() {
    switch (mode) {
      case UiMode.minimal: return Icons.check_box_outline_blank_rounded;
      case UiMode.glass: return Icons.blur_on_rounded;
      case UiMode.clay: return Icons.cookie_rounded;
    }
  }
}

Widget _surface({required UiMode mode, required Widget child}) {
  if (mode == UiMode.minimal) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0x141A1A1A))),
      child: child,
    );
  }
  if (mode == UiMode.glass) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(color: const Color(0x26FFFFFF), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0x4DFFFFFF))),
        child: Stack(
          children: [
            Positioned.fill(child: ClipRRect(borderRadius: BorderRadius.circular(20), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16), child: const SizedBox.expand()))),
            child,
          ],
        ),
      ),
    );
  }
  // Claymorphism: puffy 3D pastel, big radius, dual soft shadow (outer dark + outer light),
  // plus a subtle top highlight border to fake the inner sheen.
  return Container(
    decoration: BoxDecoration(
      color: const Color(0xFFF0E9FF),
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: const Color(0xFFFFFFFF), width: 1.5),
      boxShadow: const [
        BoxShadow(color: Color(0x5544377A), offset: Offset(10, 10), blurRadius: 22, spreadRadius: 1),
        BoxShadow(color: Color(0xFFFFFFFF), offset: Offset(-10, -10), blurRadius: 22, spreadRadius: 1),
      ],
    ),
    child: child,
  );
}

class _SummaryCard extends StatelessWidget {
  final UiMode mode;
  final double overall;
  final int total;
  final int possible;
  const _SummaryCard({required this.mode, required this.overall, required this.total, required this.possible});

  @override
  Widget build(BuildContext context) {
    final isMin = mode == UiMode.minimal;
    final isGlass = mode == UiMode.glass;
    final accent = isMin ? const Color(0xFF10B981) : isGlass ? const Color(0xFFE3C766) : const Color(0xFF7C5CFF);
    return _surface(
      mode: mode,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('This week', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text('$total / $possible done', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(value: overall, minHeight: 10, color: accent, backgroundColor: isMin ? const Color(0x141A1A1A) : isGlass ? const Color(0x33FFFFFF) : const Color(0x3344377A)),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  final UiMode mode;
  final Habit habit;
  final void Function(int) onToggleDay;
  const _HabitCard({required this.mode, required this.habit, required this.onToggleDay});

  @override
  Widget build(BuildContext context) {
    final isMin = mode == UiMode.minimal;
    final isGlass = mode == UiMode.glass;
    final accent = isMin ? const Color(0xFF10B981) : isGlass ? const Color(0xFFE3C766) : const Color(0xFF7C5CFF);
    final ink = isMin ? const Color(0xFF1A1A1A) : isGlass ? Colors.white : const Color(0xFF3A2E5C);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
      child: _surface(
        mode: mode,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(habit.emoji, style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(habit.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18, color: ink))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: accent.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(999)),
                    child: Text('🔥 ${habit.streak}', style: TextStyle(color: accent, fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (d) {
                  final done = habit.days[d];
                  return GestureDetector(
                    onTap: () => onToggleDay(d),
                    child: Column(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: done ? accent : (mode == UiMode.clay ? const Color(0xFFE9E0FB) : isMin ? const Color(0x0F1A1A1A) : const Color(0x1FFFFFFF)),
                            border: mode == UiMode.clay ? Border.all(color: Colors.white, width: 1.5) : null,
                            boxShadow: mode == UiMode.clay
                                ? const [BoxShadow(color: Color(0x403A2E5C), offset: Offset(4, 4), blurRadius: 8), BoxShadow(color: Color(0xFFFFFFFF), offset: Offset(-4, -4), blurRadius: 8)]
                                : null,
                          ),
                          child: done ? const Icon(Icons.check, size: 18, color: Colors.white) : null,
                        ),
                        const SizedBox(height: 4),
                        Text(_Home._labels[d], style: TextStyle(fontSize: 11, color: isMin ? const Color(0x801A1A1A) : isGlass ? const Color(0x80FFFFFF) : const Color(0x803A2E5C))),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
