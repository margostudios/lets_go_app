import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/app_provider.dart';
import '../services/subscription_service.dart';
import 'now_later_tab.dart';
import 'notes_tab.dart';
import 'the_daily_tab.dart';
import 'affirmations_tab.dart';
import 'search_screen.dart';
import 'completed_history_screen.dart';
import 'sign_in_screen.dart';
import '../widgets/locked_content.dart';
import 'package:share_plus/share_plus.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final SubscriptionService _subscriptionService = SubscriptionService();
  int _currentIndex = 0;
  bool _isPremium = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentIndex = _tabController.index;
      });
      
      // If user taps a locked tab, show sign in
      if (_currentIndex > 0 && !_isPremium) {
        _showSignIn();
        // Reset to first tab
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) {
            _tabController.index = 0;
          }
        });
      }
    });
    _checkPremiumStatus();
  }

  Future<void> _checkPremiumStatus() async {
    final isPremium = await _subscriptionService.isPremiumUser();
    setState(() {
      _isPremium = isPremium;
    });
  }

  Future<void> _showSignIn() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SignInScreen()),
    );
    
    if (result == true) {
      _checkPremiumStatus();
    }
  }

 Future<void> _openAccountManagement() async {
  const url = 'https://margo-studios.web.app/letsgo.html';
  try {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } else {
      print('Could not launch $url');
    }
  } catch (e) {
    print('Error launching URL: $e');
  }
}

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _shareContent() {
    final provider = Provider.of<AppProvider>(context, listen: false);
    String content = '';

    if (_currentIndex == 0) {
      // Share Tasks
      content = 'My Tasks:\n\n';
      content += 'NOW:\n';
      for (var task in provider.nowTasks) {
        content += '${task.isCompleted ? "✓" : "○"} ${task.title}\n';
      }
      content += '\nLATER:\n';
      for (var task in provider.laterTasks) {
        content += '${task.isCompleted ? "✓" : "○"} ${task.title}\n';
      }
    } else if (_currentIndex == 1) {
      // Share Notes
      content = 'My Notes:\n\n';
      for (var note in provider.notes) {
        if (note.title != null && note.title!.isNotEmpty) {
          content += '${note.title}\n';
        }
        content += '${note.content}\n\n---\n\n';
      }
    } else if (_currentIndex == 2) {
      // Share The Daily
      final daily = provider.todaysDailyEntry;
      if (daily != null) {
        content = 'My Daily Reflection:\n\n';
        if (daily.brags.isNotEmpty) {
          content += 'BRAGS:\n';
          for (var brag in daily.brags) {
            content += '• $brag\n';
          }
          content += '\n';
        }
        if (daily.gratitudes.isNotEmpty) {
          content += 'GRATITUDES:\n';
          for (var gratitude in daily.gratitudes) {
            content += '• $gratitude\n';
          }
          content += '\n';
        }
        if (daily.celebrations.isNotEmpty) {
          content += 'CELEBRATIONS:\n';
          for (var celebration in daily.celebrations) {
            content += '• $celebration\n';
          }
        }
      } else {
        content = 'No daily reflections yet today!';
      }
    } else {
      // Share Affirmations
      content = 'My Affirmations:\n\n';
      for (var affirmation in provider.affirmations) {
        content += '• ${affirmation.text}\n\n';
      }
    }

    Share.share(content);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SearchScreen()),
            );
          },
        ),
        title: const Text('Let\'s Go'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CompletedHistoryScreen()),
              );
            },
          ),
          TextButton(
            onPressed: _isPremium ? _openAccountManagement : _showSignIn,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.white.withOpacity(0.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Account',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
                if (_isPremium) ...[
                  const SizedBox(width: 4),
                  const Text('✓', style: TextStyle(fontSize: 11)),
                ],
              ],
            ),
          ),
          TextButton(
            onPressed: _shareContent,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.white.withOpacity(0.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text('Share'),
          ),
          const SizedBox(width: 16),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 2,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
          tabs: [
            const Tab(text: 'Tasks'),
            Tab(
              child: Opacity(
                opacity: _isPremium ? 1.0 : 0.5,
                child: const Text('Notes'),
              ),
            ),
            Tab(
              child: Opacity(
                opacity: _isPremium ? 1.0 : 0.5,
                child: const Text('The Daily'),
              ),
            ),
            Tab(
              child: Opacity(
                opacity: _isPremium ? 1.0 : 0.5,
                child: const Text('Affirmations'),
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        physics: const NeverScrollableScrollPhysics(), // Disable swipe
        children: [
          const NowLaterTab(),
          _isPremium ? const NotesTab() : const LockedContent(featureName: 'Notes'),
          _isPremium ? const TheDailyTab() : const LockedContent(featureName: 'The Daily'),
          _isPremium ? const AffirmationsTab() : const LockedContent(featureName: 'Affirmations'),
        ],
      ),
    );
  }
}
