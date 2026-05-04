import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'todo_provider.g.dart';

class Todo {
  final String title;
  final bool done;

  Todo(this.title, {this.done = false});

  Todo copyWith({String? title, bool? done}) =>
      Todo(title ?? this.title, done: done ?? this.done);
}

@riverpod
class TodoList extends _$TodoList {
  @override
  List<Todo> build() {
    return [];
  }

  void add(String title) {
    state = [...state, Todo(title)];
  }

  void toggle(int index) {
    Todo updatedTodo = state[index].copyWith(done: !state[index].done);
    List<Todo> updatedList = [...state];
    updatedList[index] = updatedTodo;
    state = updatedList;
  }

  void remove(int index) {
    List<Todo> newList = [...state];
    newList.removeAt(index);
    state = newList;
  }
}
