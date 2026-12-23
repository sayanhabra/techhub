import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_durations.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Primary filled CTA button with subtle press feedback and loading state.
class TechHubPrimaryButton extends StatefulWidget {
  const TechHubPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.svgIcon,
    this.isLoading = false,
    this.isExpanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? svgIcon;
  final bool isLoading;
  final bool isExpanded;

  @override
  State<TechHubPrimaryButton> createState() => _TechHubPrimaryButtonState();
}

class _TechHubPrimaryButtonState extends State<TechHubPrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null && !widget.isLoading;
    final hasLeadingIcon = widget.svgIcon != null || widget.icon != null;
    final child = widget.isLoading
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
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
        : hasLeadingIcon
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
        : Text(widget.label, maxLines: 1, overflow: TextOverflow.ellipsis);

    final button = FilledButton(
      onPressed: isEnabled ? widget.onPressed : null,
      child: child,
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
