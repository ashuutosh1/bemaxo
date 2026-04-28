class AuthUserModel {
  final String id;
  final String username;
  final String email;
  final String? fullName;
  final String? bio;
  final String? avatarUrl;
  final int followersCount;
  final int followingCount;
  final int postsCount;
  final bool isVerified;
  final DateTime createdAt;

  const AuthUserModel({
    required this.id,
    required this.username,
    required this.email,
    this.fullName,
    this.bio,
    this.avatarUrl,
    this.followersCount = 0,
    this.followingCount = 0,
    this.postsCount = 0,
    this.isVerified = false,
    required this.createdAt,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) => AuthUserModel(
    id:             json['id'] as String,
    username:       json['username'] as String,
    email:          json['email'] as String,
    fullName:       json['fullName'] as String?,
    bio:            json['bio'] as String?,
    avatarUrl:      json['avatarUrl'] as String?,
    followersCount: json['followersCount'] as int? ?? 0,
    followingCount: json['followingCount'] as int? ?? 0,
    postsCount:     json['postsCount'] as int? ?? 0,
    isVerified:     json['isVerified'] as bool? ?? false,
    createdAt:      DateTime.parse(json['createdAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id':             id,
    'username':       username,
    'email':          email,
    'fullName':       fullName,
    'bio':            bio,
    'avatarUrl':      avatarUrl,
    'followersCount': followersCount,
    'followingCount': followingCount,
    'postsCount':     postsCount,
    'isVerified':     isVerified,
    'createdAt':      createdAt.toIso8601String(),
  };
}