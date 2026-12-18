import '../../../../core/mock/mock_database.dart';
import '../../domain/entities/community_post.dart';
import '../models/community_models.dart';

abstract interface class CommunityRemoteDataSource {
  Future<List<CommunityPostModel>> getPosts({
    String? hashtag,
    PostType? type,
    String? query,
  });

  Future<CommunityPostModel?> getPostById(String id);

  Future<CommunityPostModel> createPost(CommunityPostModel post);

  Future<CommunityPostModel> updatePost(CommunityPostModel post);

  Future<void> deletePost(String id);
}

class CommunityRemoteDataSourceImpl implements CommunityRemoteDataSource {
  CommunityRemoteDataSourceImpl(this._db);

  final MockDatabase _db;
  static const String _table = 'community_posts';

  @override
  Future<List<CommunityPostModel>> getPosts({
    String? hashtag,
    PostType? type,
    String? query,
  }) async {
    final rows = _db.all(_table);
    var posts = rows.map((r) => CommunityPostModel.fromJson(r)).toList();

    // Filter out blocked posts
    posts = posts.where((p) => p.status != PostSafetyStatus.blocked).toList();

    if (hashtag != null && hashtag.isNotEmpty && hashtag != 'All') {
      final cleanTag = hashtag.startsWith('#') ? hashtag : '#$hashtag';
      posts = posts.where((p) => p.hashtags.any((h) => h.toLowerCase() == cleanTag.toLowerCase())).toList();
    }

    if (type != null) {
      posts = posts.where((p) => p.type == type).toList();
    }

    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase();
      posts = posts.where((p) {
        return p.title.toLowerCase().contains(q) ||
            p.body.toLowerCase().contains(q) ||
            p.hashtags.any((h) => h.toLowerCase().contains(q));
      }).toList();
    }

    // Sort by creation date descending
    posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return posts;
  }

  @override
  Future<CommunityPostModel?> getPostById(String id) async {
    final row = _db.findById(_table, id);
    if (row == null) return null;
    return CommunityPostModel.fromJson(row);
  }

  @override
  Future<CommunityPostModel> createPost(CommunityPostModel post) async {
    final row = post.toJson();
    await _db.insert(_table, row);
    return post;
  }

  @override
  Future<CommunityPostModel> updatePost(CommunityPostModel post) async {
    final row = post.toJson();
    await _db.update(_table, row);
    return post;
  }

  @override
  Future<void> deletePost(String id) async {
    await _db.delete(_table, id);
  }
}
