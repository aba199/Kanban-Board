import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/board_provider.dart';
import '../models/kanban_column.dart';
import '../models/task.dart';
import 'task_card.dart';
import 'task_dialog.dart';

class KanbanColumnWidget extends StatefulWidget {
  final KanbanColumn column;

  const KanbanColumnWidget({super.key, required this.column});

  @override
  State<KanbanColumnWidget> createState() => _KanbanColumnWidgetState();
}

class _KanbanColumnWidgetState extends State<KanbanColumnWidget> {
  bool _isDragOver = false;
  bool _isEditingTitle = false;
  late TextEditingController _titleCtrl;

  static const _colors = [
    Color(0xFF6366F1),
    Color(0xFFF59E0B),
    Color(0xFF10B981),
    Color(0xFFEF4444),
    Color(0xFF8B5CF6),
  ];

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.column.title);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Color get _color => _colors[widget.column.colorIndex % _colors.length];

  Future<void> _openAddDialog(BuildContext context) async {
    final board = context.read<BoardProvider>();
    final res = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => TaskDialog(
        columnId: widget.column.id,
        columnIds: board.columns.map((c) => c.id).toList(),
        columnTitles: board.columns.map((c) => c.title).toList(),
      ),
    );
    if (res != null) {
      board.addTask(widget.column.id, res['task'] as Task);
    }
  }

  Future<void> _openEditDialog(BuildContext context, Task task) async {
    final board = context.read<BoardProvider>();
    final res = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => TaskDialog(
        task: task,
        columnId: widget.column.id,
        columnIds: board.columns.map((c) => c.id).toList(),
        columnTitles: board.columns.map((c) => c.title).toList(),
      ),
    );
    if (res == null) return;

    final updated = res['task'] as Task;
    final targetCol = res['columnId'] as String;

    // если колонка не поменялась — просто обновляем
    if (targetCol == widget.column.id) {
      board.updateTask(widget.column.id, updated);
    } else {
      board.removeTask(widget.column.id, task.id);
      board.addTask(targetCol, updated);
    }
  }

  void _confirmDelete(BuildContext context) {
    final board = context.read<BoardProvider>();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Удалить колонку?'),
        content: Text('Все задачи в «${widget.column.title}» будут удалены.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              board.removeColumn(widget.column.id);
              Navigator.pop(context);
            },
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final board = context.watch<BoardProvider>();
    final tasks = widget.column.tasks;

    return DragTarget<Map<String, String>>(
      onWillAcceptWithDetails: (_) {
        setState(() => _isDragOver = true);
        return true;
      },
      onLeave: (_) => setState(() => _isDragOver = false),
      onAcceptWithDetails: (details) {
        setState(() => _isDragOver = false);
        final d = details.data;
        board.moveTask(
          fromColumnId: d['fromColumnId']!,
          toColumnId: widget.column.id,
          taskId: d['taskId']!,
          toIndex: tasks.length,
        );
      },
      builder: (context, candidate, rejected) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 300,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: _isDragOver
                ? _color.withOpacity(0.08)
                : Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isDragOver ? _color : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              _buildHeader(context, board),
              Expanded(child: _buildTaskList(context, board, tasks)),
              _buildAddButton(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, BoardProvider board) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _isEditingTitle
                ? TextField(
                    controller: _titleCtrl,
                    autofocus: true,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                    ),
                    onSubmitted: (v) {
                      if (v.trim().isNotEmpty) {
                        board.renameColumn(widget.column.id, v.trim());
                      }
                      setState(() => _isEditingTitle = false);
                    },
                  )
                : GestureDetector(
                    onDoubleTap: () => setState(() => _isEditingTitle = true),
                    child: Text(
                      widget.column.title,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                  ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: _color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${widget.column.tasks.length}',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _color),
            ),
          ),
          const SizedBox(width: 4),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, size: 18, color: _color),
            onSelected: (v) {
              if (v == 'rename') setState(() => _isEditingTitle = true);
              if (v == 'delete') _confirmDelete(context);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'rename', child: Text('Переименовать')),
              PopupMenuItem(
                value: 'delete',
                child: Text('Удалить', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList(BuildContext context, BoardProvider board, List<Task> tasks) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      itemCount: tasks.length,
      itemBuilder: (context, i) {
        final task = tasks[i];
        return Draggable<Map<String, String>>(
          data: {'fromColumnId': widget.column.id, 'taskId': task.id},
          feedback: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 276,
              child: TaskCard(
                task: task,
                columnId: widget.column.id,
                onDelete: () {},
                onEdit: () {},
              ),
            ),
          ),
          childWhenDragging: Opacity(
            opacity: 0.3,
            child: TaskCard(
              task: task,
              columnId: widget.column.id,
              onDelete: () {},
              onEdit: () {},
            ),
          ),
          child: DragTarget<Map<String, String>>(
            onAcceptWithDetails: (details) {
              final d = details.data;
              board.moveTask(
                fromColumnId: d['fromColumnId']!,
                toColumnId: widget.column.id,
                taskId: d['taskId']!,
                toIndex: i,
              );
            },
            builder: (_, __, ___) => TaskCard(
              task: task,
              columnId: widget.column.id,
              onDelete: () => board.removeTask(widget.column.id, task.id),
              onEdit: () => _openEditDialog(context, task),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAddButton() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SizedBox(
        width: double.infinity,
        child: TextButton.icon(
          onPressed: () => _openAddDialog(context),
          icon: Icon(Icons.add, color: _color),
          label: Text('Добавить задачу', style: TextStyle(color: _color)),
          style: TextButton.styleFrom(
            backgroundColor: _color.withOpacity(0.08),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
    );
  }
}
