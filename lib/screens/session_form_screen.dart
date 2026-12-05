import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../data/session_repository.dart';
import '../models/session.dart';
import '../services/report_builder.dart';
import '../theme/app_theme.dart';
import '../widgets/outlined_card.dart';
import '../widgets/pill_button.dart';

/// Date picker then time picker. Null if either is cancelled.
Future<DateTime?> pickDateTime(BuildContext context, DateTime initial, {String? help}) async {
  final date = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(2020),
    lastDate: DateTime(2100),
    helpText: help,
  );
  if (date == null || !context.mounted) return null;
  final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(initial), helpText: help);
  if (time == null) return null;
  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}

/// Add (session == null or id == null) or edit a session. Pops `true` when saved or deleted.
class SessionFormScreen extends StatefulWidget {
  const SessionFormScreen({super.key, this.session, this.warning});

  final Session? session;
  final String? warning;

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  late DateTime _start;
  late DateTime _end;
  late final TextEditingController _note;
  String? _error;
  bool _busy = false;

  bool get _editing => widget.session?.id != null;

  @override
  void initState() {
    super.initState();
    final s = widget.session;
    final now = DateTime.now();
    final nowMin = DateTime(now.year, now.month, now.day, now.hour, now.minute);
    _start = s?.start ?? nowMin.subtract(const Duration(hours: 1));
    _end = s?.end ?? nowMin;
    _note = TextEditingController(text: s?.note ?? '');
    _error = widget.warning;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_end.isAfter(_start)) {
      setState(() => _error = 'End must be after start.');
      return;
    }
    setState(() => _busy = true);
    final note = _note.text.trim();
    final s = Session(
      id: widget.session?.id,
      start: _start,
      end: _end,
      note: note.isEmpty ? null : note,
      source: widget.session?.source ?? 'manual',
    );
    final clash = await context.read<SessionRepository>().save(s);
    if (!mounted) return;
    if (clash == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _busy = false;
        _error = 'Overlaps ${formatRange(clash)}. Adjust the times.';
      });
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete session?'),
        content: Text(formatRange(widget.session!)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<SessionRepository>().delete(widget.session!.id!);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final valid = _end.isAfter(_start);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kCanvas,
        title: Text(_editing ? 'Edit session' : 'Add session', style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _DateTimeTile(label: 'Start', value: _start, onTap: () async {
            final v = await pickDateTime(context, _start);
            if (v != null && mounted) setState(() => _start = v);
          }),
          const SizedBox(height: 12),
          _DateTimeTile(label: 'End', value: _end, onTap: () async {
            final v = await pickDateTime(context, _end);
            if (v != null && mounted) setState(() => _end = v);
          }),
          const SizedBox(height: 12),
          Text(
            valid ? 'Duration: ${formatDuration(_end.difference(_start))}' : 'End is before start',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            decoration: const InputDecoration(labelText: 'Note (optional)'),
            maxLines: 2,
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w700)),
          ],
          const SizedBox(height: 24),
          PillButton(label: 'Save', icon: Icons.check, big: true, onPressed: _busy ? null : _save),
          if (_editing) ...[
            const SizedBox(height: 12),
            TextButton.icon(onPressed: _busy ? null : _delete, icon: const Icon(Icons.delete_outline), label: const Text('Delete')),
          ],
        ],
      ),
    );
  }
}

class _DateTimeTile extends StatelessWidget {
  const _DateTimeTile({required this.label, required this.value, required this.onTap});

  final String label;
  final DateTime value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedCard(
      onTap: onTap,
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          Text(DateFormat('EEE d MMM  HH:mm').format(value), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(width: 8),
          const Icon(Icons.edit_calendar_outlined),
        ],
      ),
    );
  }
}
