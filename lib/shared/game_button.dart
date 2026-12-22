import 'package:azurium_ui/azurium_ui.dart' as ui;
import 'package:flutter/material.dart';

class GameButton extends StatelessWidget {
  final String title;
  final String? description;
  final VoidCallback onTap, click;
  final Widget child;
  const GameButton(
      {super.key,
      required this.title,
      this.description,
      required this.onTap,
      required this.click,
      required this.child});
  @override
  Widget build(BuildContext context) => ui.Press(
      label: description ?? title,
      actionId: title,
      click: click,
      action: onTap,
      child: child);
}
