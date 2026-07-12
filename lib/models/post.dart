import 'reaction.dart';

const Object _notProvided = Object();

enum PostMomentType { photo, text }

class Post {
  final String id;
  final String authorId;
  final String prompt;
  final String caption;
  final String? imagePath;
  final DateTime createdAt;
  final Map<Reaction, int> reactions;
  final Set<Reaction> currentUserReactions;

  final PostMomentType momentType;
  final String? textMomentText;
  final String? textMomentBackgroundId;
  final String? textMomentFontId;
  final double? textMomentFontSize;
  final String? textMomentAlign;
  final List<String> textMomentStickers;

  const Post({
    required this.id,
    required this.authorId,
    required this.prompt,
    required this.caption,
    this.imagePath,
    required this.createdAt,
    required this.reactions,
    this.currentUserReactions = const {},
    this.momentType = PostMomentType.photo,
    this.textMomentText,
    this.textMomentBackgroundId,
    this.textMomentFontId,
    this.textMomentFontSize,
    this.textMomentAlign,
    this.textMomentStickers = const [],
  });

  bool get isTextMoment => momentType == PostMomentType.text;

  Post copyWith({
    String? id,
    String? authorId,
    String? prompt,
    String? caption,
    Object? imagePath = _notProvided,
    DateTime? createdAt,
    Map<Reaction, int>? reactions,
    Set<Reaction>? currentUserReactions,
    PostMomentType? momentType,
    Object? textMomentText = _notProvided,
    Object? textMomentBackgroundId = _notProvided,
    Object? textMomentFontId = _notProvided,
    Object? textMomentFontSize = _notProvided,
    Object? textMomentAlign = _notProvided,
    List<String>? textMomentStickers,
  }) {
    return Post(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      prompt: prompt ?? this.prompt,
      caption: caption ?? this.caption,
      imagePath: identical(imagePath, _notProvided)
          ? this.imagePath
          : imagePath as String?,
      createdAt: createdAt ?? this.createdAt,
      reactions: reactions ?? this.reactions,
      currentUserReactions: currentUserReactions ?? this.currentUserReactions,
      momentType: momentType ?? this.momentType,
      textMomentText: identical(textMomentText, _notProvided)
          ? this.textMomentText
          : textMomentText as String?,
      textMomentBackgroundId: identical(textMomentBackgroundId, _notProvided)
          ? this.textMomentBackgroundId
          : textMomentBackgroundId as String?,
      textMomentFontId: identical(textMomentFontId, _notProvided)
          ? this.textMomentFontId
          : textMomentFontId as String?,
      textMomentFontSize: identical(textMomentFontSize, _notProvided)
          ? this.textMomentFontSize
          : textMomentFontSize as double?,
      textMomentAlign: identical(textMomentAlign, _notProvided)
          ? this.textMomentAlign
          : textMomentAlign as String?,
      textMomentStickers: textMomentStickers ?? this.textMomentStickers,
    );
  }
}
