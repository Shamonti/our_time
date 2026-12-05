import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../data/session_repository.dart';
import '../models/session.dart';
import '../services/report_builder.dart';
import '../services/timer_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/outlined_card.dart';
import '../widgets/pill_button.dart';
import 'session_form_screen.dart';

/// Past this, Stop asks when you actually ended (forgotten-timer guard).
const _askEndAfter = Duration(hours: 6);

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _snack(BuildContext context, String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _stop(BuildContext context) async {
    final timer = context.read<TimerController>();
    final repo = context.read<SessionRepository>();
    final start = timer.startedAt!;
    var end = DateTime.now();
    if (timer.elapsed > _askEndAfter) {
      final picked = await pickDateTime(context, end, help: 'Ended at?');
      if (picked == null || !context.mounted) return;
      if (!picked.isAfter(start) || picked.isAfter(DateTime.now())) {
        _snack(context, 'End must be between the start time and now.');
        return;
      }
      end = picked;
    }
    if (!end.isAfter(start)) return timer.clear();

    final s = Session(start: start, end: end, source: 'timer');
    final clash = await repo.save(s);
    if (!context.mounted) return;
    if (clash == null) {
      await timer.clear();
      if (context.mounted) _snack(context, 'Saved ${formatDuration(s.duration)} together');
      return;
    }
    // Keep the timer running until the user saves a non-overlapping version.
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => SessionFormScreen(session: s, warning: 'Overlaps ${formatRange(clash)}. Adjust the times to save.'),
      ),
    );
    if (saved == true) await timer.clear();
  }

  Future<void> _editStart(BuildContext context) async {
    final timer = context.read<TimerController>();
    final picked = await pickDateTime(context, timer.startedAt!, help: 'Started at?');
    if (picked == null || !context.mounted) return;
    if (picked.isAfter(DateTime.now())) {
      _snack(context, "Start can't be in the future.");
    } else {
      await timer.start(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final running = context.select<TimerController, bool>((t) => t.running);
    final startedAt = context.select<TimerController, DateTime?>((t) => t.startedAt);
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hi, $kMyName', style: text.headlineMedium),
                  Text('Your time together', style: text.bodyLarge?.copyWith(color: kSubtle)),
                ],
              ),
            ),
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: kAccent,
                shape: BoxShape.circle,
                border: Border.all(color: kInk, width: kBorder),
              ),
              child: Text(kMyName[0].toUpperCase(), style: text.titleLarge?.copyWith(color: Colors.white)),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: kWash, borderRadius: BorderRadius.circular(38)),
          child: OutlinedCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(running ? 'Together for' : 'Ready when you are', style: text.titleMedium)),
                    _StatusPill(running: running),
                  ],
                ),
                const SizedBox(height: 8),
                const _Elapsed(),
                if (running)
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: kSubtle, padding: EdgeInsets.zero),
                    onPressed: () => _editStart(context),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text('Started ${DateFormat('EEE HH:mm').format(startedAt!)} · change'),
                  ),
                const SizedBox(height: 16),
                const _WeekPods(),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        PillButton(
          big: true,
          label: running ? 'Stop' : 'Start Together',
          icon: running ? Icons.stop_rounded : Icons.favorite_rounded,
          color: running ? Colors.white : kAccent,
          onPressed: () => running ? _stop(context) : context.read<TimerController>().start(),
        ),
      ],
    );
  }
}

class _Elapsed extends StatelessWidget {
  const _Elapsed();

  @override
  Widget build(BuildContext context) {
    final d = context.watch<TimerController>().elapsed;
    String two(int n) => n.toString().padLeft(2, '0');
    return Text(
      '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}',
      style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w800, color: kInk, fontFeatures: [FontFeature.tabularFigures()]),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.running});

  final bool running;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: ShapeDecoration(
        color: running ? kTogether : kMuted,
        shape: const StadiumBorder(side: BorderSide(color: kInk, width: 2)),
      ),
      child: Text(
        running ? 'Together' : 'Apart',
        style: TextStyle(fontWeight: FontWeight.w800, color: running ? Colors.white : kInk),
      ),
    );
  }
}

/// Saved sessions this week. Const so the 1s timer tick never refetches it.
class _WeekPods extends StatelessWidget {
  const _WeekPods();

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<SessionRepository>();
    final ws = weekStartOf(DateTime.now());
    return FutureBuilder(
      future: repo.inWindow(ws, addDays(ws, 7)),
      builder: (context, snap) {
        final r = buildWeek(ws, snap.data ?? const []);
        return Row(
          children: [
            Expanded(child: _Pod(label: 'This week', value: formatDuration(r.total))),
            const SizedBox(width: 10),
            Expanded(child: _Pod(label: 'Sessions', value: '${r.sessionCount}')),
          ],
        );
      },
    );
  }
}

class _Pod extends StatelessWidget {
  const _Pod({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWash,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kInk, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: kSubtle)),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}
