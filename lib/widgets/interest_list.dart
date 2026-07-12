import 'package:flutter/material.dart';

import '../content/interests.dart';
import '../theme/app_design.dart';
import '../theme/text_styles.dart';

class InterestList extends StatelessWidget {
  final List<String> interestIds;
  final int? maxItems;
  final String emptyText;
  final WrapAlignment alignment;
  final bool scrollHorizontally;

  const InterestList({
    super.key,
    required this.interestIds,
    this.maxItems,
    this.emptyText = 'no interests selected',
    this.alignment = WrapAlignment.start,
    this.scrollHorizontally = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final interests = interestIds
        .map(interestById)
        .whereType<InterestOption>()
        .toList();

    if (interests.isEmpty) {
      return Center(
        child: Text(
          emptyText,
          textAlign: TextAlign.center,
          style: text.appBody.copyWith(
            color: colors.onSurface.withValues(alpha: 0.68),
          ),
        ),
      );
    }

    final visibleInterests = maxItems == null
        ? interests
        : interests.take(maxItems!).toList();

    Widget chipFor(InterestOption interest) {
      return Chip(
        visualDensity: VisualDensity.compact,
        backgroundColor: colors.surface,
        side: BorderSide(color: colors.onSurface.withValues(alpha: 0.16)),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.small),
        avatar: Text(interest.emoji),
        label: Text(interest.id, style: text.appBody),
      );
    }

    if (!scrollHorizontally) {
      return Wrap(
        alignment: alignment,
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: visibleInterests.map(chipFor).toList(),
      );
    }

    return SizedBox(
      height: 58,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        physics: const BouncingScrollPhysics(),
        itemCount: visibleInterests.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (_, index) {
          return Align(
            alignment: Alignment.centerLeft,
            child: chipFor(visibleInterests[index]),
          );
        },
      ),
    );
  }
}
