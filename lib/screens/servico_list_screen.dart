import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/servico_provider.dart';
import '../data/models/servico.dart';
import '../widgets/custom_list_item.dart';
import 'servico_form_screen.dart';

class ServicoListScreen extends StatefulWidget {
  const ServicoListScreen({super.key});

  @override
  State<ServicoListScreen> createState() => _ServicoListScreenState();
}

class _ServicoListScreenState extends State<ServicoListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ServicoProvider>(context, listen: false).loadServicos();
    });
  }

  void _navigateToForm({Servico? servico}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ServicoFormScreen(servico: servico),
      ),
    );

    if (result == true && mounted) {
      Provider.of<ServicoProvider>(context, listen: false).loadServicos();
    }
  }

  void _confirmDelete(Servico servico) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: Text('Deseja realmente excluir "${servico.nome}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final provider = Provider.of<ServicoProvider>(context, listen: false);
              final success = await provider.deleteServico(servico.id!);
              
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success
                        ? 'Serviço excluído!'
                        : 'Erro ao excluir serviço'),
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

  void _showFerramentas(Servico servico) async {
    final provider = Provider.of<ServicoProvider>(context, listen: false);
    final ferramentas = await provider.getFerramentasDoServico(servico.id!);

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ferramentas - ${servico.nome}'),
        content: ferramentas.isEmpty
            ? const Text('Nenhuma ferramenta associada')
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: ferramentas.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: const Icon(Icons.build, size: 20),
                      title: Text(ferramentas[index].nome),
                      dense: true,
                    );
                  },
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ServicoProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.servicos.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.home_repair_service, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'Nenhum serviço cadastrado',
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
          itemCount: provider.servicos.length,
          itemBuilder: (context, index) {
            final servico = provider.servicos[index];
            return CustomListItem(
              title: servico.nome,
              subtitle: servico.descricao,
              leadingIcon: Icons.home_repair_service,
              onTap: () => _showFerramentas(servico),
              onEdit: () => _navigateToForm(servico: servico),
              onDelete: () => _confirmDelete(servico),
            );
          },
        );
      },
    );
  }
}

