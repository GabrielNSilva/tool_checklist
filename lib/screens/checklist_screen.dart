import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/checklist_provider.dart';
import 'package:intl/intl.dart';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChecklistProvider>(context, listen: false).loadActiveChecklist();
    });
  }

  Future<void> _confirmClearChecklist() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpar Checklist'),
        content: const Text('Deseja realmente limpar o checklist atual? Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Limpar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final provider = Provider.of<ChecklistProvider>(context, listen: false);
      final success = await provider.clearChecklist();

      if (success && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Checklist limpo com sucesso!')),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop) {
          Navigator.popUntil(context, (route) => route.isFirst);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Checklist de Ferramentas'),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: _confirmClearChecklist,
              tooltip: 'Limpar Checklist',
            ),
          ],
        ),
        body: Consumer<ChecklistProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (provider.activeChecklist == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.checklist, size: 80, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'Nenhum checklist ativo',
                      style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                // Header com estatísticas
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.green[50],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Criado em: ${_formatDate(provider.activeChecklist!.dataCriacao)}',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatCard(
                            'Total',
                            provider.totalItems.toString(),
                            Colors.blue,
                            Icons.list,
                          ),
                          _buildStatCard(
                            'Separadas',
                            provider.completedItems.toString(),
                            Colors.green,
                            Icons.check_circle,
                          ),
                          _buildStatCard(
                            'Faltando',
                            provider.pendingItems.toString(),
                            Colors.orange,
                            Icons.pending,
                          ),
                        ],
                      ),
                      if (provider.totalItems > 0) ...[
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: provider.completedItems / provider.totalItems,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.green[600]!),
                          minHeight: 8,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${((provider.completedItems / provider.totalItems) * 100).toStringAsFixed(0)}% concluído',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                // Lista de ferramentas
                Expanded(
                  child: provider.items.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.construction, size: 80, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'Nenhuma ferramenta no checklist',
                                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: provider.items.length,
                          itemBuilder: (context, index) {
                            final item = provider.items[index];
                            final isCompleted = item.status == 'ok';

                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              child: CheckboxListTile(
                                value: isCompleted,
                                onChanged: (_) {
                                  provider.toggleItemStatus(item);
                                },
                                title: Text(
                                  item.ferramentaNome ?? 'Ferramenta',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    decoration: isCompleted
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                    color: isCompleted ? Colors.grey : Colors.black,
                                  ),
                                ),
                                secondary: CircleAvatar(
                                  backgroundColor: isCompleted
                                      ? Colors.green[100]
                                      : Colors.orange[100],
                                  child: Icon(
                                    isCompleted ? Icons.check : Icons.build,
                                    color: isCompleted ? Colors.green[700] : Colors.orange[700],
                                  ),
                                ),
                                activeColor: Colors.green,
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }
}

