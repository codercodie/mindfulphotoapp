import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/friend_request.dart';
import '../state/friendship_store.dart';
import '../state/profile_store.dart';
import '../state/user_directory.dart';
import '../theme/app_design.dart';
import '../theme/text_styles.dart';
import '../widgets/profile_avatar.dart';
import 'profile_screen.dart';

class NotificationsScreen extends ConsumerWidget {
  final String? userId;

  const NotificationsScreen({super.key, this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final currentUser = ref.watch(profileStoreProvider);
    final friendshipState = ref.watch(friendshipStoreProvider);
    final friendshipStore = ref.read(friendshipStoreProvider.notifier);

    final incomingRequests = friendshipState.requests
        .where((request) => request.toUserId == currentUser.id)
        .toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: userId != null,
        titleSpacing: AppSpacing.screenHorizontal,
        title: Text('Notifications', style: text.screenTitle),
      ),
      body: incomingRequests.isEmpty
          ? Center(
              child: Text(
                'No notifications yet',
                style: text.appBody.copyWith(
                  color: colors.onSurface.withValues(alpha: 0.68),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.md,
                AppSpacing.screenHorizontal,
                AppSpacing.screenBottom,
              ),
              itemCount: incomingRequests.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final request = incomingRequests[index];
                final requester = ref.watch(
                  userByIdProvider(request.fromUserId),
                );

                if (requester == null) {
                  return const SizedBox.shrink();
                }

                return _FriendRequestNotification(
                  request: request,
                  displayName: requester.displayName,
                  username: requester.username,
                  imagePath: requester.profileImagePath,
                  onOpenProfile: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProfileScreen(userId: requester.id),
                      ),
                    );
                  },
                  onAccept: () {
                    friendshipStore.acceptRequest(request.id);
                  },
                  onDecline: () {
                    friendshipStore.declineRequest(request.id);
                  },
                );
              },
            ),
    );
  }
}

class _FriendRequestNotification extends StatelessWidget {
  final FriendRequest request;
  final String displayName;
  final String username;
  final String imagePath;
  final VoidCallback onOpenProfile;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _FriendRequestNotification({
    required this.request,
    required this.displayName,
    required this.username,
    required this.imagePath,
    required this.onOpenProfile,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              borderRadius: AppRadius.medium,
              onTap: onOpenProfile,
              child: Row(
                children: [
                  ProfileAvatar(imagePath: imagePath, radius: 25),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$displayName wants to add you',
                          style: text.cardTitle,
                        ),
                        Text(
                          '@$username',
                          style: text.meta.copyWith(
                            color: colors.onSurface.withValues(alpha: 0.68),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onDecline,
                    child: const Text('decline'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onAccept,
                    icon: const Icon(Icons.check),
                    label: const Text('accept'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
