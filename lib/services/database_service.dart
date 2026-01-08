import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';
import '../models/note.dart';
import '../models/affirmation.dart';
import '../models/daily_entry.dart';

class DatabaseService {
  static Database? _database;
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'lets_go.db');
    
    return await openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks(
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            isCompleted INTEGER NOT NULL,
            type TEXT NOT NULL,
            section TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            completedAt TEXT,
            frequency TEXT,
            nextDueDate TEXT,
            syncToCalendar INTEGER NOT NULL
          )
        ''');
        
        await db.execute('''
          CREATE TABLE notes(
            id TEXT PRIMARY KEY,
            title TEXT,
            content TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL
          )
        ''');
        
        await db.execute('''
          CREATE TABLE completed_tasks_history(
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            completedAt TEXT NOT NULL,
            type TEXT NOT NULL
          )
        ''');
        
        await db.execute('''
          CREATE TABLE affirmations(
            id TEXT PRIMARY KEY,
            text TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL,
            isDefault INTEGER NOT NULL
          )
        ''');
        
        await db.execute('''
          CREATE TABLE daily_entries(
            id TEXT PRIMARY KEY,
            date TEXT NOT NULL,
            brags TEXT NOT NULL,
            gratitudes TEXT NOT NULL,
            celebrations TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL,
            UNIQUE(date)
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE affirmations(
              id TEXT PRIMARY KEY,
              text TEXT NOT NULL,
              createdAt TEXT NOT NULL,
              updatedAt TEXT NOT NULL,
              isDefault INTEGER NOT NULL
            )
          ''');
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE notes ADD COLUMN title TEXT');
          
          await db.execute('''
            CREATE TABLE daily_entries(
              id TEXT PRIMARY KEY,
              date TEXT NOT NULL,
              brags TEXT NOT NULL,
              gratitudes TEXT NOT NULL,
              celebrations TEXT NOT NULL,
              createdAt TEXT NOT NULL,
              updatedAt TEXT NOT NULL,
              UNIQUE(date)
            )
          ''');
        }
      },
    );
  }

  // Task operations
  Future<void> insertTask(Task task) async {
    final db = await database;
    await db.insert('tasks', task.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Task>> getTasks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tasks');
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  Future<void> updateTask(Task task) async {
    final db = await database;
    await db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
  }

  Future<void> deleteTask(String id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> searchTasks(String query) async {
    final db = await database;
    
    final currentTasks = await db.query(
      'tasks',
      where: 'title LIKE ?',
      whereArgs: ['%$query%'],
    );
    
    final completedTasks = await db.query(
      'completed_tasks_history',
      where: 'title LIKE ?',
      whereArgs: ['%$query%'],
    );
    
    return [...currentTasks, ...completedTasks];
  }

  Future<List<Map<String, dynamic>>> getCompletedHistory({int limit = 50}) async {
    final db = await database;
    return await db.query(
      'completed_tasks_history',
      orderBy: 'completedAt DESC',
      limit: limit,
    );
  }

  // Note operations
  Future<void> insertNote(Note note) async {
    final db = await database;
    await db.insert('notes', note.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Note>> getNotes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('notes', orderBy: 'updatedAt DESC');
    return List.generate(maps.length, (i) => Note.fromMap(maps[i]));
  }

  Future<void> updateNote(Note note) async {
    final db = await database;
    await db.update('notes', note.toMap(), where: 'id = ?', whereArgs: [note.id]);
  }

  Future<void> deleteNote(String id) async {
    final db = await database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  // Affirmation operations
  Future<void> insertAffirmation(Affirmation affirmation) async {
    final db = await database;
    await db.insert('affirmations', affirmation.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Affirmation>> getAffirmations() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('affirmations', orderBy: 'createdAt ASC');
    return List.generate(maps.length, (i) => Affirmation.fromMap(maps[i]));
  }

  Future<void> updateAffirmation(Affirmation affirmation) async {
    final db = await database;
    await db.update('affirmations', affirmation.toMap(), where: 'id = ?', whereArgs: [affirmation.id]);
  }

  Future<void> deleteAffirmation(String id) async {
    final db = await database;
    await db.delete('affirmations', where: 'id = ?', whereArgs: [id]);
  }

  // Daily Entry operations
  Future<void> insertDailyEntry(DailyEntry entry) async {
    final db = await database;
    await db.insert('daily_entries', entry.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<DailyEntry?> getTodaysDailyEntry() async {
    final db = await database;
    final today = DateTime.now();
    final dateKey = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    
    final List<Map<String, dynamic>> maps = await db.query(
      'daily_entries',
      where: 'date = ?',
      whereArgs: [dateKey],
    );
    
    if (maps.isEmpty) return null;
    return DailyEntry.fromMap(maps.first);
  }

  Future<void> updateDailyEntry(DailyEntry entry) async {
    final db = await database;
    await db.update('daily_entries', entry.toMap(), where: 'id = ?', whereArgs: [entry.id]);
  }

  Future<List<DailyEntry>> getDailyEntriesHistory({int limit = 30}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'daily_entries',
      orderBy: 'date DESC',
      limit: limit,
    );
    return List.generate(maps.length, (i) => DailyEntry.fromMap(maps[i]));
  }
}
