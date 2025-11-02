import 'package:flutter/foundation.dart';
import '../data/models/ferramenta.dart';
import '../data/repositories/ferramenta_repository.dart';

class FerramentaProvider with ChangeNotifier {
  final FerramentaRepository _repository = FerramentaRepository();
  List<Ferramenta> _ferramentas = [];
  bool _isLoading = false;

  List<Ferramenta> get ferramentas => _ferramentas;
  bool get isLoading => _isLoading;

  Future<void> loadFerramentas() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _ferramentas = await _repository.getAll();
    } catch (e) {
      debugPrint('Erro ao carregar ferramentas: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addFerramenta(Ferramenta ferramenta) async {
    try {
      await _repository.insert(ferramenta);
      await loadFerramentas();
      return true;
    } catch (e) {
      debugPrint('Erro ao adicionar ferramenta: $e');
      return false;
    }
  }

  Future<bool> updateFerramenta(Ferramenta ferramenta) async {
    try {
      await _repository.update(ferramenta);
      await loadFerramentas();
      return true;
    } catch (e) {
      debugPrint('Erro ao atualizar ferramenta: $e');
      return false;
    }
  }

  Future<bool> deleteFerramenta(int id) async {
    try {
      await _repository.delete(id);
      await loadFerramentas();
      return true;
    } catch (e) {
      debugPrint('Erro ao deletar ferramenta: $e');
      return false;
    }
  }

  Future<List<Ferramenta>> searchFerramentas(String query) async {
    try {
      return await _repository.search(query);
    } catch (e) {
      debugPrint('Erro ao buscar ferramentas: $e');
      return [];
    }
  }

  Future<Ferramenta?> getByNome(String nome) async {
    try {
      return await _repository.getByNome(nome);
    } catch (e) {
      debugPrint('Erro ao buscar ferramenta por nome: $e');
      return null;
    }
  }
}

