import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/feedback_entry.dart';

class DatabaseService {
  DatabaseService({
    DatabaseFactory? databaseFactory,
    String? customDbPath,
  }) : this._(databaseFactory, customDbPath);

  DatabaseService._(this._databaseFactory, this._customDbPath);

  final DatabaseFactory? _databaseFactory;
  final String? _customDbPath;

  static const String _dbName = 'remoteward_feedback.db';
  static const String _tableName = 'feedback_entries';

  Database? _database;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _openDatabase();
    return _database!;
  }

  Future<Database> _openDatabase() async {
    final factory = _databaseFactory ?? databaseFactory;
    final path = _customDbPath ?? p.join(await getDatabasesPath(), _dbName);

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $_tableName (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              device_owner_name TEXT NOT NULL,
              device_owner_email TEXT NOT NULL,
              user_name TEXT NOT NULL,
              user_email TEXT NOT NULL,
              user_contact TEXT NOT NULL,
              bug_title TEXT NOT NULL,
              bug_description TEXT NOT NULL,
              bug_severity TEXT NOT NULL,
              user_device TEXT NOT NULL,
              media_links TEXT NOT NULL,
              created_at TEXT NOT NULL
            )
          ''');
        },
      ),
    );
  }

  Future<int> insertFeedback(FeedbackEntry entry) async {
    final db = await database;
    return db.insert(
      _tableName,
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FeedbackEntry>> getAllFeedback() async {
    final db = await database;
    final rows = await db.query(
      _tableName,
      orderBy: 'created_at DESC',
    );
    return rows.map(FeedbackEntry.fromMap).toList();
  }

  Future<int> getFeedbackCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) AS count FROM $_tableName');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> clearAllFeedback() async {
    final db = await database;
    await db.delete(_tableName);
  }

  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}
