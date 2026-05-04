import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_isar_practice/providers/todo_provider.dart';



class TodoScreen extends ConsumerWidget {
  const TodoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    List<Todo> todos = ref.watch(todoListProvider);
    return ListView.builder(
      itemCount: todos.length,
      itemBuilder: (BuildContext context, int index) {
        return CheckboxListTile(
          value: todos[index].done,
          onChanged: (context) => ref.read(todoListProvider.notifier).toggle(index),
          title: Text(todos[index].title));
      },

    );
  }
}
