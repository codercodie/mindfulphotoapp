const Object _notProvided = Object();

class UserProfile {
  final String id;
  final String username;
  final String displayName;
  final String? pronouns;
  final String? bio;
  final String profileImagePath;

  final List<String> interestIds;

  // final List<String> cornerIds;
  final List<String> friendIds;

  final String enabledThemePackId;
  final List<String> unlockedThemePackIds;

  final List<String> enabledPromptPackIds;
  final List<String> unlockedPromptPackIds;

  const UserProfile({
    required this.id,
    required this.username,
    required this.displayName,
    this.pronouns,
    this.bio,
    required this.interestIds,
    required this.profileImagePath,
    required this.friendIds,
    required this.enabledThemePackId,
    required this.unlockedThemePackIds,
    required this.enabledPromptPackIds,
    required this.unlockedPromptPackIds,
  });

  UserProfile copyWith({
    String? username,
    String? displayName,
    Object? pronouns = _notProvided,
    Object? bio = _notProvided,
    String? profileImagePath,
    List<String>? friendIds,
    List<String>? interestIds,
    String? enabledThemePackId,
    List<String>? unlockedThemePackIds,
    List<String>? enabledPromptPackIds,
    List<String>? unlockedPromptPackIds,
  }) {
    return UserProfile(
      id: id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,

      pronouns: identical(pronouns, _notProvided)
          ? this.pronouns
          : pronouns as String?,

      bio: identical(bio, _notProvided) ? this.bio : bio as String?,

      friendIds: friendIds ?? this.friendIds,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      enabledThemePackId: enabledThemePackId ?? this.enabledThemePackId,
      interestIds: interestIds ?? this.interestIds,
      unlockedThemePackIds: unlockedThemePackIds ?? this.unlockedThemePackIds,
      enabledPromptPackIds: enabledPromptPackIds ?? this.enabledPromptPackIds,
      unlockedPromptPackIds:
          unlockedPromptPackIds ?? this.unlockedPromptPackIds,
    );
  }
}
