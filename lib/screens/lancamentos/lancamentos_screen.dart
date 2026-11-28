import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../models/transaction.dart';
import '../../services/finance_calculator.dart';
import '../../state/app_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/transaction_tile.dart';

enum _FiltroTipo { todos, receitas, despesas }

/// Tela 7 · Lista de lançamentos do contexto ativo, com busca e filtros
/// (tipo, categoria e mês). Agrupa por mês e permite excluir arrastando,
/// com opção de desfazer.
class LancamentosScreen extends StatefulWidget {
  const LancamentosScreen({super.key});

  @override
  State<LancamentosScreen> createState() => _LancamentosScreenState();
}

class _LancamentosScreenState extends State<LancamentosScreen> {
  final _busca = TextEditingController();
  _FiltroTipo _tipo = _FiltroTipo.todos;
  String? _categoria;
  DateTime? _mes;

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  bool get _temFiltro =>
      _busca.text.isNotEmpty || _tipo != _FiltroTipo.todos || _categoria != null || _mes != null;

  void _limparFiltros() {
    setState(() {
      _busca.clear();
      _tipo = _FiltroTipo.todos;
      _categoria = null;
      _mes = null;
    });
  }

  List<FinanceTransaction> _filtrar(List<FinanceTransaction> lista) {
    final termo = _busca.text.trim().toLowerCase();
    return lista.where((t) {
      if (_tipo == _FiltroTipo.receitas && t.tipo != TransactionType.receita) return false;
      if (_tipo == _FiltroTipo.despesas && t.tipo != TransactionType.despesa) return false;
      if (_categoria != null && t.categoria != _categoria) return false;
      if (_mes != null && !FinanceCalculator.mesmoMes(t.data, _mes!)) return false;
      if (termo.isNotEmpty &&
          !t.descricao.toLowerCase().contains(termo) &&
          !t.categoria.toLowerCase().contains(termo)) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<void> _excluir(FinanceTransaction t) async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final removida = await state.removerTransacao(t.id);
    if (removida == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('"${removida.descricao}" excluído'),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () => state.adicionarTransacao(removida),
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final ctx = state.contextoAtivo;
    final doContexto = state.transacoesDoContexto;

    if (doContexto.isEmpty) {
      return ListView(
        children: [
          EmptyState(
            key: const Key('lancamentos-vazio'),
            icone: Icons.receipt_long_outlined,
            titulo: 'Nenhum lançamento em ${ctx.label}',
            mensagem: 'Quando você registrar receitas e despesas deste contexto, '
                'elas aparecem aqui, agrupadas por mês.',
            acaoTexto: 'Novo lançamento',
            onAcao: () => Navigator.of(context).pushNamed(Routes.novoLancamento),
          ),
        ],
      );
    }

    final categorias = {for (final t in doContexto) t.categoria}.toList()..sort();
    final meses = FinanceCalculator.mesesComMovimento(doContexto, ctx);
    final filtrada = _filtrar(doContexto);

    // Agrupa por mês mantendo a ordem (mais recente primeiro).
    final grupos = <DateTime, List<FinanceTransaction>>{};
    for (final t in filtrada) {
      grupos.putIfAbsent(DateTime(t.data.year, t.data.month), () => []).add(t);
    }

    return ResponsiveCenter(
      maxWidth: 820,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    key: const Key('campo-busca'),
                    controller: _busca,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Buscar por descrição ou categoria',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _busca.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Limpar busca',
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(_busca.clear),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final f in _FiltroTipo.values) ...[
                          ChoiceChip(
                            key: Key('filtro-${f.name}'),
                            label: Text(switch (f) {
                              _FiltroTipo.todos => 'Todos',
                              _FiltroTipo.receitas => 'Receitas',
                              _FiltroTipo.despesas => 'Despesas',
                            }),
                            selected: _tipo == f,
                            onSelected: (_) => setState(() => _tipo = f),
                          ),
                          const SizedBox(width: 8),
                        ],
                        _MenuFiltro<String>(
                          rotulo: _categoria ?? 'Categoria',
                          ativo: _categoria != null,
                          opcoes: {for (final c in categorias) c: c},
                          onSelecionar: (c) => setState(() => _categoria = c),
                        ),
                        const SizedBox(width: 8),
                        _MenuFiltro<DateTime>(
                          rotulo: _mes == null ? 'Mês' : Fmt.mesAno(_mes!),
                          ativo: _mes != null,
                          opcoes: {for (final m in meses) m: Fmt.mesAno(m)},
                          onSelecionar: (m) => setState(() => _mes = m),
                        ),
                        if (_temFiltro) ...[
                          const SizedBox(width: 8),
                          TextButton.icon(
                            onPressed: _limparFiltros,
                            icon: const Icon(Icons.filter_alt_off_outlined),
                            label: const Text('Limpar'),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${filtrada.length} lançamento(s)',
                    key: const Key('contador-lancamentos'),
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          if (filtrada.isEmpty)
            SliverToBoxAdapter(
              child: EmptyState(
                key: const Key('filtro-sem-resultado'),
                icone: Icons.search_off,
                titulo: 'Nenhum resultado',
                mensagem: 'Nenhum lançamento corresponde aos filtros escolhidos.',
                acaoTexto: 'Limpar filtros',
                onAcao: _limparFiltros,
              ),
            )
          else
            for (final entrada in grupos.entries) ...[
              SliverToBoxAdapter(
                child: _CabecalhoMes(
                  mes: entrada.key,
                  total: entrada.value.fold<double>(0, (s, t) => s + t.valorComSinalPara(ctx)),
                ),
              ),
              SliverList.builder(
                itemCount: entrada.value.length,
                itemBuilder: (context, i) {
                  final t = entrada.value[i];
                  return Dismissible(
                    key: ValueKey('dismiss-${t.id}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 24),
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: const Icon(Icons.delete_outline),
                    ),
                    onDismissed: (_) => _excluir(t),
                    child: TransactionTile(
                      transacao: t,
                      contexto: ctx,
                      onTap: () => Navigator.of(context)
                          .pushNamed(Routes.detalheLancamento, arguments: t.id),
                    ),
                  );
                },
              ),
            ],
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }
}

class _CabecalhoMes extends StatelessWidget {
  const _CabecalhoMes({required this.mes, required this.total});

  final DateTime mes;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              Fmt.mesAno(mes),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          MoneyText(total, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}

/// Chip com menu suspenso para filtros de lista (categoria, mês).
class _MenuFiltro<T> extends StatelessWidget {
  const _MenuFiltro({
    required this.rotulo,
    required this.ativo,
    required this.opcoes,
    required this.onSelecionar,
  });

  final String rotulo;
  final bool ativo;
  final Map<T, String> opcoes;
  final ValueChanged<T?> onSelecionar;

  @override
  Widget build(BuildContext context) {
    // O PopupMenuButton não chama onSelected para valor nulo, por isso os
    // itens usam índices: 0 = "Todos", 1..n = opções.
    final chaves = opcoes.keys.toList();
    return PopupMenuButton<int>(
      tooltip: 'Filtrar por $rotulo',
      onSelected: (i) => onSelecionar(i == 0 ? null : chaves[i - 1]),
      itemBuilder: (_) => [
        const PopupMenuItem<int>(value: 0, child: Text('Todos')),
        for (var i = 0; i < chaves.length; i++)
          PopupMenuItem<int>(value: i + 1, child: Text(opcoes[chaves[i]]!)),
      ],
      child: Chip(
        avatar: Icon(Icons.filter_list, size: 18,
            color: ativo ? Theme.of(context).colorScheme.primary : null),
        label: Text(rotulo),
        backgroundColor: ativo ? Theme.of(context).colorScheme.secondaryContainer : null,
      ),
    );
  }
}
