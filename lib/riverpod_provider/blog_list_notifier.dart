import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:riverpod_crud/models/blog_model.dart';

final blogProvider =
    StateNotifierProvider<BlogListNotifier, AsyncValue<List<BlogModel>>>(
      (ref) => BlogListNotifier(),
    );

class BlogListNotifier extends StateNotifier<AsyncValue<List<BlogModel>>> {
  BlogListNotifier() : super(const AsyncValue.loading()) {
    fetchBlogs(); // fetch automatically on init
  }

  final String baseUrl = 'http://localhost:8000/api/blogs/';

  Future<void> fetchBlogs() async {
    try {
      state = const AsyncValue.loading();
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        final blogs = data.map((json) => BlogModel.jsonForm(json)).toList();
        state = AsyncValue.data(blogs);
      } else {
        state = AsyncValue.error(
          'Failed to fetch blogs',
          'What the fuck' as StackTrace,
        );
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // Optional: Add blog
  Future<void> addBlog(String title, String content, String author) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "title": title,
          "content": content,
          "author": author,
        }),
      );

      if (response.statusCode == 201) {
        final newBlog = BlogModel.jsonForm(json.decode(response.body));
        state.whenData((blogs) => state = AsyncValue.data([...blogs, newBlog]));
      } else {
        throw Exception('Failed to add blog');
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // Add this method in BlogListNotifier class
  Future<void> updateBlog(
    int id,
    String title,
    String content,
    String author,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl$id/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'title': title,
          'content': content,
          'author': author,
        }),
      );

      if (response.statusCode == 200) {
        final updatedBlog = BlogModel.jsonForm(json.decode(response.body));
        state.whenData((blogs) {
          final updatedBlogs = blogs.map((b) {
            if (b.id == id) return updatedBlog;
            return b;
          }).toList();
          state = AsyncValue.data(updatedBlogs);
        });
      } else {
        throw Exception('Failed to update blog');
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // Optional: Delete blog
  Future<void> deleteBlog(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl$id/'));
      if (response.statusCode == 200 || response.statusCode == 204) {
        state.whenData(
          (blogs) =>
              state = AsyncValue.data(blogs.where((b) => b.id != id).toList()),
        );
      } else {
        throw Exception('Failed to delete blog');
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
