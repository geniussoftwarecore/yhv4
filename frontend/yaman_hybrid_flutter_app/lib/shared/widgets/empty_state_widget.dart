import 'package:flutter/material.dart';

class EmptyStateWidget extends StatelessWidget {
  final String title;
  final String? description;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onRetry;
  final VoidCallback? onActionPressed;
  final String? retryButtonLabel;
  final String? actionText;
  final Color? iconColor;

  const EmptyStateWidget({
    // ignore: use_super_parameters
    super.key,
    required this.title,
    this.description,
    this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.onRetry,
    this.onActionPressed,
    this.retryButtonLabel,
    this.actionText,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: iconColor ?? Colors.grey.shade400),
            const SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            if (description != null || subtitle != null) ...[
              const SizedBox(height: 12),
              Text(
                description ?? subtitle ?? '',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
            ],
            if (onRetry != null || onActionPressed != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onActionPressed ?? onRetry,
                child: Text(actionText ?? retryButtonLabel ?? 'حاول مرة أخرى'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
