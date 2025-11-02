import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/ferramenta_provider.dart';
import '../data/models/ferramenta.dart';
import '../widgets/custom_list_item.dart';

class FerramentaListScreen extends StatefulWidget {
  const FerramentaListScreen({super.key});

  @override
  State<FerramentaListScreen> createState() => _FerramentaListScreenState();
}

class _FerramentaListScreenState extends State<FerramentaListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FerramentaProvider>(context, listen: false).loadFerramentas();
    });
  }

  void _showFerramentaDialog({Ferramenta? ferramenta}) {
    final isEdit = ferramenta != null;
    final controller = TextEditingController(text: ferramenta?.nome ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? 'Editar Ferramenta' : 'Nova Ferramenta'),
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
              if (nome.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Digite um nome válido')),
                );
                return;
              }

              final provider = Provider.of<FerramentaProvider>(context, listen: false);
              bool success;

              if (isEdit) {
                success = await provider.updateFerramenta(
                  ferramenta.copyWith(nome: nome),
                );
              } else {
                success = await provider.addFerramenta(
                  Ferramenta(nome: nome),
                );
              }

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success
                        ? isEdit
                            ? 'Ferramenta atualizada!'
                            : 'Ferramenta adicionada!'
                        : 'Erro ao salvar ferramenta'),
                  ),
                );
              }
            },
            child: Text(isEdit ? 'Salvar' : 'Adicionar'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Ferramenta ferramenta) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: Text('Deseja realmente excluir "${ferramenta.nome}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final provider = Provider.of<FerramentaProvider>(context, listen: false);
              final success = await provider.deleteFerramenta(ferramenta.id!);
              
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success
                        ? 'Ferramenta excluída!'
                        : 'Erro ao excluir ferramenta'),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ferramentas'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<FerramentaProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.ferramentas.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.construction, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Nenhuma ferramenta cadastrada',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Toque no + para adicionar',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: provider.ferramentas.length,
            itemBuilder: (context, index) {
              final ferramenta = provider.ferramentas[index];
              return CustomListItem(
                title: ferramenta.nome,
                leadingIcon: Icons.build,
                onEdit: () => _showFerramentaDialog(ferramenta: ferramenta),
                onDelete: () => _confirmDelete(ferramenta),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFerramentaDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

