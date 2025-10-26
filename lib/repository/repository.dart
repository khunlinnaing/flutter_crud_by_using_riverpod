import 'package:riverpod_crud/services/api_service.dart';

import '../models/blog_model.dart';

class BlogRepository {
  final ApiService apiService;

  BlogRepository({required this.apiService});

  Future<List<BlogModel>> fetchBlogs() async {
    return await apiService.fetchBlogs();
  }

  Future<BlogModel> addBlog(String title, String content, String author) async {
    return await apiService.addBlog(title, content, author);
  }

  Future<BlogModel> updateBlog(
    int id,
    String title,
    String content,
    String author,
  ) async {
    return await apiService.updateBlog(id, title, content, author);
  }

  Future<void> deleteBlog(int id) async {
    await apiService.deleteBlog(id);
  }
}
