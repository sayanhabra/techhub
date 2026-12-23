import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_durations.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Secondary outlined action button with accessible touch target and subtle press feedback.
class TechHubSecondaryButton extends StatefulWidget {
  const TechHubSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.svgIcon,
    this.isExpanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? svgIcon;
  final bool isExpanded;

  @override
  State<TechHubSecondaryButton> createState() => _TechHubSecondaryButtonState();
}

class _TechHubSecondaryButtonState extends State<TechHubSecondaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null;
    final hasLeadingIcon = widget.svgIcon != null || widget.icon != null;
    final button = OutlinedButton(
      onPressed: widget.onPressed,
      child: hasLeadingIcon
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.svgIcon != null)
                  TechHubIcon(widget.svgIcon!, size: 18)
                else
                  Icon(widget.icon, size: 18),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            )
          : Text(widget.label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );

    return AnimatedScale(
      scale: _pressed && isEnabled ? 0.98 : 1.0,
      duration: AppDurations.resolve(context, AppDurations.fast),
      curve: Curves.easeOut,
      child: Listener(
        onPointerDown: (_) {
          if (isEnabled) setState(() => _pressed = true);
        },
        onPointerUp: (_) {
          if (_pressed) setState(() => _pressed = false);
        },
        onPointerCancel: (_) {
          if (_pressed) setState(() => _pressed = false);
        },
        child: widget.isExpanded
            ? SizedBox(width: double.infinity, child: button)
            : button,
      ),
    );
  }
}
