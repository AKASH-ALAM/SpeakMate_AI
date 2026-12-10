import 'package:flutter/material.dart';
import 'package:speakmate_ai/app/theme/app_spacing.dart';

class SmPrimaryButton extends StatelessWidget {
  const SmPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final isEnabled = !isLoading && onPressed != null;

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: semanticLabel ?? (isLoading ? '$label, loading' : label),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: expand ? double.infinity : AppSpacing.minTouchTarget,
          minHeight: AppSpacing.minTouchTarget,
        ),
        child: FilledButton(
          onPressed: isEnabled ? onPressed : null,
          child: _SmButtonContent(
            label: label,
            icon: icon,
            isLoading: isLoading,
            spinnerColor: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
      ),
    );
  }
}

class SmSecondaryButton extends StatelessWidget {
  const SmSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final isEnabled = !isLoading && onPressed != null;

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: semanticLabel ?? (isLoading ? '$label, loading' : label),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: expand ? double.infinity : AppSpacing.minTouchTarget,
          minHeight: AppSpacing.minTouchTarget,
        ),
        child: OutlinedButton(
          onPressed: isEnabled ? onPressed : null,
          child: _SmButtonContent(
            label: label,
            icon: icon,
            isLoading: isLoading,
            spinnerColor: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

class _SmButtonContent extends StatelessWidget {
  const _SmButtonContent({
    required this.label,
    required this.icon,
    required this.isLoading,
    required this.spinnerColor,
  });

  final String label;
  final IconData? icon;
  final bool isLoading;
  final Color spinnerColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: spinnerColor,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ] else if (icon != null) ...[
          ExcludeSemantics(child: Icon(icon, size: 20)),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
  }
}
