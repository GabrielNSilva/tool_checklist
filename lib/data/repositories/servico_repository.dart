import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../models/servico.dart';
import '../models/ferramenta.dart';

class ServicoRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> insert(Servico servico) async {
    final db = await _dbHelper.database;
    return await db.insert('SERVICO', servico.toMap());
  }

  Future<List<Servico>> getAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('SERVICO', orderBy: 'nome ASC');
    return List.generate(maps.length, (i) => Servico.fromMap(maps[i]));
  }

  Future<Servico?> getById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'SERVICO',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Servico.fromMap(maps.first);
  }

  Future<int> update(Servico servico) async {
    final db = await _dbHelper.database;
    return await db.update(
      'SERVICO',
      servico.toMap(),
      where: 'id = ?',
      whereArgs: [servico.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'SERVICO',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> addFerramenta(int servicoId, int ferramentaId) async {
    final db = await _dbHelper.database;
    await db.insert(
      'SERVICO_FERRAMENTA',
      {
        'servico_id': servicoId,
        'ferramenta_id': ferramentaId,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeFerramenta(int servicoId, int ferramentaId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'SERVICO_FERRAMENTA',
      where: 'servico_id = ? AND ferramenta_id = ?',
      whereArgs: [servicoId, ferramentaId],
    );
  }

  Future<List<Ferramenta>> getFerramentas(int servicoId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT f.* FROM FERRAMENTA f
      INNER JOIN SERVICO_FERRAMENTA sf ON f.id = sf.ferramenta_id
      WHERE sf.servico_id = ?
      ORDER BY f.nome ASC
    ''', [servicoId]);
    return List.generate(maps.length, (i) => Ferramenta.fromMap(maps[i]));
  }

  Future<void> setFerramentas(int servicoId, List<int> ferramentaIds) async {
    final db = await _dbHelper.database;
    
    // Remove todas as ferramentas associadas
    await db.delete(
      'SERVICO_FERRAMENTA',
      where: 'servico_id = ?',
      whereArgs: [servicoId],
    );

    // Adiciona as novas ferramentas
    for (final ferramentaId in ferramentaIds) {
      await db.insert(
        'SERVICO_FERRAMENTA',
        {
          'servico_id': servicoId,
          'ferramenta_id': ferramentaId,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }
}

