import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskDialog extends StatefulWidget {
  final Task? task;
  final String columnId;
  final List<String> columnIds;
  final List<String> columnTitles;

  const TaskDialog({
    super.key,
    this.task,
    required this.columnId,
    required this.columnIds,
    required this.columnTitles,
  });

  @override
  State<TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<TaskDialog> {
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  late TaskPriority _priority;
  late String _selectedColumnId;
  bool _titleEmpty = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.task?.title ?? '');
    _descCtrl = TextEditingController(text: widget.task?.description ?? '');
    _priority = widget.task?.priority ?? TaskPriority.medium;
    _selectedColumnId = widget.columnId;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_titleCtrl.text.trim().isEmpty) {
      setState(() => _titleEmpty = true);
      return;
    }
    Navigator.pop(context, {
      'task': Task(
        id: widget.task?.id,
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        priority: _priority,
        createdAt: widget.task?.createdAt,
      ),
      'columnId': _selectedColumnId,
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit task' : 'New task'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleCtrl,
              autofocus: true,
              onChanged: (_) {
                if (_titleEmpty) setState(() => _titleEmpty = false);
              },
              decoration: InputDecoration(
                labelText: 'Title',
                border: const OutlineInputBorder(),
                errorText: _titleEmpty ? 'Required' : null,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<TaskPriority>(
              initialValue: _priority,
              decoration: const InputDecoration(
                labelText: 'Priority',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: TaskPriority.low, child: Text('Low')),
                DropdownMenuItem(value: TaskPriority.medium, child: Text('Medium')),
                DropdownMenuItem(value: TaskPriority.high, child: Text('High')),
              ],
              onChanged: (v) => setState(() => _priority = v!),
            ),
            if (isEditing) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedColumnId,
                decoration: const InputDecoration(
                  labelText: 'Column',
                  border: OutlineInputBorder(),
                ),
                items: List.generate(
                  widget.columnIds.length,
                  (i) => DropdownMenuItem(
                    value: widget.columnIds[i],
                    child: Text(widget.columnTitles[i]),
                  ),
                ),
                onChanged: (v) => setState(() => _selectedColumnId = v!),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEditing ? 'Save' : 'Create'),
        ),
      ],
    );
  }
}
