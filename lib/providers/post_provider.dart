import 'package:flutter/material.dart';
import '../data/models/post_model.dart';
import '../data/repositories/post_repository_impl.dart';

class PostProvider extends ChangeNotifier {
  final PostRepositoryImpl repository;

  PostProvider({required this.repository});

  List<PostModel> _posts = [];
  List<PostModel> _filteredPosts = [];
  bool _isLoading = false;
  String _errorMessage = '';
  int _currentPage = 1;
  bool _hasMorePages = true;
  bool _isLoadingMore = false;
  String _searchQuery = '';

  List<PostModel> get posts => _searchQuery.isEmpty ? _posts : _filteredPosts;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get hasMorePages => _hasMorePages;
  bool get isLoadingMore => _isLoadingMore;
  String get searchQuery => _searchQuery;

  Future<void> loadPosts({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMorePages = true;
    }

    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final newPosts = await repository.getPosts(
        page: _currentPage,
        limit: 10,
      );

      if (refresh) {
        _posts = newPosts;
      } else {
        _posts.addAll(newPosts);
      }

      if (newPosts.length < 10) {
        _hasMorePages = false;
      }

      if (_searchQuery.isNotEmpty) {
        _filterPosts(_searchQuery);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadMorePosts() async {
    if (_isLoadingMore || !_hasMorePages) return;

    _isLoadingMore = true;
    _currentPage++;
    notifyListeners();

    await loadPosts();
    
    _isLoadingMore = false;
    notifyListeners();
  }

  Future<void> createPost(String title, String body) async {
    try {
      final newPost = PostModel(
        id: DateTime.now().millisecondsSinceEpoch,
        userId: 1,
        title: title,
        body: body,
        isLocal: true,
        createdAt: DateTime.now(),
      );

      final createdPost = await repository.createPost(newPost);
      _posts.insert(0, createdPost);
      
      if (_searchQuery.isNotEmpty) {
        _filterPosts(_searchQuery);
      }
      
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to create post: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<void> updatePost(PostModel updatedPost) async {
    try {
      final result = await repository.updatePost(updatedPost);
      final index = _posts.indexWhere((post) => post.id == result.id);
      if (index != -1) {
        _posts[index] = result;
      }
      
      if (_searchQuery.isNotEmpty) {
        _filterPosts(_searchQuery);
      }
      
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to update post: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<void> deletePost(int id) async {
    try {
      await repository.deletePost(id);
      _posts.removeWhere((post) => post.id == id);
      
      if (_searchQuery.isNotEmpty) {
        _filterPosts(_searchQuery);
      }
      
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to delete post: ${e.toString()}';
      notifyListeners();
    }
  }

  void searchPosts(String query) {
    _searchQuery = query;
    _filterPosts(query);
    notifyListeners();
  }

  void _filterPosts(String query) {
    if (query.isEmpty) {
      _filteredPosts = _posts;
    } else {
      _filteredPosts = _posts.where((post) {
        return post.title.toLowerCase().contains(query.toLowerCase()) ||
            post.body.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}