import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/affirmation.dart';
import '../services/app_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'edit_affirmation_dialog.dart';

class AffirmationItemWidget extends StatelessWidget {
  final Affirmation affirmation;

  const AffirmationItemWidget({super.key, required this.affirmation});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => EditAffirmationDialog(affirmation: affirmation),
        );
      },
      onLongPress: () => _showContextMenu(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF0F9FF), Color(0xFFE0F2FE)],
          ),
          border: Border.all(color: const Color(0xFFBAE6FD)),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6366F1).withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          affirmation.text,
          style: const TextStyle(
            fontSize: 16,
            height: 1.6,
            color: Color(0xFF0C4A6E),
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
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
      builder: (context) => _ContextMenu(affirmation: affirmation),
    );
  }
}

class _ContextMenu extends StatelessWidget {
  final Affirmation affirmation;

  const _ContextMenu({required this.affirmation});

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
            icon: Icons.edit,
            title: 'Edit Affirmation',
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => EditAffirmationDialog(affirmation: affirmation),
              );
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.share,
            title: 'Share Affirmation',
            onTap: () {
              Navigator.pop(context);
              Share.share(affirmation.text);
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.delete,
            title: 'Delete Affirmation',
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
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isDestructive ? const Color(0xFFDC2626) : const Color(0xFF374151),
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
        title: const Text('Delete Affirmation'),
        content: const Text('Are you sure you want to delete this affirmation?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteAffirmation(affirmation.id);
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
