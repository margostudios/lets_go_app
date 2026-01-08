import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../services/app_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'edit_task_dialog.dart';

class TaskItemWidget extends StatelessWidget {
  final Task task;

  const TaskItemWidget({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => _showContextMenu(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () {
                final provider = Provider.of<AppProvider>(context, listen: false);
                provider.toggleTaskComplete(task.id);
              },
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: task.isCompleted ? const Color(0xFF6366F1) : Colors.transparent,
                  border: Border.all(
                    color: task.isCompleted ? const Color(0xFF6366F1) : const Color(0xFFD1D5DB),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: task.isCompleted
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                task.title,
                style: TextStyle(
                  fontSize: 15,
                  color: task.isCompleted ? const Color(0xFF9CA3AF) : const Color(0xFF374151),
                  decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showContextMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _ContextMenu(task: task),
    );
  }
}

class _ContextMenu extends StatelessWidget {
  final Task task;

  const _ContextMenu({required this.task});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context, listen: false);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildMenuItem(
            context,
            icon: Icons.calendar_today,
            title: 'Add to Calendar',
            subtitle: 'Sync with Google Calendar',
            onTap: () async {
              Navigator.pop(context);
              final success = await provider.addTaskToCalendar(task);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success
                        ? 'Added to calendar'
                        : 'Failed to add to calendar'),
                  ),
                );
              }
            },
          ),
          if (task.type == TaskType.oneTime) ...[
            _buildMenuItem(
              context,
              icon: task.section == TaskSection.now ? Icons.arrow_forward : Icons.arrow_back,
              title: task.section == TaskSection.now ? 'Move to Later' : 'Move to Now',
              onTap: () {
                Navigator.pop(context);
                provider.moveTask(
                  task.id,
                  task.section == TaskSection.now ? TaskSection.later : TaskSection.now,
                );
              },
            ),
          ],
          _buildMenuItem(
            context,
            icon: Icons.edit,
            title: 'Edit Task',
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => EditTaskDialog(task: task),
              );
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.share,
            title: 'Share Task',
            onTap: () {
              Navigator.pop(context);
              Share.share(task.title);
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.delete,
            title: 'Delete Task',
            isDestructive: true,
            onTap: () {
              Navigator.pop(context);
              _showDeleteConfirmation(context, provider);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Icon(
              icon,
              size: 24,
              color: isDestructive ? const Color(0xFFDC2626) : const Color(0xFF374151),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: isDestructive ? const Color(0xFFDC2626) : const Color(0xFF374151),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteTask(task.id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFDC2626),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
