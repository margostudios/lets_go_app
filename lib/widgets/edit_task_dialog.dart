import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../services/app_provider.dart';
import '../services/calendar_service.dart';

class EditTaskDialog extends StatefulWidget {
  final Task task;

  const EditTaskDialog({super.key, required this.task});

  @override
  State<EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends State<EditTaskDialog> {
  late TextEditingController _titleController;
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
    _titleController = TextEditingController(text: widget.task.title);
    _selectedFrequency = widget.task.frequency;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Task'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              hintText: 'Task name',
              border: OutlineInputBorder(),
            ),
            maxLines: null,
          ),
          if (widget.task.type == TaskType.recurring) ...[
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
    
    DateTime? nextDueDate = widget.task.nextDueDate;
    if (widget.task.type == TaskType.recurring && 
        _selectedFrequency != null && 
        _selectedFrequency != widget.task.frequency) {
      nextDueDate = _calendarService.getNextDueDate(_selectedFrequency!, DateTime.now());
    }

    final updatedTask = widget.task.copyWith(
      title: _titleController.text.trim(),
      frequency: _selectedFrequency,
      nextDueDate: nextDueDate,
    );

    provider.updateTask(updatedTask);
    Navigator.pop(context);
  }
}
