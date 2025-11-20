import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';

enum TaskFilter { semua, belum, selesai }

class TaskState {
  final List<Task> tasks;
  final TaskFilter filter;

  TaskState({required this.tasks, this.filter = TaskFilter.semua});

  TaskState copyWith({List<Task>? tasks, TaskFilter? filter}) {
    return TaskState(tasks: tasks ?? this.tasks, filter: filter ?? this.filter);
  }
}

class TaskNotifier extends StateNotifier<TaskState> {
  TaskNotifier() : super(TaskState(tasks: []));

  List<Task> get all => state.tasks;

  List<Task> get filteredTasks {
    if (state.filter == TaskFilter.semua) return state.tasks;
    if (state.filter == TaskFilter.selesai) {
      return state.tasks.where((t) => t.status == TaskStatus.selesai).toList();
    }
    // TaskFilter.belum -> include belum and proses
    return state.tasks
        .where((t) => t.status == TaskStatus.belum || t.status == TaskStatus.proses)
        .toList();
  }

  void addTask(Task task) {
    state = state.copyWith(tasks: [...state.tasks, task]);
  }

  void updateTask(Task task) {
    final updated = state.tasks.map((t) => t.id == task.id ? task : t).toList();
    state = state.copyWith(tasks: updated);
  }

  void deleteTask(String id) {
    state = state.copyWith(tasks: state.tasks.where((t) => t.id != id).toList());
  }

  void setFilter(TaskFilter filter) {
    state = state.copyWith(filter: filter);
  }
}

final taskNotifierProvider = StateNotifierProvider<TaskNotifier, TaskState>((ref) {
  return TaskNotifier();
});
