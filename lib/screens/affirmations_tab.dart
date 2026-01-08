import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_provider.dart';
import '../widgets/affirmation_item_widget.dart';
import '../widgets/add_affirmation_dialog.dart';

class AffirmationsTab extends StatelessWidget {
  const AffirmationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return Stack(
          children: [
            provider.affirmations.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Text(
                        'No affirmations yet\nTap + to add an affirmation',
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
                    itemCount: provider.affirmations.length + 1, // +1 for bottom padding
                    itemBuilder: (context, index) {
                      if (index == provider.affirmations.length) {
                        return const SizedBox(height: 80);
                      }
                      return AffirmationItemWidget(
                        affirmation: provider.affirmations[index],
                      );
                    },
                  ),
            Positioned(
              right: 20,
              bottom: 20,
              child: FloatingActionButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => const AddAffirmationDialog(),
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
