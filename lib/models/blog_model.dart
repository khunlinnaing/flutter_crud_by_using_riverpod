class BlogModel {
  int id;
  String title, content, author;
  BlogModel({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
  });
  factory BlogModel.jsonForm(dynamic data) {
    return BlogModel(
      id: data['id'],
      title: data['title'],
      content: data['content'],
      author: data['author'],
    );
  }
}
