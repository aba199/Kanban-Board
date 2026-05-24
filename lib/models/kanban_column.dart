import 'task.dart';

class KanbanColumn {
  final String id;
  String title;
  List<Task> tasks;
  final int colorIndex;

  KanbanColumn({
    required this.id,
    required this.title,
    List<Task>? tasks,
    this.colorIndex = 0,
  }) : tasks = tasks ?? [];
}
