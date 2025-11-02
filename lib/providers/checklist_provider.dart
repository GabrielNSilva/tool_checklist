import 'package:flutter/foundation.dart';
import '../data/models/checklist.dart';
import '../data/repositories/checklist_repository.dart';

class ChecklistProvider with ChangeNotifier {
  final ChecklistRepository _repository = ChecklistRepository();
  Checklist? _activeChecklist;
  List<ChecklistFerramenta> _items = [];
  bool _isLoading = false;

  Checklist? get activeChecklist => _activeChecklist;
  List<ChecklistFerramenta> get items => _items;
  bool get isLoading => _isLoading;

  int get totalItems => _items.length;
  int get completedItems => _items.where((item) => item.status == 'ok').length;
  int get pendingItems => _items.where((item) => item.status == 'pendente').length;

  Future<void> loadActiveChecklist() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _activeChecklist = await _repository.getActiveChecklist();
      if (_activeChecklist != null) {
        _items = await _repository.getFerramentas(_activeChecklist!.id!);
      } else {
        _items = [];
      }
    } catch (e) {
      debugPrint('Erro ao carregar checklist: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createFromServicos(List<int> servicoIds) async {
    if (servicoIds.isEmpty) return false;
    
    try {
      final checklistId = await _repository.createFromServicos(servicoIds);
      await loadActiveChecklist();
      return checklistId > 0;
    } catch (e) {
      debugPrint('Erro ao criar checklist: $e');
      return false;
    }
  }

  Future<void> toggleItemStatus(ChecklistFerramenta item) async {
    try {
      final newStatus = item.status == 'pendente' ? 'ok' : 'pendente';
      await _repository.updateStatus(item.id!, newStatus);
      await loadActiveChecklist();
    } catch (e) {
      debugPrint('Erro ao atualizar status: $e');
    }
  }

  Future<bool> clearChecklist() async {
    try {
      if (_activeChecklist != null) {
        await _repository.deleteChecklist(_activeChecklist!.id!);
        _activeChecklist = null;
        _items = [];
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('Erro ao limpar checklist: $e');
      return false;
    }
  }
}

