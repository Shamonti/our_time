import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Outlined pill CTA. Label turns white on dark fills (e.g. red) for contrast.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = kAccent,
    this.big = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: ThemeData.estimateBrightnessForColor(color) == Brightness.dark ? Colors.white : kInk,
      shape: const StadiumBorder(side: BorderSide(color: kInk, width: kBorder)),
      padding: EdgeInsets.symmetric(horizontal: 22, vertical: big ? 20 : 12),
      textStyle: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: big ? 18 : 15),
    );
    return icon == null
        ? FilledButton(style: style, onPressed: onPressed, child: Text(label))
        : FilledButton.icon(style: style, onPressed: onPressed, icon: Icon(icon), label: Text(label));
  }
}
