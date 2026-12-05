/// A finished block of time together. Times are local in memory and stored as
/// epoch ms (timezone-free) in the DB.
class Session {
  const Session({
    this.id,
    required this.start,
    required this.end,
    this.note,
    this.source = 'manual',
  });

  final int? id;
  final DateTime start;
  final DateTime end;
  final String? note;
  final String source; // 'timer' | 'manual'

  Duration get duration => end.difference(start);

  Map<String, Object?> toMap() => {
        'id': id,
        'started_at': start.millisecondsSinceEpoch,
        'ended_at': end.millisecondsSinceEpoch,
        'note': note,
        'source': source,
      };

  factory Session.fromMap(Map<String, Object?> m) => Session(
        id: m['id'] as int,
        start: DateTime.fromMillisecondsSinceEpoch(m['started_at'] as int),
        end: DateTime.fromMillisecondsSinceEpoch(m['ended_at'] as int),
        note: m['note'] as String?,
        source: m['source'] as String,
      );
}
