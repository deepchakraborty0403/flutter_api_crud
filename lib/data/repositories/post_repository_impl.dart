import '../../core/errors/exceptions.dart';
import '../datasources/post_local_datasource.dart';
import '../datasources/post_remote_datasource.dart';
import '../models/post_model.dart';

abstract class PostRepository {
  Future<List<PostModel>> getPosts({int page = 1, int limit = 10});
  Future<PostModel> getPostById(int id);
  Future<PostModel> createPost(PostModel post);
  Future<PostModel> updatePost(PostModel post);
  Future<bool> deletePost(int id);
  Future<List<PostModel>> searchPosts(String query);
}

class PostRepositoryImpl implements PostRepository {
  final PostRemoteDataSource remoteDataSource;
  final PostLocalDataSource localDataSource;

  PostRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<PostModel>> getPosts({int page = 1, int limit = 10}) async {
    try {
      final remotePosts = await remoteDataSource.getPosts(page: page, limit: limit);
      await localDataSource.cachePosts(remotePosts);
      return remotePosts;
    } on ServerException {
      return await localDataSource.getCachedPosts();
    } catch (e) {
      return await localDataSource.getCachedPosts();
    }
  }

  @override
  Future<PostModel> getPostById(int id) async {
    try {
      final cachedPosts = await localDataSource.getCachedPosts();
      final cachedPost = cachedPosts.where((post) => post.id == id).firstOrNull;
      if (cachedPost != null) return cachedPost;

      return await remoteDataSource.getPostById(id);
    } catch (e) {
      throw ServerException('Failed to get post');
    }
  }

  @override
  Future<PostModel> createPost(PostModel post) async {
    try {
      return await remoteDataSource.createPost(post);
    } catch (e) {
      return await localDataSource.createPost(post);
    }
  }

  @override
  Future<PostModel> updatePost(PostModel post) async {
    try {
      return await remoteDataSource.updatePost(post);
    } catch (e) {
      return await localDataSource.updatePost(post);
    }
  }

  @override
  Future<bool> deletePost(int id) async {
    try {
      final result = await remoteDataSource.deletePost(id);
      if (result) {
        await localDataSource.deletePost(id);
      }
      return result;
    } catch (e) {
      return await localDataSource.deletePost(id);
    }
  }

  @override
  Future<List<PostModel>> searchPosts(String query) async {
    if (query.isEmpty) {
      return await getPosts();
    }
    return await localDataSource.searchPosts(query);
  }
}