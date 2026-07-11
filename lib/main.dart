import 'package:flutter/material.dart';

import 'features/configuracoes/configuracoes_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/nova_corrida/nova_corrida_screen.dart';
import 'features/relatorios/relatorios_screen.dart';

void main() {
  runApp(const UberAnalyticsApp());
}

class UberAnalyticsApp extends StatelessWidget {
  const UberAnalyticsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Uber Analytics',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomeShell(),
    );
  }
}

/// Shell principal com navegação por abas: Dashboard, Relatórios, Configurações.
/// A GlobalKey permite que a aba de Dashboard se recarregue sozinha depois
/// que uma corrida é salva na tela de "Nova corrida".
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _abaAtual = 0;
  Key _dashboardKey = UniqueKey();

  void _recarregarDashboard() {
    setState(() => _dashboardKey = UniqueKey());
  }

  @override
  Widget build(BuildContext context) {
    final telas = [
      DashboardScreen(key: _dashboardKey),
      const RelatoriosScreen(),
      const ConfiguracoesScreen(),
    ];

    final titulos = ['Hoje', 'Relatórios', 'Configurações'];

    return Scaffold(
      appBar: AppBar(title: Text(titulos[_abaAtual])),
      body: telas[_abaAtual],
      floatingActionButton: _abaAtual == 0
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text('Nova corrida'),
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const NovaCorridaScreen()),
                );
                _recarregarDashboard();
              },
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _abaAtual,
        onDestinationSelected: (i) => setState(() => _abaAtual = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Hoje'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Relatórios'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Config'),
        ],
      ),
    );
  }
}
