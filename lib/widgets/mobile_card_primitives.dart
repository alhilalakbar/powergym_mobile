import 'package:flutter/material.dart';

import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/core/theme/app_spacing.dart';
import 'package:powergym_mobile/widgets/app_card.dart';
import 'package:powergym_mobile/widgets/status_badge.dart';

class MobileCardHeader extends StatelessWidget {
  const MobileCardHeader({
    required this.title,
    super.key,
    this.leading,
    this.status,
    this.statusColor,
    this.action,
    this.titleStyle,
  });

  final String title;
  final Widget? leading;
  final String? status;
  final Color? statusColor;
  final Widget? action;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (leading case final widget?) ...[
        widget,
        const SizedBox(width: AppSpacing.xs),
      ],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: titleStyle ?? Theme.of(context).textTheme.titleMedium,
              softWrap: true,
            ),
            if (status != null || action != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  if (status != null)
                    statusColor == null
                        ? StatusBadge.semantic(label: status!)
                        : StatusBadge(label: status!, color: statusColor!),
                  if (action != null) action!,
                ],
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

class MobileMetaRow extends StatelessWidget {
  const MobileMetaRow({
    required this.label,
    required this.value,
    super.key,
    this.icon,
  });

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.xs),
        ],
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(value, textAlign: TextAlign.end),
      ],
    ),
  );
}

class MobileMetricPair extends StatelessWidget {
  const MobileMetricPair({
    required this.label,
    required this.value,
    super.key,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelSmall),
      const SizedBox(height: AppSpacing.xxs),
      Text(
        value,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontWeight: FontWeight.w700, color: valueColor),
      ),
    ],
  );
}

class MobileDetailField extends StatelessWidget {
  const MobileDetailField({
    required this.label,
    required this.value,
    super.key,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: AppSpacing.xxs),
        Text(value, softWrap: true),
      ],
    ),
  );
}

class MobileDetailSection extends StatelessWidget {
  const MobileDetailSection({
    required this.title,
    required this.child,
    super.key,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    ),
  );
}

class MobileActionRow extends StatelessWidget {
  const MobileActionRow({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: children,
  );
}
