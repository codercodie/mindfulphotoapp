import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile.dart';
import '../state/friendship_store.dart';
import '../state/moderation_store.dart';
import '../state/post_store.dart';
import '../state/profile_store.dart';
import '../state/user_directory.dart';
import '../theme/app_design.dart';
import '../theme/text_styles.dart';
import '../widgets/feed_card.dart';
import '../widgets/interest_list.dart';
import '../widgets/profile_avatar.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends ConsumerWidget {
  final String? userId;

  const ProfileScreen({super.key, this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final currentUser = ref.watch(profileStoreProvider);
    final targetUserId = userId ?? currentUser.id;
    final profile = ref.watch(userByIdProvider(targetUserId));
    final userDirectory = ref.watch(userDirectoryProvider);
    final moderation = ref.watch(moderationStoreProvider);

    ref.watch(friendshipStoreProvider);
    final friendshipStore = ref.read(friendshipStoreProvider.notifier);

    if (profile == null) {
      return const Scaffold(body: Center(child: Text('Profile not found')));
    }

    final isCurrentUser = profile.id == currentUser.id;
    final isBlocked =
        !isCurrentUser && moderation.blockedUserIds.contains(profile.id);

    if (isBlocked) {
      return _BlockedProfileView(profile: profile);
    }

    final isFriend = friendshipStore.areFriends(currentUser.id, profile.id);

    final pendingRequest = friendshipStore.requestBetween(
      currentUser.id,
      profile.id,
    );

    final hasPendingRequest = pendingRequest != null;
    final requestIsIncoming = pendingRequest?.toUserId == currentUser.id;

    final allInterestIds = profile.interestIds;
    final commonInterestIds = isCurrentUser
        ? const <String>[]
        : profile.interestIds.where(currentUser.interestIds.contains).toList();

    final previewInterestIds = isCurrentUser
        ? allInterestIds
        : commonInterestIds.isNotEmpty
        ? commonInterestIds
        : allInterestIds;

    final interestTitle = isCurrentUser
        ? 'Interests'
        : commonInterestIds.isNotEmpty
        ? 'Common interests'
        : 'Interests';

    final profilePosts = ref
        .watch(postsByUserProvider(profile.id))
        .where((post) => !moderation.hiddenPostIds.contains(post.id))
        .toList();

    final profileFriendIds = friendshipStore
        .friendIdsFor(profile.id)
        .where((friendId) => !moderation.blockedUserIds.contains(friendId))
        .toSet();

    final profileFriends = _usersFromIds(profileFriendIds, userDirectory);

    final hasPronouns =
        profile.pronouns != null && profile.pronouns!.trim().isNotEmpty;

    final hasBio = profile.bio != null && profile.bio!.trim().isNotEmpty;

    final momentCount = profilePosts.length;
    final momentLabel = momentCount == 1 ? 'Moment' : 'Moments';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: userId != null,
        titleSpacing: AppSpacing.screenHorizontal,
        title: Text('@${profile.username}', style: text.screenTitle),
        actions: [
          if (isCurrentUser) ...[
            IconButton(
              tooltip: 'Edit profile',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                );
              },
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Settings',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.xs,
          AppSpacing.screenHorizontal,
          AppSpacing.screenBottom,
        ),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.displayName,
                        overflow: TextOverflow.ellipsis,
                        style: text.screenTitle,
                      ),
                      if (hasPronouns) ...[
                        const SizedBox(height: AppSpacing.xs / 2),
                        Text(
                          profile.pronouns!,
                          style: text.appBody.copyWith(
                            color: colors.onSurface.withValues(alpha: 0.68),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '$momentCount $momentLabel',
                        style: text.label.copyWith(color: colors.primary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              ProfileAvatar(
                imagePath: profile.profileImagePath,
                size: 96,
                square: true,
              ),
            ],
          ),
          if (!isCurrentUser) ...[
            const SizedBox(height: AppSpacing.md),
            _FriendActionButton(
              isFriend: isFriend,
              hasPendingRequest: hasPendingRequest,
              requestIsIncoming: requestIsIncoming,
              onAddFriend: () {
                friendshipStore.sendRequest(
                  fromUserId: currentUser.id,
                  toUserId: profile.id,
                );
              },
              onRemoveFriend: () {
                friendshipStore.removeFriend(currentUser.id, profile.id);
              },
              onAccept: () {
                final request = pendingRequest;

                if (request == null) {
                  return;
                }

                friendshipStore.acceptRequest(request.id);
              },
              onDecline: () {
                final request = pendingRequest;

                if (request == null) {
                  return;
                }

                friendshipStore.declineRequest(request.id);
              },
            ),
          ],
          if (hasBio) ...[
            const SizedBox(height: AppSpacing.md),
            Text(profile.bio!.trim(), style: text.appBody),
          ],
          if (previewInterestIds.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(child: Text(interestTitle, style: text.sectionTitle)),
                TextButton(
                  onPressed: () {
                    _showAllInterests(
                      context,
                      isCurrentUser
                          ? 'Your interests'
                          : '${profile.displayName}’s interests',
                      allInterestIds,
                    );
                  },
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            InterestList(
              interestIds: previewInterestIds,
              maxItems: 3,
              scrollHorizontally: false,
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          _FriendsSummaryRow(
            title: 'Friends',
            friends: profileFriends,
            emptyText: isCurrentUser
                ? 'No friends yet'
                : 'No friends to show yet',
            currentUserId: currentUser.id,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Moments', style: text.sectionTitle),
          const SizedBox(height: AppSpacing.sm),
          if (profilePosts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Center(
                child: Text(
                  'No moments yet',
                  textAlign: TextAlign.center,
                  style: text.appBody.copyWith(
                    color: colors.onSurface.withValues(alpha: 0.68),
                  ),
                ),
              ),
            )
          else
            ...profilePosts.map(
              (post) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: FeedCard(post: post),
              ),
            ),
        ],
      ),
    );
  }

  void _showAllInterests(
    BuildContext context,
    String title,
    List<String> interestIds,
  ) {
    final text = Theme.of(context).textTheme;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.7,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.xs,
                AppSpacing.screenHorizontal,
                AppSpacing.xl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: text.sectionTitle,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  InterestList(
                    interestIds: interestIds,
                    scrollHorizontally: false,
                    alignment: WrapAlignment.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BlockedProfileView extends ConsumerWidget {
  final UserProfile profile;

  const _BlockedProfileView({required this.profile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('@${profile.username}', style: text.screenTitle),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.block_outlined,
                size: 52,
                color: colors.onSurface.withValues(alpha: 0.68),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'profile blocked',
                textAlign: TextAlign.center,
                style: text.sectionTitle,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'You have blocked @${profile.username}. '
                'Their moments and profile are hidden.',
                textAlign: TextAlign.center,
                style: text.appBody.copyWith(
                  color: colors.onSurface.withValues(alpha: 0.68),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton.icon(
                onPressed: () {
                  ref
                      .read(moderationStoreProvider.notifier)
                      .unblockUser(profile.id);
                },
                icon: const Icon(Icons.visibility_outlined),
                label: const Text('unblock'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FriendsSummaryRow extends StatelessWidget {
  final String title;
  final List<UserProfile> friends;
  final String emptyText;
  final String currentUserId;

  const _FriendsSummaryRow({
    required this.title,
    required this.friends,
    required this.emptyText,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final previewFriends = friends.take(4).toList();

    return InkWell(
      borderRadius: AppRadius.medium,
      onTap: friends.isEmpty
          ? null
          : () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => FriendsGridScreen(
                    title: title,
                    friends: friends,
                    currentUserId: currentUserId,
                  ),
                ),
              );
            },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$title (${friends.length})',
                style: text.sectionTitle,
              ),
            ),
            if (friends.isEmpty)
              Text(
                emptyText,
                style: text.meta.copyWith(
                  color: colors.onSurface.withValues(alpha: 0.68),
                ),
              )
            else ...[
              SizedBox(
                width: 112,
                height: 34,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var index = 0; index < previewFriends.length; index++)
                      Positioned(
                        left: index * 24,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: colors.surface, width: 2),
                          ),
                          child: ProfileAvatar(
                            imagePath: previewFriends[index].profileImagePath,
                            radius: 16,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.chevron_right,
                color: colors.onSurface.withValues(alpha: 0.58),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class FriendsGridScreen extends StatelessWidget {
  final String title;
  final List<UserProfile> friends;
  final String currentUserId;

  const FriendsGridScreen({
    super.key,
    required this.title,
    required this.friends,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    final displayFriends = [...friends]
      ..sort((first, second) {
        if (first.id == currentUserId) {
          return -1;
        }

        if (second.id == currentUserId) {
          return 1;
        }

        return first.displayName.compareTo(second.displayName);
      });

    return Scaffold(
      appBar: AppBar(title: Text(title, style: text.screenTitle)),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.md,
          AppSpacing.screenHorizontal,
          AppSpacing.screenBottom,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 0.88,
        ),
        itemCount: displayFriends.length,
        itemBuilder: (context, index) {
          return _FriendGridCard(friend: displayFriends[index]);
        },
      ),
    );
  }
}

class _FriendGridCard extends StatelessWidget {
  final UserProfile friend;

  const _FriendGridCard({required this.friend});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: AppRadius.large,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ProfileScreen(userId: friend.id)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.large,
          border: Border.all(color: colors.onSurface.withValues(alpha: 0.12)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ProfileAvatar(
              imagePath: friend.profileImagePath,
              size: 78,
              square: true,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              friend.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: text.cardTitle,
            ),
            const SizedBox(height: AppSpacing.xs / 2),
            Text(
              '@${friend.username}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: text.meta.copyWith(
                color: colors.onSurface.withValues(alpha: 0.62),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FriendActionButton extends StatelessWidget {
  final bool isFriend;
  final bool hasPendingRequest;
  final bool requestIsIncoming;
  final VoidCallback onAddFriend;
  final VoidCallback onRemoveFriend;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _FriendActionButton({
    required this.isFriend,
    required this.hasPendingRequest,
    required this.requestIsIncoming,
    required this.onAddFriend,
    required this.onRemoveFriend,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    if (isFriend) {
      return OutlinedButton.icon(
        onPressed: onRemoveFriend,
        icon: const Icon(Icons.person_remove_outlined),
        label: const Text('Remove friend'),
      );
    }

    if (hasPendingRequest && requestIsIncoming) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onDecline,
              child: const Text('Decline'),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: onAccept,
              icon: const Icon(Icons.check),
              label: const Text('Accept'),
            ),
          ),
        ],
      );
    }

    if (hasPendingRequest) {
      return OutlinedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.hourglass_top),
        label: const Text('Request sent'),
      );
    }

    return ElevatedButton.icon(
      onPressed: onAddFriend,
      icon: const Icon(Icons.person_add_outlined),
      label: const Text('Add friend'),
    );
  }
}

List<UserProfile> _usersFromIds(
  Set<String> ids,
  Map<String, UserProfile> userDirectory,
) {
  return ids.map((id) => userDirectory[id]).whereType<UserProfile>().toList()
    ..sort((first, second) {
      return first.displayName.compareTo(second.displayName);
    });
}
