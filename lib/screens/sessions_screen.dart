import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/session_repository.dart';
import '../models/session.dart';
import '../services/report_builder.dart';
import '../theme/app_theme.dart';
import '../widgets/outlined_card.dart';
import '../widgets/pill_button.dart';
import 'session_form_screen.dart';

class SessionsScreen extends StatelessWidget {
  const SessionsScreen({super.key});

  void _open(BuildContext context, [Session? s]) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => SessionFormScreen(session: s)));

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<SessionRepository>();
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Row(
            children: [
              Expanded(child: Text('Sessions', style: text.headlineMedium)),
              PillButton(label: 'Add', icon: Icons.add, onPressed: () => _open(context)),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder(
            future: repo.all(),
            builder: (context, snap) {
              final list = snap.data ?? const <Session>[];
              if (snap.hasData && list.isEmpty) {
                return Center(child: Text('No sessions yet.\nStart the timer or add one.', textAlign: TextAlign.center, style: text.titleMedium));
              }
              return ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final s = list[i];
                  return OutlinedCard(
                    radius: 22,
                    padding: const EdgeInsets.all(16),
                    onTap: () => _open(context, s),
                    child: Row(
                      children: [
                        Icon(s.source == 'timer' ? Icons.timer_outlined : Icons.edit_note, color: kSubtle),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(formatRange(s), style: text.titleMedium),
                              if (s.note != null) Text(s.note!, style: text.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(formatDuration(s.duration), style: text.titleLarge),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
