import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_crud/riverpod_provider/blog_list_notifier.dart';

void main() {
  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: HomePage());
  }
}

class HomePage extends ConsumerWidget {
  HomePage({Key? key}) : super(key: key);

  final TextEditingController titleController = TextEditingController();
  final TextEditingController contentController = TextEditingController();
  final TextEditingController authorController = TextEditingController();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blogsState = ref.watch(blogProvider);
    final blogNotifier = ref.read(blogProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text('Riverpod Blog CRUD'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () => blogNotifier.fetchBlogs(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      TextField(
                        controller: titleController,
                        decoration: InputDecoration(hintText: 'Blog Title'),
                      ),
                      TextField(
                        controller: contentController,
                        decoration: InputDecoration(hintText: 'Blog Content'),
                      ),
                      TextField(
                        controller: authorController,
                        decoration: InputDecoration(hintText: 'Blog Author'),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.add),
                  onPressed: () async {
                    if (titleController.text.isNotEmpty) {
                      await blogNotifier.addBlog(
                        titleController.text,
                        contentController.text,
                        authorController.text,
                      );
                      titleController.clear();
                      contentController.clear();
                      authorController.clear();
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: blogsState.when(
              data: (blogs) {
                if (blogs.isEmpty) {
                  return Center(child: Text('No blogs found'));
                }
                return ListView.builder(
                  itemCount: blogs.length,
                  itemBuilder: (context, index) {
                    final blog = blogs[index];
                    return ListTile(
                      title: Text(blog.title),
                      subtitle: Text(blog.content),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit),
                            onPressed: () {
                              final editTitleController = TextEditingController(
                                text: blog.title,
                              );
                              final editContentController =
                                  TextEditingController(text: blog.content);
                              final editAuthorController =
                                  TextEditingController(text: blog.author);

                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: Text('Edit Blog'),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      TextField(
                                        controller: editTitleController,
                                        decoration: InputDecoration(
                                          hintText: 'Title',
                                        ),
                                      ),
                                      TextField(
                                        controller: editContentController,
                                        decoration: InputDecoration(
                                          hintText: 'Content',
                                        ),
                                      ),
                                      TextField(
                                        controller: editAuthorController,
                                        decoration: InputDecoration(
                                          hintText: 'Author',
                                        ),
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () async {
                                        await blogNotifier.updateBlog(
                                          blog.id,
                                          editTitleController.text,
                                          editContentController.text,
                                          editAuthorController.text,
                                        );
                                        Navigator.pop(context);
                                      },
                                      child: Text('Save'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      child: Text('Cancel'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.delete),
                            onPressed: () => blogNotifier.deleteBlog(blog.id),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
              loading: () => Center(child: CircularProgressIndicator()),
              error: (err, st) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }
}
