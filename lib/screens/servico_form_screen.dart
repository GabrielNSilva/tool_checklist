import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/servico_provider.dart';
import '../providers/ferramenta_provider.dart';
import '../data/models/servico.dart';
import '../data/models/ferramenta.dart';
import '../widgets/custom_button.dart';

class ServicoFormScreen extends StatefulWidget {
  final Servico? servico;

  const ServicoFormScreen({super.key, this.servico});

  @override
  State<ServicoFormScreen> createState() => _ServicoFormScreenState();
}

class _ServicoFormScreenState extends State<ServicoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _searchController = TextEditingController();
  
  List<Ferramenta> _selectedFerramentas = [];
  List<Ferramenta> _searchResults = [];
  bool _isLoading = false;
  bool _isSaving = false;

  bool get isEdit => widget.servico != null;

  @override
  void initState() {
    super.initState();
    if (isEdit) {
      _nomeController.text = widget.servico!.nome;
      _descricaoController.text = widget.servico!.descricao ?? '';
      _loadFerramentas();
    }
    
    Provider.of<FerramentaProvider>(context, listen: false).loadFerramentas();
  }

  Future<void> _loadFerramentas() async {
    setState(() => _isLoading = true);
    final provider = Provider.of<ServicoProvider>(context, listen: false);
    _selectedFerramentas = await provider.getFerramentasDoServico(widget.servico!.id!);
    setState(() => _isLoading = false);
  }

  void _searchFerramentas(String query) {
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }

    final provider = Provider.of<FerramentaProvider>(context, listen: false);
    final allFerramentas = provider.ferramentas;
    
    setState(() {
      _searchResults = allFerramentas
          .where((f) => 
              f.nome.toLowerCase().contains(query.toLowerCase()) &&
              !_selectedFerramentas.any((sf) => sf.id == f.id))
          .toList();
    });
  }

  void _addFerramenta(Ferramenta ferramenta) {
    setState(() {
      _selectedFerramentas.add(ferramenta);
      _searchResults.remove(ferramenta);
      _searchController.clear();
    });
  }

  void _removeFerramenta(Ferramenta ferramenta) {
    setState(() {
      _selectedFerramentas.remove(ferramenta);
    });
  }

  void _showCreateFerramentaDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nova Ferramenta'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nome da Ferramenta',
            hintText: 'Ex: Chave 13',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final nome = controller.text.trim();
              if (nome.isEmpty) return;

              final provider = Provider.of<FerramentaProvider>(context, listen: false);
              final success = await provider.addFerramenta(Ferramenta(nome: nome));

              if (!context.mounted) return;

              if (success) {
                final novaFerramenta = await provider.getByNome(nome);
                if (novaFerramenta != null) {
                  _addFerramenta(novaFerramenta);
                }
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ferramenta criada e adicionada!')),
                );
              }
            },
            child: const Text('Criar'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveServico() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final servico = Servico(
      id: widget.servico?.id,
      nome: _nomeController.text.trim(),
      descricao: _descricaoController.text.trim().isEmpty 
          ? null 
          : _descricaoController.text.trim(),
    );

    final ferramentaIds = _selectedFerramentas
        .where((f) => f.id != null)
        .map((f) => f.id!)
        .toList();

    final provider = Provider.of<ServicoProvider>(context, listen: false);
    final success = isEdit
        ? await provider.updateServico(servico, ferramentaIds)
        : await provider.addServico(servico, ferramentaIds);

    setState(() => _isSaving = false);

    if (mounted) {
      if (success) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEdit ? 'Serviço atualizado!' : 'Serviço criado!'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao salvar serviço')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Editar Serviço' : 'Novo Serviço'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _nomeController,
                    decoration: const InputDecoration(
                      labelText: 'Nome do Serviço *',
                      hintText: 'Ex: Troca de Pneu',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.home_repair_service),
                    ),
                    textCapitalization: TextCapitalization.words,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Campo obrigatório';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descricaoController,
                    decoration: const InputDecoration(
                      labelText: 'Descrição (opcional)',
                      hintText: 'Detalhes sobre o serviço',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.description),
                    ),
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Text(
                        'Ferramentas Necessárias',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: _showCreateFerramentaDialog,
                        icon: const Icon(Icons.add_circle),
                        color: Theme.of(context).primaryColor,
                        tooltip: 'Criar nova ferramenta',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: 'Buscar ferramentas',
                      hintText: 'Digite para buscar...',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: _searchFerramentas,
                  ),
                  if (_searchResults.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      constraints: const BoxConstraints(maxHeight: 150),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _searchResults.length,
                        itemBuilder: (context, index) {
                          final ferramenta = _searchResults[index];
                          return ListTile(
                            leading: const Icon(Icons.build, size: 20),
                            title: Text(ferramenta.nome),
                            trailing: IconButton(
                              icon: const Icon(Icons.add, color: Colors.green),
                              onPressed: () => _addFerramenta(ferramenta),
                            ),
                            dense: true,
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (_selectedFerramentas.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Text(
                          'Nenhuma ferramenta selecionada',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _selectedFerramentas.length,
                      itemBuilder: (context, index) {
                        final ferramenta = _selectedFerramentas[index];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.build),
                            title: Text(ferramenta.nome),
                            trailing: IconButton(
                              icon: const Icon(Icons.remove_circle, color: Colors.red),
                              onPressed: () => _removeFerramenta(ferramenta),
                            ),
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isSaving ? null : () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomButton(
                          text: isEdit ? 'Salvar' : 'Criar',
                          onPressed: _saveServico,
                          isLoading: _isSaving,
                          icon: Icons.save,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}

