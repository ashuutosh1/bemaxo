import '../constants/app_enums.dart';

class PostModel {
  final String id;
  final String userId;
  final String username;
  final String? userAvatarUrl;
  final String? caption;
  final List<String> mediaUrls;
  final PostType type;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;
  final DateTime createdAt;

  const PostModel({
    required this.id,
    required this.userId,
    required this.username,
    this.userAvatarUrl,
    this.caption,
    required this.mediaUrls,
    required this.type,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLiked = false,
    required this.createdAt,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) => PostModel(
    id:            json['id'] as String,
    userId:        json['userId'] as String,
    username:      json['username'] as String,
    userAvatarUrl: json['userAvatarUrl'] as String?,
    caption:       json['caption'] as String?,
    mediaUrls:     List<String>.from(json['mediaUrls'] as List),
    type:          PostType.values.byName(json['type'] as String),
    likesCount:    json['likesCount'] as int? ?? 0,
    commentsCount: json['commentsCount'] as int? ?? 0,
    isLiked:       json['isLiked'] as bool? ?? false,
    createdAt:     DateTime.parse(json['createdAt'] as String),
  );

  PostModel copyWith({bool? isLiked, int? likesCount}) => PostModel(
    id:            id,
    userId:        userId,
    username:      username,
    userAvatarUrl: userAvatarUrl,
    caption:       caption,
    mediaUrls:     mediaUrls,
    type:          type,
    likesCount:    likesCount ?? this.likesCount,
    commentsCount: commentsCount,
    isLiked:       isLiked ?? this.isLiked,
    createdAt:     createdAt,
  );
}