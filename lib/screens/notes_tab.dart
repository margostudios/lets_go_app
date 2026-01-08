import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_provider.dart';
import '../widgets/note_item_widget.dart';
import '../widgets/add_note_dialog.dart';

class NotesTab extends StatelessWidget {
  const NotesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return Stack(
          children: [
            provider.notes.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Text(
                        'No notes yet\nTap + to capture your thoughts',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: provider.notes.length + 1, // +1 for bottom padding
                    itemBuilder: (context, index) {
                      if (index == provider.notes.length) {
                        return const SizedBox(height: 80);
                      }
                      return NoteItemWidget(note: provider.notes[index]);
                    },
                  ),
            Positioned(
              right: 20,
              bottom: 20,
              child: FloatingActionButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => const AddNoteDialog(),
                  );
                },
                child: const Icon(Icons.add, size: 28),
              ),
            ),
          ],
        );
      },
    );
  }
}
