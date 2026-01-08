import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/affirmation.dart';
import '../services/app_provider.dart';

class EditAffirmationDialog extends StatefulWidget {
  final Affirmation affirmation;

  const EditAffirmationDialog({super.key, required this.affirmation});

  @override
  State<EditAffirmationDialog> createState() => _EditAffirmationDialogState();
}

class _EditAffirmationDialogState extends State<EditAffirmationDialog> {
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.affirmation.text);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Affirmation'),
      content: TextField(
        controller: _textController,
        decoration: const InputDecoration(
          hintText: 'Edit your affirmation...',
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
    
    final updatedAffirmation = widget.affirmation.copyWith(
      text: _textController.text.trim(),
      updatedAt: DateTime.now(),
    );

    provider.updateAffirmation(updatedAffirmation);
    Navigator.pop(context);
  }
}
