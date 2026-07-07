import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/exceptions.dart';
import '../models/post_model.dart';

abstract class PostLocalDataSource {
  Future<List<PostModel>> getCachedPosts();
  Future<void> cachePosts(List<PostModel> posts);
  Future<PostModel> createPost(PostModel post);
  Future<PostModel> updatePost(PostModel post);
  Future<bool> deletePost(int id);
  Future<List<PostModel>> searchPosts(String query);
}

class PostLocalDataSourceImpl implements PostLocalDataSource {
  final Box<PostModel> postBox;

  PostLocalDataSourceImpl({required this.postBox});

  @override
  Future<List<PostModel>> getCachedPosts() async {
    try {
      return postBox.values.toList();
    } catch (e) {
      throw CacheException('Failed to get cached posts');
    }
  }

  @override
  Future<void> cachePosts(List<PostModel> posts) async {
    try {
      await postBox.clear();
      for (var post in posts) {
        await postBox.put(post.id, post);
      }
    } catch (e) {
      throw CacheException('Failed to cache posts');
    }
  }

  @override
  Future<PostModel> createPost(PostModel post) async {
    try {
      final newPost = post.copyWith(
        id: DateTime.now().millisecondsSinceEpoch,
        isLocal: true,
        createdAt: DateTime.now(),
      );
      await postBox.put(newPost.id, newPost);
      return newPost;
    } catch (e) {
      throw CacheException('Failed to create post');
    }
  }

  @override
  Future<PostModel> updatePost(PostModel post) async {
    try {
      await postBox.put(post.id, post);
      return post;
    } catch (e) {
      throw CacheException('Failed to update post');
    }
  }

  @override
  Future<bool> deletePost(int id) async {
    try {
      await postBox.delete(id);
      return true;
    } catch (e) {
      throw CacheException('Failed to delete post');
    }
  }

  @override
  Future<List<PostModel>> searchPosts(String query) async {
    try {
      final posts = postBox.values.toList();
      return posts.where((post) {
        return post.title.toLowerCase().contains(query.toLowerCase()) ||
            post.body.toLowerCase().contains(query.toLowerCase());
      }).toList();
    } catch (e) {
      throw CacheException('Failed to search posts');
    }
  }
}