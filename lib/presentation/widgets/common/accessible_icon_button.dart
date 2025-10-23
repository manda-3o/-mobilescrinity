import 'package:flutter/material.dart';
import 'package:scrinite/core/config/ui_constants.dart';

/// A small helper widget that increases touch target, adds semantics and
/// keeps icon size consistent across the app.
class AccessibleIconButton extends StatelessWidget {
  final Key? keyWidget;
  final String semanticLabel;
  final Icon icon;
  final VoidCallback onPressed;
  final String? tooltip;

  const AccessibleIconButton({
    Key? key,
    this.keyWidget,
    required this.semanticLabel,
    required this.icon,
    required this.onPressed,
    this.tooltip,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: true,
      child: SizedBox(
        width: UIConstants.touchTargetSize,
        height: UIConstants.touchTargetSize,
        child: IconButton(
          key: keyWidget,
          icon: icon,
          tooltip: tooltip ?? semanticLabel,
          onPressed: onPressed,
        ),
      ),
    );
  }
}
