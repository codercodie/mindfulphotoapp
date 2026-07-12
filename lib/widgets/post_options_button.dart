import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/report_reason.dart';
import '../screens/edit_post_screen.dart';
import '../state/friendship_store.dart';
import '../state/moderation_store.dart';
import '../state/post_store.dart';
import '../state/profile_store.dart';
import '../theme/text_styles.dart';

class PostOptionsButton extends ConsumerWidget {
  final String postId;
  final String authorId;
  final String authorUsername;
  final bool isOwnPost;

  const PostOptionsButton({
    super.key,
    required this.postId,
    required this.authorId,
    required this.authorUsername,
    required this.isOwnPost,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: 'Post options',
      onPressed: () {
        _showPostOptions(context, ref);
      },
      icon: const Icon(Icons.more_horiz),
    );
  }

  Future<void> _showPostOptions(BuildContext context, WidgetRef ref) async {
    final post = ref
        .read(postStoreProvider)
        .where((item) => item.id == postId)
        .firstOrNull;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final isTextMoment = post?.isTextMoment ?? false;

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isOwnPost) ...[
                  ListTile(
                    leading: Icon(
                      isTextMoment ? Icons.text_fields : Icons.edit_outlined,
                    ),
                    title: Text(
                      isTextMoment ? 'Edit text moment' : 'Edit caption',
                    ),
                    subtitle: Text(
                      isTextMoment
                          ? 'Update the words, style, or stickers.'
                          : 'Update the caption.',
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();

                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => EditPostScreen(postId: postId),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.delete_outline),
                    title: const Text('Delete moment'),
                    subtitle: const Text(
                      'Remove this moment from your profile and feed.',
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _confirmDelete(context, ref);
                    },
                  ),
                ] else ...[
                  ListTile(
                    leading: const Icon(Icons.visibility_off_outlined),
                    title: const Text('Hide this post'),
                    subtitle: const Text('Remove it from your feed.'),
                    onTap: () {
                      Navigator.of(sheetContext).pop();

                      ref
                          .read(moderationStoreProvider.notifier)
                          .hidePost(postId);

                      _showMessage(context, 'Post hidden');
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.flag_outlined),
                    title: const Text('Report this post'),
                    subtitle: const Text(
                      'Tell us about a safety or policy concern.',
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();

                      _showReportReasons(context, ref);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.block_outlined),
                    title: Text('Block @$authorUsername'),
                    subtitle: const Text('You will no longer see each other.'),
                    onTap: () {
                      Navigator.of(sheetContext).pop();

                      _confirmBlock(context, ref);
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete this moment?'),
          content: const Text(
            'This will remove the moment from your profile and feed.\nThis is permanent and cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    ref.read(postStoreProvider.notifier).deletePost(postId);

    if (context.mounted) {
      _showMessage(context, 'Moment deleted');
    }
  }

  Future<void> _showReportReasons(BuildContext context, WidgetRef ref) async {
    final reason = await showModalBottomSheet<ReportReason>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final text = Theme.of(sheetContext).textTheme;

        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.78,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Text(
                    'Why are you reporting this?',
                    style: text.quicksandHeading.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 20),
                    children: ReportReason.values.map((item) {
                      return ListTile(
                        title: Text(item.label),
                        subtitle: Text(item.description),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(sheetContext).pop(item);
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (reason == null) {
      return;
    }

    ref
        .read(moderationStoreProvider.notifier)
        .reportPost(postId: postId, reportedUserId: authorId, reason: reason);

    if (!context.mounted) {
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Report received'),
          content: const Text(
            'Thank you.\n\n'
            'We will review the post and take action if it violates our policies.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmBlock(BuildContext context, WidgetRef ref) async {
    final shouldBlock = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Block @$authorUsername?'),
          content: const Text(
            'Their posts and profile will be hidden from you.\n\n'
            'They will not be notified.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Block'),
            ),
          ],
        );
      },
    );

    if (shouldBlock != true) {
      return;
    }

    final currentUser = ref.read(profileStoreProvider);

    ref
        .read(friendshipStoreProvider.notifier)
        .removeFriend(currentUser.id, authorId);

    ref.read(moderationStoreProvider.notifier).blockUser(authorId);

    if (context.mounted) {
      _showMessage(context, '@$authorUsername blocked');
    }
  }

  void _showMessage(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);

    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}
