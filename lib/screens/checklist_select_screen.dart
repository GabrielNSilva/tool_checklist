import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/servico_provider.dart';
import '../providers/checklist_provider.dart';
import '../widgets/custom_button.dart';
import 'checklist_screen.dart';

class ChecklistSelectScreen extends StatefulWidget {
  const ChecklistSelectScreen({super.key});

  @override
  State<ChecklistSelectScreen> createState() => _ChecklistSelectScreenState();
}

class _ChecklistSelectScreenState extends State<ChecklistSelectScreen> {
  final Set<int> _selectedServicos = {};
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ServicoProvider>(context, listen: false).loadServicos();
    });
  }

  Future<void> _gerarChecklist() async {
    if (_selectedServicos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione pelo menos um serviço')),
      );
      return;
    }

    setState(() => _isGenerating = true);

    final provider = Provider.of<ChecklistProvider>(context, listen: false);
    final success = await provider.createFromServicos(_selectedServicos.toList());

    setState(() => _isGenerating = false);

    if (mounted) {
      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ChecklistScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao gerar checklist')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selecionar Serviços'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<ServicoProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.servicos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Nenhum serviço cadastrado',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Cadastre serviços primeiro',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.blue[50],
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Selecione os serviços que você vai realizar',
                        style: TextStyle(color: Colors.blue[900]),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: provider.servicos.length,
                  itemBuilder: (context, index) {
                    final servico = provider.servicos[index];
                    final isSelected = _selectedServicos.contains(servico.id);

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: CheckboxListTile(
                        value: isSelected,
                        onChanged: (value) {
                          setState(() {
                            if (value == true) {
                              _selectedServicos.add(servico.id!);
                            } else {
                              _selectedServicos.remove(servico.id);
                            }
                          });
                        },
                        title: Text(
                          servico.nome,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: servico.descricao != null
                            ? Text(servico.descricao!)
                            : null,
                        secondary: CircleAvatar(
                          backgroundColor: isSelected
                              ? Theme.of(context).primaryColor
                              : Colors.grey[300],
                          child: Icon(
                            Icons.home_repair_service,
                            color: isSelected ? Colors.white : Colors.grey[600],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      '${_selectedServicos.length} serviço(s) selecionado(s)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: CustomButton(
                        text: 'Gerar Checklist',
                        onPressed: _gerarChecklist,
                        isLoading: _isGenerating,
                        icon: Icons.checklist,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

