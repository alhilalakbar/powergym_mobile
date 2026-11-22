import 'package:flutter/material.dart';

class AppListCard extends StatelessWidget {
  const AppListCard({
    required this.title,
    required this.onTap,
    super.key,
    this.leading,
    this.subtitle,
    this.content,
    this.trailing,
  });

  final Widget title;
  final Widget? leading;
  final Widget? subtitle;
  final Widget? content;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: leading,
        title: title,
        subtitle: subtitle == null && content == null
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (subtitle != null) subtitle!,
                  if (content != null) ...[
                    if (subtitle != null)
                      const SizedBox(height: 10),
                    content!,
                  ],
                ],
              ),
        trailing: trailing,
        isThreeLine: false,
      ),
    );
  }
}
