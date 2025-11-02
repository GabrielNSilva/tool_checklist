import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tool_checklist.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE SERVICO (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        descricao TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE FERRAMENTA (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE SERVICO_FERRAMENTA (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        servico_id INTEGER NOT NULL,
        ferramenta_id INTEGER NOT NULL,
        FOREIGN KEY (servico_id) REFERENCES SERVICO(id) ON DELETE CASCADE,
        FOREIGN KEY (ferramenta_id) REFERENCES FERRAMENTA(id) ON DELETE CASCADE,
        UNIQUE(servico_id, ferramenta_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE CHECKLIST (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        data_criacao TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE CHECKLIST_FERRAMENTA (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        checklist_id INTEGER NOT NULL,
        ferramenta_id INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'pendente',
        FOREIGN KEY (checklist_id) REFERENCES CHECKLIST(id) ON DELETE CASCADE,
        FOREIGN KEY (ferramenta_id) REFERENCES FERRAMENTA(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}

