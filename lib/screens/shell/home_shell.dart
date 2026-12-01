import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../state/app_scope.dart';
import '../../widgets/context_selector.dart';
import '../conta/configuracoes_screen.dart';
import '../home/painel_screen.dart';
import '../lancamentos/lancamentos_screen.dart';
import '../metas/metas_screen.dart';
import '../relatorios/relatorios_screen.dart';

/// Estrutura principal com as abas do app.
///
/// Responsividade: em telas estreitas (celular) usa NavigationBar embaixo;
/// a partir de 720 px (tablet, web, desktop) troca por NavigationRail na
/// lateral. O seletor de contexto fica sempre no topo, no mesmo lugar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  static const larguraTablet = 720.0;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _Aba {
  const _Aba(this.titulo, this.icone, this.iconeSelecionado, [String? rotuloCurto])
      : rotuloCurto = rotuloCurto ?? titulo;
  final String titulo;

  /// Nome na barra inferior do celular, onde cada aba tem só ~75 px.
  final String rotuloCurto;
  final IconData icone;
  final IconData iconeSelecionado;
}

class _HomeShellState extends State<HomeShell> {
  int _indice = 0;

  static const _abas = [
    _Aba('Painel', Icons.dashboard_outlined, Icons.dashboard),
    _Aba('Lançamentos', Icons.receipt_long_outlined, Icons.receipt_long, 'Extrato'),
    _Aba('Metas', Icons.flag_outlined, Icons.flag),
    _Aba('Relatórios', Icons.insert_chart_outlined, Icons.insert_chart),
    _Aba('Conta', Icons.settings_outlined, Icons.settings),
  ];

  static const _abaConta = 4;

  void _irPara(int i) => setState(() => _indice = i);

  void _novoLancamento() => Navigator.of(context).pushNamed(Routes.novoLancamento);

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final largo = MediaQuery.sizeOf(context).width >= HomeShell.larguraTablet;
    final mostraSeletor = _indice != _abaConta;
    final mostraBotao = _indice <= 1;

    final paginas = [
      PainelScreen(onIrPara: _irPara),
      const LancamentosScreen(),
      const MetasScreen(),
      const RelatoriosScreen(),
      const ConfiguracoesScreen(),
    ];

    final conteudo = IndexedStack(index: _indice, children: paginas);

    return Scaffold(
      appBar: AppBar(
        title: Text(_abas[_indice].titulo),
        actions: [
          if (mostraSeletor)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ContextBadge(ctx: state.contextoAtivo),
            ),
        ],
        bottom: mostraSeletor
            ? PreferredSize(
                preferredSize: const Size.fromHeight(64),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: const ContextSelector(),
                    ),
                  ),
                ),
              )
            : null,
      ),
      body: largo
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _indice,
                  onDestinationSelected: _irPara,
                  labelType: NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FloatingActionButton(
                      key: const Key('fab-rail-novo'),
                      elevation: 0,
                      tooltip: 'Novo lançamento',
                      onPressed: _novoLancamento,
                      child: const Icon(Icons.add),
                    ),
                  ),
                  destinations: [
                    for (final a in _abas)
                      NavigationRailDestination(
                        icon: Icon(a.icone),
                        selectedIcon: Icon(a.iconeSelecionado),
                        label: Text(a.titulo),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: conteudo),
              ],
            )
          : conteudo,
      bottomNavigationBar: largo
          ? null
          : NavigationBar(
              key: const Key('nav-inferior'),
              selectedIndex: _indice,
              onDestinationSelected: _irPara,
              destinations: [
                for (final a in _abas)
                  NavigationDestination(
                    icon: Icon(a.icone),
                    selectedIcon: Icon(a.iconeSelecionado),
                    label: a.rotuloCurto,
                  ),
              ],
            ),
      floatingActionButton: (!largo && mostraBotao)
          ? FloatingActionButton.extended(
              key: const Key('fab-novo-lancamento'),
              onPressed: _novoLancamento,
              icon: const Icon(Icons.add),
              label: const Text('Lançar'),
            )
          : null,
    );
  }
}
