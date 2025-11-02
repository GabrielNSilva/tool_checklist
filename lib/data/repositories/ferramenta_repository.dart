import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../models/ferramenta.dart';

class FerramentaRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insert(Ferramenta ferramenta) async {
    final db = await _dbHelper.database;
    return await db.insert(
      'FERRAMENTA',
      ferramenta.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Ferramenta>> getAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('FERRAMENTA', orderBy: 'nome ASC');
    return List.generate(maps.length, (i) => Ferramenta.fromMap(maps[i]));
  }

  Future<Ferramenta?> getById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'FERRAMENTA',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Ferramenta.fromMap(maps.first);
  }

  Future<Ferramenta?> getByNome(String nome) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'FERRAMENTA',
      where: 'nome = ?',
      whereArgs: [nome],
    );
    if (maps.isEmpty) return null;
    return Ferramenta.fromMap(maps.first);
  }

  Future<int> update(Ferramenta ferramenta) async {
    final db = await _dbHelper.database;
    return await db.update(
      'FERRAMENTA',
      ferramenta.toMap(),
      where: 'id = ?',
      whereArgs: [ferramenta.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'FERRAMENTA',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Ferramenta>> search(String query) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'FERRAMENTA',
      where: 'nome LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'nome ASC',
    );
    return List.generate(maps.length, (i) => Ferramenta.fromMap(maps[i]));
  }
}

