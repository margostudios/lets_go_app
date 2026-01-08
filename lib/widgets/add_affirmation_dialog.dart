import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/affirmation.dart';
import '../services/app_provider.dart';

class AddAffirmationDialog extends StatefulWidget {
  const AddAffirmationDialog({super.key});

  @override
  State<AddAffirmationDialog> createState() => _AddAffirmationDialogState();
}

class _AddAffirmationDialogState extends State<AddAffirmationDialog> {
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Affirmation'),
      content: TextField(
        controller: _textController,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'Write your affirmation...',
          border: OutlineInputBorder(),
        ),
        maxLines: 3,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _saveAffirmation,
          child: const Text('Save'),
        ),
      ],
    );
  }

  void _saveAffirmation() {
    if (_textController.text.trim().isEmpty) return;

    final provider = Provider.of<AppProvider>(context, listen: false);
    final now = DateTime.now();
    
    final affirmation = Affirmation(
      id: now.millisecondsSinceEpoch.toString(),
      text: _textController.text.trim(),
      createdAt: now,
      updatedAt: now,
      isDefault: false,
    );

    provider.addAffirmation(affirmation);
    Navigator.pop(context);
  }
}
