import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_provider.dart';
import '../models/task.dart';
import '../widgets/task_item_widget.dart';
import '../widgets/add_task_dialog.dart';

class NowLaterTab extends StatelessWidget {
  const NowLaterTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Now Section
                Row(
                  children: [
                    const Text(
                      'Now',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1FAE5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${provider.completedTodayCount} done today',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF065F46),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (provider.nowTasks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        'No tasks right now\nTap + to add a task',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                else
                  ...provider.nowTasks.map((task) => TaskItemWidget(task: task)),
                
                const SizedBox(height: 24),
                
                // Later Section
                const Text(
                  'Later',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 12),
                if (provider.laterTasks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        'No tasks for later',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                else
                  ...provider.laterTasks.map((task) => TaskItemWidget(task: task)),
                
                const SizedBox(height: 80),
              ],
            ),
            Positioned(
              right: 20,
              bottom: 20,
              child: FloatingActionButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => const AddTaskDialog(
                      initialSection: TaskSection.now,
                      taskType: TaskType.oneTime,
                    ),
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
