import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class SupportButton extends StatelessWidget {
  const SupportButton({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return FilledButton.tonalIcon(
      style: FilledButton.styleFrom(
        // overlayColor: Colors.red,

        // foregroundColor: Colors.red,
        backgroundColor: theme.colorScheme.primaryContainer,
      ),
      onPressed: () {},
      label: Text(
        'Support',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.primary,
        ),
      ),
      icon: Icon(
        PhosphorIcons.handHeart(PhosphorIconsStyle.bold),
        color: theme.colorScheme.primary,
      ),
    );
  }
}
