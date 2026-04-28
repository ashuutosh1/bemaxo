class UserModel {
  final String id;
  final String username;
  final String email;
  final String? avatarUrl;
  final String? bio;
  final int followersCount;
  final int followingCount;
  final int postsCount;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.avatarUrl,
    this.bio,
    this.followersCount = 0,
    this.followingCount = 0,
    this.postsCount = 0,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id:             json['id'] as String,
    username:       json['username'] as String,
    email:          json['email'] as String,
    avatarUrl:      json['avatarUrl'] as String?,
    bio:            json['bio'] as String?,
    followersCount: json['followersCount'] as int? ?? 0,
    followingCount: json['followingCount'] as int? ?? 0,
    postsCount:     json['postsCount'] as int? ?? 0,
    createdAt:      DateTime.parse(json['createdAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id':             id,
    'username':       username,
    'email':          email,
    'avatarUrl':      avatarUrl,
    'bio':            bio,
    'followersCount': followersCount,
    'followingCount': followingCount,
    'postsCount':     postsCount,
    'createdAt':      createdAt.toIso8601String(),
  };
}