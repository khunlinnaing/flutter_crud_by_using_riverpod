import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/blog_model.dart';

class ApiService {
  final String baseUrl = 'http://localhost:8000/api/blogs/';

  Future<List<BlogModel>> fetchBlogs() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((json) => BlogModel.jsonForm(json)).toList();
    } else {
      throw Exception('Failed to fetch blogs');
    }
  }

  Future<BlogModel> addBlog(String title, String content, String author) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'title': title, 'content': content, 'author': author}),
    );

    if (response.statusCode == 201) {
      return BlogModel.jsonForm(json.decode(response.body));
    } else {
      throw Exception('Failed to add blog');
    }
  }

  Future<BlogModel> updateBlog(
    int id,
    String title,
    String content,
    String author,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl$id/'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'title': title, 'content': content, 'author': author}),
    );

    if (response.statusCode == 200) {
      return BlogModel.jsonForm(json.decode(response.body));
    } else {
      throw Exception('Failed to update blog');
    }
  }

  Future<void> deleteBlog(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl$id/'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete blog');
    }
  }
}
