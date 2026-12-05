import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/session.dart';

/// Returns the first session in [others] that overlaps [s] (ignoring [s] itself).
/// Touching ranges (end == start) do not overlap.
Session? firstOverlap(Session s, Iterable<Session> others) {
  for (final o in others) {
    if (o.id != null && o.id == s.id) continue;
    if (s.start.isBefore(o.end) && s.end.isAfter(o.start)) return o;
  }
  return null;
}

/// sqflite-backed store. Notifies listeners after every write so screens refresh.
class SessionRepository extends ChangeNotifier {
  SessionRepository(this._db);

  final Database _db;

  static Future<SessionRepository> open() async {
    final db = await openDatabase(
      join(await getDatabasesPath(), 'our_time.db'),
      version: 1,
      onCreate: (db, _) => db.execute(
        'CREATE TABLE sessions('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'started_at INTEGER NOT NULL, '
        'ended_at INTEGER NOT NULL, '
        'note TEXT, '
        'source TEXT NOT NULL)',
      ),
    );
    return SessionRepository(db);
  }

  Future<List<Session>> all() async =>
      (await _db.query('sessions', orderBy: 'started_at DESC')).map(Session.fromMap).toList();

  /// Sessions that touch [from, to) at all; callers clip durations themselves.
  Future<List<Session>> inWindow(DateTime from, DateTime to) async => (await _db.query(
        'sessions',
        where: 'started_at < ? AND ended_at > ?',
        whereArgs: [to.millisecondsSinceEpoch, from.millisecondsSinceEpoch],
        orderBy: 'started_at',
      ))
          .map(Session.fromMap)
          .toList();

  /// Inserts or updates [s]. Returns the clashing session instead of saving if
  /// it overlaps one, else null.
  Future<Session?> save(Session s) async {
    if (!s.end.isAfter(s.start)) throw ArgumentError('End must be after start');
    final clash = firstOverlap(s, await inWindow(s.start, s.end));
    if (clash != null) return clash;
    final map = s.toMap()..remove('id');
    if (s.id == null) {
      await _db.insert('sessions', map);
    } else {
      await _db.update('sessions', map, where: 'id = ?', whereArgs: [s.id]);
    }
    notifyListeners();
    return null;
  }

  Future<void> delete(int id) async {
    await _db.delete('sessions', where: 'id = ?', whereArgs: [id]);
    notifyListeners();
  }
}
