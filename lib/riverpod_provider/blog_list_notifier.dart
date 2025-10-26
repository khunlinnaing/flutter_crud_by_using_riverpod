import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:riverpod_crud/services/api_service.dart';
import '../models/blog_model.dart';
import '../repository/repository.dart';

final blogProvider =
    StateNotifierProvider<BlogListNotifier, AsyncValue<List<BlogModel>>>(
      (ref) => BlogListNotifier(
        repository: BlogRepository(apiService: ApiService()),
      ),
    );

class BlogListNotifier extends StateNotifier<AsyncValue<List<BlogModel>>> {
  final BlogRepository repository;

  BlogListNotifier({required this.repository})
    : super(const AsyncValue.loading()) {
    fetchBlogs();
  }

  Future<void> fetchBlogs() async {
    try {
      state = const AsyncValue.loading();
      final blogs = await repository.fetchBlogs();
      state = AsyncValue.data(blogs);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addBlog(String title, String content, String author) async {
    try {
      final newBlog = await repository.addBlog(title, content, author);
      state.whenData((blogs) => state = AsyncValue.data([...blogs, newBlog]));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateBlog(
    int id,
    String title,
    String content,
    String author,
  ) async {
    try {
      final updatedBlog = await repository.updateBlog(
        id,
        title,
        content,
        author,
      );
      state.whenData((blogs) {
        final updatedBlogs = blogs
            .map((b) => b.id == id ? updatedBlog : b)
            .toList();
        state = AsyncValue.data(updatedBlogs);
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteBlog(int id) async {
    try {
      await repository.deleteBlog(id);
      state.whenData(
        (blogs) =>
            state = AsyncValue.data(blogs.where((b) => b.id != id).toList()),
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
