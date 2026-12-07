import 'package:flutter/material.dart';

class CalcButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color? background;
  final Color? foreground;
  final double fontSize;
  const CalcButton({
    super.key,
    required this.label,
    required this.onTap,
    this.background,
    this.foreground,
    this.fontSize = 22,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: background ?? theme.colorScheme.surfaceContainerHighest,
            foregroundColor: foreground ?? theme.colorScheme.onSurface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(vertical: 16),
            elevation: 0,
          ),
          child: Text(label, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500)),
        ),
      ),
    );
  }
}

class CalcRow extends StatelessWidget {
  final List<Widget> children;
  const CalcRow({super.key, required this.children});
  @override
  Widget build(BuildContext context) {
    return Row(children: children);
  }
}

class DisplayPanel extends StatelessWidget {
  final String expression;
  final String display;
  const DisplayPanel({super.key, required this.expression, required this.display});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            expression,
            style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            display,
            style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
