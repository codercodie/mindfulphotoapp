import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/post_store.dart';
import '../state/profile_store.dart';
import '../state/user_directory.dart';
import '../theme/app_design.dart';
import '../theme/text_styles.dart';
import '../widgets/feed_card.dart';
import '../widgets/interest_list.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/profile_stat.dart';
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

    if (profile == null) {
      return const Scaffold(body: Center(child: Text('profile not found')));
    }

    final isCurrentUser = profile.id == currentUser.id;

    final displayedInterestIds = isCurrentUser
        ? profile.interestIds
        : profile.interestIds.where(currentUser.interestIds.contains).toList();

    final interestHeading = isCurrentUser ? 'interests' : 'common interests';

    const interestPreviewLimit = 5;

    final hasMoreInterests = displayedInterestIds.length > interestPreviewLimit;

    final profilePosts = ref.watch(postsByUserProvider(profile.id));

    final hasPronouns =
        profile.pronouns != null && profile.pronouns!.trim().isNotEmpty;

    final hasBio = profile.bio!.trim().isNotEmpty;

    final glimmerCount = profilePosts.length;
    final glimmerLabel = glimmerCount == 1 ? 'glimmer' : 'glimmers';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: userId != null,
        titleSpacing: AppSpacing.screenHorizontal,
        title: Text('@${profile.username}', style: text.screenTitle),
        actions: [
          if (isCurrentUser) ...[
            IconButton(
              tooltip: 'edit profile',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                );
              },
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'settings',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
              icon: const Icon(Icons.settings_outlined),
            ),
          ] else
            IconButton(
              tooltip: 'follow',
              onPressed: () {
                // Add follow/unfollow behaviour later.
              },
              icon: const Icon(Icons.person_add_outlined),
            ),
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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ProfileAvatar(imagePath: profile.profileImagePath, radius: 46),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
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
                      '$glimmerCount $glimmerLabel',
                      style: text.label.copyWith(color: colors.primary),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        ProfileStat(
                          value: profile.friendIds.length.toString(),
                          label: 'friends',
                        ),
                        ProfileStat(
                          value: profile.followingIds.length.toString(),
                          label: 'following',
                        ),
                        ProfileStat(
                          value: profile.followerIds.length.toString(),
                          label: 'followers',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (hasBio) ...[
            const SizedBox(height: AppSpacing.md),
            Text(profile.bio!.trim(), style: text.appBody),
          ],
          if (displayedInterestIds.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(interestHeading, style: text.sectionTitle),
                ),
                if (hasMoreInterests)
                  TextButton(
                    onPressed: () {
                      _showAllInterests(
                        context,
                        isCurrentUser ? 'your interests' : 'common interests',
                        displayedInterestIds,
                      );
                    },
                    child: const Text('see all'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            InterestList(
              interestIds: displayedInterestIds,
              maxItems: interestPreviewLimit,
              alignment: WrapAlignment.center,
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          Text('glimmers', style: text.sectionTitle),
          const SizedBox(height: AppSpacing.sm),
          if (profilePosts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Center(
                child: Text(
                  'no glimmers yet',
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
