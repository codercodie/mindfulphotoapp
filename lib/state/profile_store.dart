import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile.dart';
import 'auth_store.dart';

final profileStoreProvider = NotifierProvider<ProfileStore, UserProfile>(
  ProfileStore.new,
);

class ProfileStore extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    final authState = ref.watch(authStoreProvider);
    final authUser = authState.user;

    return UserProfile(
      // Keep user_001 for now so the local demo data continues to work.
      id: authUser?.id ?? 'user_001',
      username: authUser?.username ?? 'codie',
      displayName: authUser?.displayName ?? 'Codie',
      pronouns: 'they/them',
      bio:
          'i love cats, coding, and cozy spaces.\n'
          'i also enjoy taking photos of my cat while coding in cozy spaces! ☕',
      profileImagePath: 'assets/profiles/codie.jpeg',
      interestIds: const [
        'cats',
        'coding',
        'books',
        'board games',
        'vegan/plant-based',
      ],
      friendIds: const [
        'user_002',
        'user_003',
        'user_004',
        'user_005',
        'user_006',
        'user_007',
        'user_008',
        'user_009',
      ],
      enabledThemePackId: 'space',
      unlockedThemePackIds: const [
        'softMoss',
        'peachy',
        'mist',
        'space',
        'candy',
        'tech',
        'dark',
        'starfall',
        'beach',
        'snow',
        'autumn',
        'spring',
        'valentines',
        'halloween',
        'christmas',
        'pride',
      ],
      enabledPromptPackIds: const ['everyday'],
      unlockedPromptPackIds: const ['everyday', 'nature'],
    );
  }

  void updateThemePack(String themePackId) {
    if (!state.unlockedThemePackIds.contains(themePackId)) {
      return;
    }

    state = state.copyWith(enabledThemePackId: themePackId);
  }

  void updateInterests(List<String> interestIds) {
    state = state.copyWith(interestIds: List<String>.from(interestIds));
  }

  void setPromptPackEnabled(String promptPackId, bool enabled) {
    if (!state.unlockedPromptPackIds.contains(promptPackId)) {
      return;
    }

    final updatedPacks = List<String>.from(state.enabledPromptPackIds);

    if (enabled) {
      if (!updatedPacks.contains(promptPackId)) {
        updatedPacks.add(promptPackId);
      }
    } else {
      updatedPacks.remove(promptPackId);
    }

    state = state.copyWith(enabledPromptPackIds: updatedPacks);
  }

  void updateProfile({
    required String username,
    required String displayName,
    required String? pronouns,
    required String bio,
    required String? profileImagePath,
  }) {
    state = state.copyWith(
      username: username,
      displayName: displayName,
      pronouns: pronouns,
      bio: bio,
      profileImagePath: profileImagePath,
    );
  }

  void updateProfilePicture(String? imagePath) {
    state = state.copyWith(profileImagePath: imagePath);
  }
}
