import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../services/app_provider.dart';
import '../services/calendar_service.dart';

class AddTaskDialog extends StatefulWidget {
  final TaskSection initialSection;
  final TaskType taskType;

  const AddTaskDialog({
    super.key,
    required this.initialSection,
    required this.taskType,
  });

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final TextEditingController _titleController = TextEditingController();
  String? _selectedFrequency;
  final CalendarService _calendarService = CalendarService();

  final List<Map<String, String>> _frequencies = [
    {'value': 'daily', 'label': 'Daily'},
    {'value': 'weekly', 'label': 'Weekly'},
    {'value': 'biweekly', 'label': 'Biweekly'},
    {'value': 'monthly', 'label': 'Monthly'},
    {'value': 'every_3_months', 'label': 'Every 3 months'},
    {'value': 'every_6_months', 'label': 'Every 6 months'},
    {'value': 'yearly', 'label': 'Yearly'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.taskType == TaskType.recurring) {
      _selectedFrequency = 'weekly';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.taskType == TaskType.recurring ? 'Create Custom Task' : 'Add Task'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Task name',
              border: OutlineInputBorder(),
            ),
            maxLines: null,
          ),
          if (widget.taskType == TaskType.recurring) ...[
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedFrequency,
              decoration: const InputDecoration(
                labelText: 'Frequency',
                border: OutlineInputBorder(),
              ),
              items: _frequencies.map((freq) {
                return DropdownMenuItem(
                  value: freq['value'],
                  child: Text(freq['label']!),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedFrequency = value;
                });
              },
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _saveTask,
          child: const Text('Save'),
        ),
      ],
    );
  }

  void _saveTask() {
    if (_titleController.text.trim().isEmpty) return;

    final provider = Provider.of<AppProvider>(context, listen: false);
    
    DateTime? nextDueDate;
    if (widget.taskType == TaskType.recurring && _selectedFrequency != null) {
      nextDueDate = _calendarService.getNextDueDate(_selectedFrequency!, DateTime.now());
    }

    final task = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      type: widget.taskType,
      section: widget.initialSection,
      createdAt: DateTime.now(),
      frequency: widget.taskType == TaskType.recurring ? _selectedFrequency : null,
      nextDueDate: nextDueDate,
    );

    provider.addTask(task);
    Navigator.pop(context);
  }
}
