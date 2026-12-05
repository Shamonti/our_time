import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'sessions_screen.dart';
import 'weekly_report_screen.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _tab = 0;

  static const _tabs = [
    (Icons.home_outlined, 'Home'),
    (Icons.list_alt_outlined, 'Sessions'),
    (Icons.bar_chart_outlined, 'Report'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: const [HomeScreen(), SessionsScreen(), WeeklyReportScreen()],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: kInk, width: kBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var i = 0; i < _tabs.length; i++)
                Semantics(
                  label: _tabs[i].$2,
                  selected: i == _tab,
                  button: true,
                  child: InkResponse(
                    onTap: () => setState(() => _tab = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: i == _tab ? kInk : Colors.transparent, shape: BoxShape.circle),
                      child: Icon(_tabs[i].$1, color: i == _tab ? kCanvas : kInk, size: 26),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
