import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/repositories/auth_repository.dart';
import '../../features/feed/repositories/feed_repository.dart';
import '../../features/post/repositories/post_repository.dart';
import '../../features/profile/repositories/profile_repository.dart';

final authRepositoryProvider    = Provider((_) => AuthRepository());
final feedRepositoryProvider    = Provider((_) => FeedRepository());
final postRepositoryProvider    = Provider((_) => PostRepository());
final profileRepositoryProvider = Provider((_) => ProfileRepository());