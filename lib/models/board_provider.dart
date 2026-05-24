import 'package:flutter/foundation.dart';
import '../models/kanban_column.dart';
import '../models/task.dart';

class BoardProvider extends ChangeNotifier {
  final List<KanbanColumn> _columns = [
    KanbanColumn(
      id: 'todo',
      title: 'К выполнению',
      colorIndex: 0,
      tasks: [
        Task(title: 'Купить продукты', priority: TaskPriority.low),
        Task(
          title: 'Пофиксить баг с логином',
          description: 'на мобилке не работает сброс пароля',
          priority: TaskPriority.high,
        ),
      ],
    ),
    KanbanColumn(
      id: 'in_progress',
      title: 'В работе',
      colorIndex: 1,
      tasks: [
        Task(
          title: 'Рефакторинг модуля авторизации',
          description: 'вынести в отдельный сервис',
          priority: TaskPriority.medium,
        ),
      ],
    ),
    KanbanColumn(
      id: 'done',
      title: 'Готово',
      colorIndex: 2,
      tasks: [
        Task(title: 'Настроить CI/CD', priority: TaskPriority.medium),
        Task(title: 'Написать README', priority: TaskPriority.low),
      ],
    ),
  ];

  List<KanbanColumn> get columns => _columns;

  // ищем колонку по id, возвращаем null если не нашли
  KanbanColumn? _findColumn(String id) {
    try {
      return _columns.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  void addTask(String columnId, Task task) {
    final col = _findColumn(columnId);
    if (col == null) return;
    col.tasks.add(task);
    notifyListeners();
  }

  void removeTask(String columnId, String taskId) {
    final col = _findColumn(columnId);
    if (col == null) return;
    col.tasks.removeWhere((t) => t.id == taskId);
    notifyListeners();
  }

  void updateTask(String columnId, Task updated) {
    final col = _findColumn(columnId);
    if (col == null) return;
    final idx = col.tasks.indexWhere((t) => t.id == updated.id);
    if (idx != -1) {
      col.tasks[idx] = updated;
    }
    notifyListeners();
  }

  void moveTask({
    required String fromColumnId,
    required String toColumnId,
    required String taskId,
    required int toIndex,
  }) {
    final from = _findColumn(fromColumnId);
    final to = _findColumn(toColumnId);
    if (from == null || to == null) return;

    Task? task;
    try {
      task = from.tasks.firstWhere((t) => t.id == taskId);
    } catch (_) {
      return;
    }

    from.tasks.remove(task);
    final idx = toIndex.clamp(0, to.tasks.length);
    to.tasks.insert(idx, task);
    notifyListeners();
  }

  void addColumn(String title) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    _columns.add(KanbanColumn(
      id: id,
      title: title,
      colorIndex: _columns.length % 5,
    ));
    notifyListeners();
  }

  void renameColumn(String columnId, String newTitle) {
    final col = _findColumn(columnId);
    if (col == null) return;
    col.title = newTitle;
    notifyListeners();
  }

  void removeColumn(String columnId) {
    _columns.removeWhere((c) => c.id == columnId);
    notifyListeners();
  }
}
