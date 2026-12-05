import 'package:flutter/material.dart' show DateUtils;
import 'package:intl/intl.dart';

import '../models/session.dart';

/// Local Monday 00:00 of the week containing [d]. Uses the date constructor
/// (not Duration math) so DST shifts can't move midnight.
DateTime weekStartOf(DateTime d) => DateTime(d.year, d.month, d.day - (d.weekday - 1));

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Part of [s] that falls inside [from, to).
Duration clipped(Session s, DateTime from, DateTime to) {
  final a = s.start.isAfter(from) ? s.start : from;
  final b = s.end.isBefore(to) ? s.end : to;
  return b.isAfter(a) ? b.difference(a) : Duration.zero;
}

class WeekReport {
  WeekReport(this.start, this.days, this.sessionCount);

  final DateTime start; // local Monday 00:00
  final List<Duration> days; // Mon..Sun, each clipped to its local day
  final int sessionCount;

  Duration get total => days.fold(Duration.zero, (a, b) => a + b);
}

WeekReport buildWeek(DateTime weekStart, Iterable<Session> sessions) {
  final list = sessions.toList();
  final days = [
    for (var i = 0; i < 7; i++)
      list.fold(Duration.zero, (sum, s) => sum + clipped(s, addDays(weekStart, i), addDays(weekStart, i + 1))),
  ];
  final count = list.where((s) => clipped(s, weekStart, addDays(weekStart, 7)) > Duration.zero).length;
  return WeekReport(weekStart, days, count);
}

/// "Mon 1 Dec, 18:20 – 20:30", or with both dates if it crosses midnight.
String formatRange(Session s) {
  final day = DateFormat('EEE d MMM'), time = DateFormat('HH:mm');
  final sameDay = DateUtils.isSameDay(s.start, s.end);
  return sameDay
      ? '${day.format(s.start)}, ${time.format(s.start)} – ${time.format(s.end)}'
      : '${day.format(s.start)} ${time.format(s.start)} – ${day.format(s.end)} ${time.format(s.end)}';
}

String formatDuration(Duration d) {
  final h = d.inHours, m = d.inMinutes % 60;
  return h == 0 ? '${m}m' : (m == 0 ? '${h}h' : '${h}h ${m}m');
}

/// WhatsApp-ready text. Lists Mon..today for the current week, all days for past weeks.
String reportText(WeekReport r, DateTime now, {Duration? lastWeek}) {
  final isCurrent = weekStartOf(now) == r.start;
  final lastDay = isCurrent ? now.weekday - 1 : (now.isBefore(r.start) ? -1 : 6);
  final d = DateFormat('d MMM');
  final shown = r.days.take(lastDay + 1).toList();
  final maxMs = shown.fold(0, (m, x) => x.inMilliseconds > m ? x.inMilliseconds : m);
  final best = maxMs == 0 ? -1 : shown.indexWhere((x) => x.inMilliseconds == maxMs);

  String compare() {
    final diff = r.total - lastWeek!;
    if (diff == Duration.zero) return '➡️ Same as last week';
    return diff.isNegative
        ? '↘️ ${formatDuration(-diff)} less than last week'
        : '↗️ ${formatDuration(diff)} more than last week';
  }

  // WhatsApp markup: *bold*, _italic_, ``` monospace (keeps the bars aligned).
  final lines = [
    '💛 *Our Time* · ${d.format(r.start)} – ${d.format(addDays(r.start, 6))}',
    '',
    r.total == Duration.zero
        ? '_Nothing logged ${isCurrent ? 'yet ' : ''}this week_'
        : '*${formatDuration(r.total)} together*${isCurrent ? ' so far this week' : ''}',
    if (lastWeek != null && lastWeek > Duration.zero) compare(),
    if (shown.isNotEmpty) ...[
      '',
      '```',
      for (var i = 0; i < shown.length; i++)
        '${DateFormat('EEE').format(addDays(r.start, i))} '
            '${_bar(shown[i], maxMs)}  '
            '${shown[i] == Duration.zero ? '—' : formatDuration(shown[i])}'
            '${isCurrent && i == lastDay ? ' ← today' : ''}',
      '```',
    ],
    if (best >= 0) ...[
      '',
      '🏆 Best day: ${DateFormat('EEEE').format(addDays(r.start, best))} (${formatDuration(shown[best])})',
      '💕 ${r.sessionCount} session${r.sessionCount == 1 ? '' : 's'} together',
    ],
  ];
  return lines.join('\n');
}

/// 10-cell text bar scaled to [maxMs]; any non-zero day gets at least one cell.
String _bar(Duration x, int maxMs) {
  const width = 10;
  final filled = maxMs == 0 || x == Duration.zero
      ? 0
      : (x.inMilliseconds * width / maxMs).round().clamp(1, width);
  return '█' * filled + '░' * (width - filled);
}
