import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../models/note.dart';
import '../models/affirmation.dart';
import '../models/daily_entry.dart';
import '../services/database_service.dart';
import '../services/calendar_service.dart';
import '../data/affirmation_templates.dart';

class AppProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final CalendarService _calendarService = CalendarService();

  List<Task> _tasks = [];
  List<Note> _notes = [];
  List<Affirmation> _affirmations = [];
  DailyEntry? _todaysDailyEntry;
  String _mindTrashText = ''; // Temporary, never saved
  bool _isLoading = false;

  List<Task> get tasks => _tasks;
  List<Note> get notes => _notes;
  List<Affirmation> get affirmations => _affirmations;
  DailyEntry? get todaysDailyEntry => _todaysDailyEntry;
  String get mindTrashText => _mindTrashText;
  bool get isLoading => _isLoading;

  List<Task> get nowTasks => _tasks
      .where((task) => task.section == TaskSection.now && task.type == TaskType.oneTime)
      .toList();

  List<Task> get laterTasks => _tasks
      .where((task) => task.section == TaskSection.later && task.type == TaskType.oneTime)
      .toList();

  int get completedTodayCount {
    final today = DateTime.now();
    return _tasks.where((task) {
      if (!task.isCompleted || task.completedAt == null) return false;
      final completedDate = task.completedAt!;
      return completedDate.year == today.year &&
          completedDate.month == today.month &&
          completedDate.day == today.day;
    }).length;
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    // Archive completed tasks from previous days
    await _archiveOldCompletedTasks();

    _tasks = await _databaseService.getTasks();
    _notes = await _databaseService.getNotes();
    _affirmations = await _databaseService.getAffirmations();
    _todaysDailyEntry = await _databaseService.getTodaysDailyEntry();

    // Initialize default affirmations if none exist
    if (_affirmations.isEmpty) {
      await _initializeDefaultAffirmations();
      _affirmations = await _databaseService.getAffirmations();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _initializeDefaultAffirmations() async {
    final templates = AffirmationTemplates.getDefaultAffirmations();
    final now = DateTime.now();
    
    for (int i = 0; i < templates.length; i++) {
      final affirmation = Affirmation(
        id: 'default_$i',
        text: templates[i].text,
        createdAt: now,
        updatedAt: now,
        isDefault: true,
      );
      await _databaseService.insertAffirmation(affirmation);
    }
  }

  Future<void> _archiveOldCompletedTasks() async {
    final allTasks = await _databaseService.getTasks();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (var task in allTasks) {
      if (task.isCompleted && task.completedAt != null) {
        final completedDate = task.completedAt!;
        final completedDay = DateTime(completedDate.year, completedDate.month, completedDate.day);
        
        // If task was completed before today, archive it
        if (completedDay.isBefore(today)) {
          // Add to history
          await _databaseService.database.then((db) async {
            await db.insert('completed_tasks_history', {
              'id': '${task.id}_${task.completedAt!.toIso8601String()}',
              'title': task.title,
              'completedAt': task.completedAt!.toIso8601String(),
              'type': task.type.toString(),
            });
          });
          
          // Delete the completed task
          await _databaseService.deleteTask(task.id);
        }
      }
    }
  }

  Future<void> addTask(Task task) async {
    await _databaseService.insertTask(task);
    _tasks.add(task);
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await _databaseService.updateTask(task);
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    await _databaseService.deleteTask(id);
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  Future<void> moveTask(String id, TaskSection newSection) async {
    final task = _tasks.firstWhere((t) => t.id == id);
    final updatedTask = task.copyWith(section: newSection);
    await updateTask(updatedTask);
  }

  Future<void> toggleTaskComplete(String id) async {
    final task = _tasks.firstWhere((t) => t.id == id);
    final updatedTask = task.copyWith(
      isCompleted: !task.isCompleted,
      completedAt: !task.isCompleted ? DateTime.now() : null,
    );
    await updateTask(updatedTask);
  }

  Future<bool> addTaskToCalendar(Task task) async {
    return await _calendarService.addTaskToCalendar(task);
  }

  Future<void> addNote(Note note) async {
    await _databaseService.insertNote(note);
    _notes.add(note);
    notifyListeners();
  }

  Future<void> updateNote(Note note) async {
    await _databaseService.updateNote(note);
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _notes[index] = note;
      notifyListeners();
    }
  }

  Future<void> deleteNote(String id) async {
    await _databaseService.deleteNote(id);
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
  }

  Future<List<Map<String, dynamic>>> searchTasks(String query) async {
    return await _databaseService.searchTasks(query);
  }

  Future<List<Map<String, dynamic>>> getCompletedHistory({int limit = 50}) async {
    return await _databaseService.getCompletedHistory(limit: limit);
  }

  Future<void> addAffirmation(Affirmation affirmation) async {
    await _databaseService.insertAffirmation(affirmation);
    _affirmations.add(affirmation);
    notifyListeners();
  }

  Future<void> updateAffirmation(Affirmation affirmation) async {
    await _databaseService.updateAffirmation(affirmation);
    final index = _affirmations.indexWhere((a) => a.id == affirmation.id);
    if (index != -1) {
      _affirmations[index] = affirmation;
      notifyListeners();
    }
  }

  Future<void> deleteAffirmation(String id) async {
    await _databaseService.deleteAffirmation(id);
    _affirmations.removeWhere((affirmation) => affirmation.id == id);
    notifyListeners();
  }

  // Daily Entry operations
  void updateMindTrash(String text) {
    _mindTrashText = text;
    notifyListeners();
  }

  void throwAwayMindTrash() {
    _mindTrashText = '';
    notifyListeners();
  }

  Future<void> addReflection(String type, String text) async {
    final now = DateTime.now();
    final dateKey = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    
    if (_todaysDailyEntry == null) {
      // Create new entry
      _todaysDailyEntry = DailyEntry(
        id: dateKey,
        date: now,
        brags: type == 'brag' ? [text] : [],
        gratitudes: type == 'gratitude' ? [text] : [],
        celebrations: type == 'celebration' ? [text] : [],
        createdAt: now,
        updatedAt: now,
      );
      await _databaseService.insertDailyEntry(_todaysDailyEntry!);
    } else {
      // Update existing entry
      List<String> newBrags = List.from(_todaysDailyEntry!.brags);
      List<String> newGratitudes = List.from(_todaysDailyEntry!.gratitudes);
      List<String> newCelebrations = List.from(_todaysDailyEntry!.celebrations);
      
      if (type == 'brag') newBrags.add(text);
      if (type == 'gratitude') newGratitudes.add(text);
      if (type == 'celebration') newCelebrations.add(text);
      
      _todaysDailyEntry = _todaysDailyEntry!.copyWith(
        brags: newBrags,
        gratitudes: newGratitudes,
        celebrations: newCelebrations,
        updatedAt: now,
      );
      await _databaseService.updateDailyEntry(_todaysDailyEntry!);
    }
    notifyListeners();
  }

  Future<void> deleteReflection(String type, int index) async {
    if (_todaysDailyEntry == null) return;
    
    List<String> newBrags = List.from(_todaysDailyEntry!.brags);
    List<String> newGratitudes = List.from(_todaysDailyEntry!.gratitudes);
    List<String> newCelebrations = List.from(_todaysDailyEntry!.celebrations);
    
    if (type == 'brag' && index < newBrags.length) newBrags.removeAt(index);
    if (type == 'gratitude' && index < newGratitudes.length) newGratitudes.removeAt(index);
    if (type == 'celebration' && index < newCelebrations.length) newCelebrations.removeAt(index);
    
    _todaysDailyEntry = _todaysDailyEntry!.copyWith(
      brags: newBrags,
      gratitudes: newGratitudes,
      celebrations: newCelebrations,
      updatedAt: DateTime.now(),
    );
    await _databaseService.updateDailyEntry(_todaysDailyEntry!);
    notifyListeners();
  }

  Future<List<DailyEntry>> getDailyHistory() async {
    return await _databaseService.getDailyEntriesHistory();
  }

  bool isEvening() {
    final now = DateTime.now();
    return now.hour >= 17; // 5 PM or later
  }
}
