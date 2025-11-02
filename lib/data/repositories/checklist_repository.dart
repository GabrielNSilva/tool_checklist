import '../database_helper.dart';
import '../models/checklist.dart';

class ChecklistRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> createChecklist() async {
    final db = await _dbHelper.database;
    return await db.insert('CHECKLIST', {
      'data_criacao': DateTime.now().toIso8601String(),
    });
  }

  Future<Checklist?> getActiveChecklist() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'CHECKLIST',
      orderBy: 'id DESC',
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Checklist.fromMap(maps.first);
  }

  Future<void> addFerramenta(int checklistId, int ferramentaId) async {
    final db = await _dbHelper.database;
    await db.insert('CHECKLIST_FERRAMENTA', {
      'checklist_id': checklistId,
      'ferramenta_id': ferramentaId,
      'status': 'pendente',
    });
  }

  Future<List<ChecklistFerramenta>> getFerramentas(int checklistId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT cf.*, f.nome as ferramenta_nome
      FROM CHECKLIST_FERRAMENTA cf
      INNER JOIN FERRAMENTA f ON cf.ferramenta_id = f.id
      WHERE cf.checklist_id = ?
      ORDER BY f.nome ASC
    ''', [checklistId]);
    return List.generate(maps.length, (i) => ChecklistFerramenta.fromMap(maps[i]));
  }

  Future<void> updateStatus(int checklistFerramentaId, String status) async {
    final db = await _dbHelper.database;
    await db.update(
      'CHECKLIST_FERRAMENTA',
      {'status': status},
      where: 'id = ?',
      whereArgs: [checklistFerramentaId],
    );
  }

  Future<void> deleteChecklist(int checklistId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'CHECKLIST',
      where: 'id = ?',
      whereArgs: [checklistId],
    );
  }

  Future<void> clearAllChecklists() async {
    final db = await _dbHelper.database;
    await db.delete('CHECKLIST');
  }

  Future<int> createFromServicos(List<int> servicoIds) async {
    final db = await _dbHelper.database;
    
    // Cria novo checklist
    final checklistId = await createChecklist();
    
    // Busca todas as ferramentas dos serviços selecionados (sem duplicatas)
    final ferramentasIds = await db.rawQuery('''
      SELECT DISTINCT ferramenta_id
      FROM SERVICO_FERRAMENTA
      WHERE servico_id IN (${servicoIds.join(',')})
    ''');
    
    // Adiciona cada ferramenta ao checklist
    for (final row in ferramentasIds) {
      final ferramentaId = row['ferramenta_id'] as int;
      await addFerramenta(checklistId, ferramentaId);
    }
    
    return checklistId;
  }
}

