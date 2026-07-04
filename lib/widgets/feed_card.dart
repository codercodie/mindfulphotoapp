import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/post.dart';
import '../models/reaction.dart';
import '../state/app_settings_store.dart';
import '../state/post_store.dart';
import '../state/profile_store.dart';
import '../state/user_directory.dart';
import '../theme/app_design.dart';
import '../theme/text_styles.dart';
import 'post_image.dart';
import 'post_options_button.dart';
import 'profile_avatar.dart';
import 'reaction_chip.dart';

class FeedCard extends ConsumerWidget {
  final Post post;
  final VoidCallback? onAuthorTap;

  const FeedCard({super.key, required this.post, this.onAuthorTap});

  void _showReactionLimitBar(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);

    messenger.clearSnackBars();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('you can select up to five reactions.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _showReactionPicker(BuildContext context, WidgetRef ref) async {
    final selectedReactions = Set<Reaction>.from(post.currentUserReactions);

    bool isLimitDialogOpen = false;

    void saveSelections() {
      ref
          .read(postStoreProvider.notifier)
          .setUserReactions(post.id, Set<Reaction>.from(selectedReactions));
    }

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final text = Theme.of(context).textTheme;
            final colors = Theme.of(context).colorScheme;

            return SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.9,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenHorizontal,
                        AppSpacing.xs,
                        AppSpacing.screenHorizontal,
                        AppSpacing.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'choose reactions',
                                  style: text.sectionTitle,
                                ),
                              ),
                              Text(
                                '${selectedReactions.length}/5',
                                style: text.label.copyWith(
                                  color: colors.onSurface.withValues(
                                    alpha: 0.68,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'select up to five reactions.',
                            style: text.meta.copyWith(
                              color: colors.onSurface.withValues(alpha: 0.68),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Wrap(
                            alignment: WrapAlignment.center,
                            runAlignment: WrapAlignment.center,
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: Reaction.values.map((reaction) {
                              final isSelected = selectedReactions.contains(
                                reaction,
                              );

                              return InkWell(
                                onTap: () async {
                                  if (isSelected) {
                                    setSheetState(() {
                                      selectedReactions.remove(reaction);
                                    });
                                    saveSelections();
                                    return;
                                  }

                                  if (selectedReactions.length >= 5) {
                                    if (isLimitDialogOpen) {
                                      return;
                                    }

                                    isLimitDialogOpen = true;

                                    await showDialog<void>(
                                      context: sheetContext,
                                      builder: (dialogContext) {
                                        return AlertDialog(
                                          title: const Text('reaction limit'),
                                          content: const Text(
                                            'you can select up to five reactions. '
                                            'remove one before choosing another.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.of(
                                                  dialogContext,
                                                ).pop();
                                              },
                                              child: const Text('got it'),
                                            ),
                                          ],
                                        );
                                      },
                                    );

                                    isLimitDialogOpen = false;
                                    return;
                                  }

                                  setSheetState(() {
                                    selectedReactions.add(reaction);
                                  });
                                  saveSelections();
                                },
                                borderRadius: AppRadius.medium,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  width: 92,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xs,
                                    vertical: AppSpacing.sm,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? colors.primary.withValues(alpha: 0.16)
                                        : colors.surface,
                                    borderRadius: AppRadius.medium,
                                    border: Border.all(
                                      color: isSelected
                                          ? colors.primary
                                          : colors.onSurface.withValues(
                                              alpha: 0.12,
                                            ),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        reaction.emoji,
                                        style: const TextStyle(fontSize: 28),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        reaction.label,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: text.meta,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenHorizontal,
                        AppSpacing.sm,
                        AppSpacing.screenHorizontal,
                        AppSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        border: Border(
                          top: BorderSide(
                            color: colors.onSurface.withValues(alpha: 0.08),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          TextButton(
                            onPressed: selectedReactions.isEmpty
                                ? null
                                : () {
                                    setSheetState(() {
                                      selectedReactions.clear();
                                    });
                                    saveSelections();
                                  },
                            child: const Text('clear'),
                          ),
                          const Spacer(),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.of(sheetContext).pop();
                            },
                            child: const Text('done'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final showReactionCounts = ref.watch(
      appSettingsProvider.select((settings) => settings.showReactionCounts),
    );

    final author = ref.watch(userByIdProvider(post.authorId));

    final currentUser = ref.watch(profileStoreProvider);

    if (author == null) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.large),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: onAuthorTap,
              borderRadius: AppRadius.small,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.xs / 2,
                ),
                child: Row(
                  children: [
                    ProfileAvatar(
                      imagePath: author.profileImagePath,
                      radius: 22,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(author.displayName, style: text.cardTitle),
                          Text(
                            '@${author.username}',
                            style: text.meta.copyWith(
                              color: colors.onSurface.withValues(alpha: 0.68),
                            ),
                          ),
                        ],
                      ),
                    ),
                    PostOptionsButton(
                      postId: post.id,
                      authorId: author.id,
                      authorUsername: author.username,
                      isOwnPost: author.id == currentUser.id,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.08),
                borderRadius: AppRadius.medium,
              ),
              child: Text(post.prompt, style: text.appBodyStrong),
            ),
            const SizedBox(height: AppSpacing.md),
            PostImage(imagePath: post.imagePath),
            const SizedBox(height: AppSpacing.md),
            if (post.caption.trim().isNotEmpty)
              Text(post.caption, style: text.appBody),
            if (post.caption.trim().isNotEmpty)
              const SizedBox(height: AppSpacing.sm),
            Text(
              _formatDate(post.createdAt),
              style: text.meta.copyWith(
                color: colors.onSurface.withValues(alpha: 0.68),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: post.reactions.entries.map((entry) {
                      return ReactionChip(
                        reaction: entry.key,
                        count: entry.value,
                        showCount: showReactionCounts,
                        isSelected: post.currentUserReactions.contains(
                          entry.key,
                        ),
                        onTap: () {
                          final selectedReactions = Set<Reaction>.from(
                            post.currentUserReactions,
                          );

                          if (selectedReactions.contains(entry.key)) {
                            selectedReactions.remove(entry.key);
                          } else {
                            if (selectedReactions.length >= 5) {
                              _showReactionLimitBar(context);
                              return;
                            }

                            selectedReactions.add(entry.key);
                          }

                          ref
                              .read(postStoreProvider.notifier)
                              .setUserReactions(post.id, selectedReactions);
                        },
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                IconButton(
                  tooltip: post.currentUserReactions.isEmpty
                      ? 'add reactions'
                      : 'change reactions',
                  onPressed: () {
                    _showReactionPicker(context, ref);
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 42,
                    minHeight: 42,
                  ),
                  icon: Icon(
                    post.currentUserReactions.isEmpty
                        ? Icons.add_reaction_outlined
                        : Icons.add_reaction,
                    color: post.currentUserReactions.isEmpty
                        ? colors.onSurface.withValues(alpha: 0.65)
                        : colors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'jan',
      'feb',
      'mar',
      'apr',
      'may',
      'jun',
      'jul',
      'aug',
      'sep',
      'oct',
      'nov',
      'dec',
    ];

    return '${months[date.month - 1]} '
        '${date.day}, ${date.year}';
  }
}
