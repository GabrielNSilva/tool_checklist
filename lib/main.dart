import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/servico_provider.dart';
import 'providers/ferramenta_provider.dart';
import 'providers/checklist_provider.dart';
import 'screens/servico_list_screen.dart';
import 'screens/ferramenta_list_screen.dart';
import 'screens/checklist_select_screen.dart';
import 'screens/checklist_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ServicoProvider()),
        ChangeNotifierProvider(create: (_) => FerramentaProvider()),
        ChangeNotifierProvider(create: (_) => ChecklistProvider()),
      ],
      child: MaterialApp(
        title: 'Checklist de Ferramentas',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 2,
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const ServicoListScreen(),
    const FerramentaListScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _checkActiveChecklist() async {
    final provider = Provider.of<ChecklistProvider>(context, listen: false);
    await provider.loadActiveChecklist();

    if (mounted) {
      if (provider.activeChecklist != null) {
        // Tem checklist ativo, vai direto pra tela do checklist
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ChecklistScreen()),
        );
      } else {
        // Não tem checklist, vai pra tela de seleção
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ChecklistSelectScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checklist de Ferramentas'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.checklist_rtl),
            onPressed: _checkActiveChecklist,
            tooltip: 'Checklist',
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_repair_service),
            label: 'Serviços',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.build),
            label: 'Ferramentas',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _checkActiveChecklist,
              icon: const Icon(Icons.checklist),
              label: const Text('Criar Checklist'),
              backgroundColor: Colors.green,
            )
          : null,
    );
  }
}

