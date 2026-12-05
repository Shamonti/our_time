import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/session_repository.dart';
import '../models/session.dart';
import '../services/report_builder.dart';
import '../theme/app_theme.dart';
import '../widgets/outlined_card.dart';
import '../widgets/pill_button.dart';

class WeeklyReportScreen extends StatefulWidget {
  const WeeklyReportScreen({super.key});

  @override
  State<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends State<WeeklyReportScreen> {
  DateTime _week = weekStartOf(DateTime.now());
  int? _selected; // tapped bar

  void _go(int weeks) => setState(() {
        _week = addDays(_week, 7 * weeks);
        _selected = null;
      });

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<SessionRepository>();
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final isCurrent = _week == weekStartOf(now);
    final prevWeek = addDays(_week, -7);
    final day = DateFormat('d MMM');

    return FutureBuilder(
      // One query covers this week and last week (for the comparison).
      future: repo.inWindow(prevWeek, addDays(_week, 7)),
      builder: (context, snap) {
        final data = snap.data ?? const <Session>[];
        final r = buildWeek(_week, data);
        final prev = buildWeek(prevWeek, data);
        final today = isCurrent ? now.weekday - 1 : null;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                _NavButton(icon: Icons.chevron_left, tooltip: 'Previous week', onTap: () => _go(-1)),
                Expanded(
                  child: Column(
                    children: [
                      Text(isCurrent ? 'This week' : 'Week of ${day.format(_week)}', style: text.headlineMedium),
                      Text('${day.format(_week)} – ${day.format(addDays(_week, 6))}',
                          style: text.titleMedium?.copyWith(color: kBrown)),
                    ],
                  ),
                ),
                _NavButton(icon: Icons.chevron_right, tooltip: 'Next week', onTap: isCurrent ? null : () => _go(1)),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: kGoldWash, borderRadius: BorderRadius.circular(38)),
              child: OutlinedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total together', style: text.titleMedium?.copyWith(color: kBrown)),
                    Text(formatDuration(r.total), style: text.displaySmall?.copyWith(fontSize: 48, height: 1.1)),
                    const SizedBox(height: 4),
                    Text(
                      r.total == Duration.zero
                          ? (isCurrent ? 'Nothing logged yet this week' : 'Nothing logged this week')
                          : '${r.sessionCount} session${r.sessionCount == 1 ? '' : 's'} · best day ${_bestDay(r)}',
                      style: text.bodyLarge,
                    ),
                    const SizedBox(height: 14),
                    _CompareChip(delta: r.total - prev.total, hasPrev: prev.total > Duration.zero),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedCard(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
              child: _WeekBars(
                week: r,
                today: today,
                selected: _selected,
                onSelect: (i) => setState(() => _selected = _selected == i ? null : i),
              ),
            ),
            const SizedBox(height: 16),
            // Text view of the chart (screen readers, colour-blind readers, exact values).
            OutlinedCard(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Column(
                children: [
                  for (var i = 0; i < 7; i++) ...[
                    if (i > 0) const Divider(height: 1, thickness: 1, color: kGoldWash),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              DateFormat('EEEE d').format(addDays(_week, i)) + (i == today ? ' · today' : ''),
                              style: i == today ? text.titleMedium : text.bodyLarge,
                            ),
                          ),
                          Text(
                            r.days[i] == Duration.zero ? '—' : formatDuration(r.days[i]),
                            style: text.titleMedium?.copyWith(color: r.days[i] == Duration.zero ? kSage : kInk),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            PillButton(
              big: true,
              label: 'Share week',
              icon: Icons.ios_share,
              onPressed: () => SharePlus.instance.share(ShareParams(text: reportText(r, DateTime.now(), lastWeek: prev.total))),
            ),
          ],
        );
      },
    );
  }

  String _bestDay(WeekReport r) {
    var best = 0;
    for (var i = 1; i < 7; i++) {
      if (r.days[i] > r.days[best]) best = i;
    }
    return DateFormat('EEE').format(addDays(r.start, best));
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, size: 28),
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        disabledBackgroundColor: Colors.transparent,
        side: BorderSide(color: onTap == null ? kSage : kInk, width: 2),
      ),
    );
  }
}

/// Week-over-week change. Arrow + words carry the meaning, not colour.
class _CompareChip extends StatelessWidget {
  const _CompareChip({required this.delta, required this.hasPrev});

  final Duration delta;
  final bool hasPrev;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = !hasPrev
        ? (Icons.auto_awesome_outlined, 'Nothing logged the week before')
        : delta == Duration.zero
            ? (Icons.drag_handle, 'Same as last week')
            : delta.isNegative
                ? (Icons.south_east, '${formatDuration(-delta)} less than last week')
                : (Icons.north_east, '${formatDuration(delta)} more than last week');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: ShapeDecoration(
        color: kCanvas,
        shape: const StadiumBorder(side: BorderSide(color: kInk, width: 2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: kInk),
          const SizedBox(width: 6),
          Flexible(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: kInk))),
        ],
      ),
    );
  }
}

/// Mon–Sun bars in one amber, scaled to the week's best day. Tap a bar to see
/// its value; the best day is labelled by default.
class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.week, required this.today, required this.selected, required this.onSelect});

  final WeekReport week;
  final int? today;
  final int? selected;
  final ValueChanged<int> onSelect;

  static const _plotHeight = 150.0;

  @override
  Widget build(BuildContext context) {
    final maxMs = week.days.fold(0, (m, d) => d.inMilliseconds > m ? d.inMilliseconds : m);
    final best = maxMs == 0 ? null : week.days.indexWhere((d) => d.inMilliseconds == maxMs);
    final labelled = selected ?? best;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Semantics(
              button: true,
              label: '${DateFormat('EEEE').format(addDays(week.start, i))}: '
                  '${week.days[i] == Duration.zero ? 'nothing logged' : formatDuration(week.days[i])}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque, // whole column is the hit target, not just the bar
                onTap: () => onSelect(i),
                child: Column(
                  children: [
                    SizedBox(
                      height: 26,
                      child: i == labelled && week.days[i] > Duration.zero
                          ? FittedBox(
                              child: Text(formatDuration(week.days[i]),
                                  style: const TextStyle(fontWeight: FontWeight.w800, color: kInk)),
                            )
                          : null,
                    ),
                    SizedBox(
                      height: _plotHeight,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          height: week.days[i] == Duration.zero
                              ? 6
                              : (_plotHeight * week.days[i].inMilliseconds / maxMs).clamp(14.0, _plotHeight),
                          decoration: BoxDecoration(
                            color: week.days[i] == Duration.zero ? kGoldWash : kAmber,
                            border: Border.all(color: week.days[i] == Duration.zero ? kSage : kInk, width: 2),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(12), bottom: Radius.circular(4)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: i == today ? kInk : Colors.transparent, shape: BoxShape.circle),
                      child: Text(
                        DateFormat('EEEEE').format(addDays(week.start, i)),
                        style: TextStyle(fontWeight: FontWeight.w800, color: i == today ? kCanvas : kInk),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
