
import 'package:flutter/material.dart';

import 'package:powergym_mobile/core/theme/app_colors.dart';
import 'package:powergym_mobile/core/formatters/date_time_formatter.dart';
import 'package:powergym_mobile/widgets/app_list_card.dart';
import 'package:powergym_mobile/features/members/data/models/member_models.dart';

class MemberCard extends StatelessWidget {
  const MemberCard({
    required this.member,
    required this.onTap,
    super.key,
  });

  final MemberModel member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppListCard(
      onTap: onTap,
      leading: const Icon(
        Icons.person_outline,
        color: AppColors.primary,
      ),
      title: Text(
        member.name,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: Text(
        member.code,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      content: Text(
        formatMobileDate(member.registrationDate),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

