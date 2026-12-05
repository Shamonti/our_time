import 'package:flutter_test/flutter_test.dart';
import 'package:our_time/data/session_repository.dart';
import 'package:our_time/models/session.dart';
import 'package:our_time/services/report_builder.dart';

Session s(DateTime a, DateTime b, {int? id}) => Session(id: id, start: a, end: b);

void main() {
  // Mon 30 Nov 2026 .. Sun 6 Dec 2026
  final mon = DateTime(2026, 11, 30);

  group('weekStartOf', () {
    test('any day maps to its Monday 00:00', () {
      expect(weekStartOf(DateTime(2026, 12, 5, 21, 30)), mon); // Sat
      expect(weekStartOf(DateTime(2026, 12, 6, 23, 59)), mon); // Sun
      expect(weekStartOf(mon), mon);
    });
  });

  group('buildWeek clipping', () {
    test('session across midnight splits between days', () {
      final r = buildWeek(mon, [s(DateTime(2026, 12, 1, 23), DateTime(2026, 12, 2, 1, 30))]);
      expect(r.days[1], const Duration(hours: 1)); // Tue
      expect(r.days[2], const Duration(hours: 1, minutes: 30)); // Wed
      expect(r.total, const Duration(hours: 2, minutes: 30));
      expect(r.sessionCount, 1);
    });

    test('Sun→Mon session counts only its part in each week', () {
      final cross = s(DateTime(2026, 12, 6, 23), DateTime(2026, 12, 7, 1));
      expect(buildWeek(mon, [cross]).total, const Duration(hours: 1));
      expect(buildWeek(addDays(mon, 7), [cross]).total, const Duration(hours: 1));
    });

    test('sessions outside the week are ignored', () {
      final r = buildWeek(mon, [s(DateTime(2026, 11, 29, 10), DateTime(2026, 11, 29, 12))]);
      expect(r.total, Duration.zero);
      expect(r.sessionCount, 0);
    });
  });

  group('reportText', () {
    test('current week: bars Mon..today, comparison, best day', () {
      final r = buildWeek(mon, [
        s(DateTime(2026, 11, 30, 18), DateTime(2026, 11, 30, 20, 10)),
        s(DateTime(2026, 12, 4, 19), DateTime(2026, 12, 4, 20, 20)),
      ]);
      final text = reportText(r, DateTime(2026, 12, 4, 21), lastWeek: const Duration(hours: 2));
      expect(text, '''
💛 *Our Time* · 30 Nov – 6 Dec

*3h 30m together* so far this week
↗️ 1h 30m more than last week

```
Mon ██████████  2h 10m
Tue ░░░░░░░░░░  —
Wed ░░░░░░░░░░  —
Thu ░░░░░░░░░░  —
Fri ██████░░░░  1h 20m ← today
```

🏆 Best day: Monday (2h 10m)
💕 2 sessions together''');
    });

    test('past empty week lists all 7 days, no today marker, no best day', () {
      final text = reportText(buildWeek(mon, const []), DateTime(2026, 12, 20));
      expect(text.split('\n').where((l) => l.endsWith('  —')).length, 7);
      expect(text, contains('_Nothing logged this week_'));
      expect(text, isNot(contains('today')));
      expect(text, isNot(contains('Best day')));
    });

    test('less than last week, no comparison when last week was empty', () {
      final r = buildWeek(mon, [s(DateTime(2026, 11, 30, 18), DateTime(2026, 11, 30, 19))]);
      expect(reportText(r, DateTime(2026, 12, 20), lastWeek: const Duration(hours: 3)), contains('↘️ 2h less than last week'));
      expect(reportText(r, DateTime(2026, 12, 20), lastWeek: Duration.zero), isNot(contains('last week')));
    });
  });

  group('firstOverlap', () {
    final existing = s(DateTime(2026, 12, 1, 18), DateTime(2026, 12, 1, 20), id: 1);

    test('adjacent sessions are allowed', () {
      expect(firstOverlap(s(DateTime(2026, 12, 1, 20), DateTime(2026, 12, 1, 21)), [existing]), isNull);
      expect(firstOverlap(s(DateTime(2026, 12, 1, 17), DateTime(2026, 12, 1, 18)), [existing]), isNull);
    });

    test('partial and containing overlaps are blocked', () {
      expect(firstOverlap(s(DateTime(2026, 12, 1, 19), DateTime(2026, 12, 1, 21)), [existing]), existing);
      expect(firstOverlap(s(DateTime(2026, 12, 1, 17), DateTime(2026, 12, 1, 22)), [existing]), existing);
      expect(firstOverlap(s(DateTime(2026, 12, 1, 18, 30), DateTime(2026, 12, 1, 19)), [existing]), existing);
    });

    test('editing a session does not clash with itself', () {
      expect(firstOverlap(s(DateTime(2026, 12, 1, 18, 30), DateTime(2026, 12, 1, 20), id: 1), [existing]), isNull);
    });
  });
}
