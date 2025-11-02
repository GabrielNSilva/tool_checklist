import 'package:flutter/foundation.dart';
import '../data/models/servico.dart';
import '../data/models/ferramenta.dart';
import '../data/repositories/servico_repository.dart';

class ServicoProvider with ChangeNotifier {
  final ServicoRepository _repository = ServicoRepository();
  List<Servico> _servicos = [];
  bool _isLoading = false;

  List<Servico> get servicos => _servicos;
  bool get isLoading => _isLoading;

  Future<void> loadServicos() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _servicos = await _repository.getAll();
    } catch (e) {
      debugPrint('Erro ao carregar serviços: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addServico(Servico servico, List<int> ferramentaIds) async {
    try {
      final id = await _repository.insert(servico);
      if (ferramentaIds.isNotEmpty) {
        await _repository.setFerramentas(id, ferramentaIds);
      }
      await loadServicos();
      return true;
    } catch (e) {
      debugPrint('Erro ao adicionar serviço: $e');
      return false;
    }
  }

  Future<bool> updateServico(Servico servico, List<int> ferramentaIds) async {
    try {
      await _repository.update(servico);
      await _repository.setFerramentas(servico.id!, ferramentaIds);
      await loadServicos();
      return true;
    } catch (e) {
      debugPrint('Erro ao atualizar serviço: $e');
      return false;
    }
  }

  Future<bool> deleteServico(int id) async {
    try {
      await _repository.delete(id);
      await loadServicos();
      return true;
    } catch (e) {
      debugPrint('Erro ao deletar serviço: $e');
      return false;
    }
  }

  Future<List<Ferramenta>> getFerramentasDoServico(int servicoId) async {
    try {
      return await _repository.getFerramentas(servicoId);
    } catch (e) {
      debugPrint('Erro ao buscar ferramentas do serviço: $e');
      return [];
    }
  }
}

