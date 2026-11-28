import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../services/csv_exporter.dart';
import '../../services/finance_calculator.dart';
import '../../state/app_scope.dart';
import '../../widgets/charts.dart';
import '../../widgets/common.dart';
import 'exportar_dialog.dart';

/// Tela 11 · Relatórios e fluxo de caixa do contexto ativo.
///
/// Gráfico de entradas x saídas dos últimos seis meses, despesas por
/// categoria do mês escolhido, taxa de economia e exportação em CSV.
class RelatoriosScreen extends StatefulWidget {
  const RelatoriosScreen({super.key});

  @override
  State<RelatoriosScreen> createState() => _RelatoriosScreenState();
}

class _RelatoriosScreenState extends State<RelatoriosScreen> {
  DateTime? _mes;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final ctx = state.contextoAtivo;
    final agora = state.relogio();
    final mes = _mes ?? DateTime(agora.year, agora.month);
    final podeAvancar = mes.isBefore(DateTime(agora.year, agora.month));
    final lista = state.transacoes;

    if (state.transacoesDoContexto.isEmpty) {
      return ListView(
        children: [
          EmptyState(
            key: const Key('relatorios-vazio'),
            icone: Icons.insert_chart_outlined,
            titulo: 'Sem dados para relatório em ${ctx.label}',
            mensagem: 'Os gráficos aparecem assim que houver lançamentos neste contexto.',
            acaoTexto: 'Novo lançamento',
            onAcao: () => Navigator.of(context).pushNamed(Routes.novoLancamento),
          ),
        ],
      );
    }

    final entradas = FinanceCalculator.entradasDoMes(lista, ctx, mes);
    final saidas = FinanceCalculator.saidasDoMes(lista, ctx, mes);
    final resultado = entradas - saidas;
    final taxa = entradas <= 0 ? 0.0 : resultado / entradas;
    final fluxo = FinanceCalculator.fluxoMensal(lista, ctx, mes);
    final categorias = FinanceCalculator.despesasPorCategoria(lista, ctx, mes);

    return ResponsiveCenter(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Mês anterior',
                onPressed: () => setState(() => _mes = DateTime(mes.year, mes.month - 1)),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  Fmt.mesAno(mes),
                  key: const Key('mes-relatorio'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: 'Próximo mês',
                onPressed: podeAvancar
                    ? () => setState(() => _mes = DateTime(mes.year, mes.month + 1))
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LayoutBuilder(builder: (context, c) {
            final cards = [
              StatCard(rotulo: 'Entradas', valor: entradas, icone: Icons.south_west, cor: AppTheme.receitaCor),
              StatCard(rotulo: 'Saídas', valor: saidas, icone: Icons.north_east, cor: AppTheme.despesaCor),
              StatCard(
                rotulo: 'Resultado',
                valor: resultado,
                icone: Icons.account_balance_wallet_outlined,
                cor: resultado >= 0 ? AppTheme.receitaCor : AppTheme.despesaCor,
              ),
            ];
            final colunas = c.maxWidth >= 720 ? 3 : 1;
            final largura = (c.maxWidth - (colunas - 1) * 12) / colunas;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [for (final w in cards) SizedBox(width: largura, child: w)],
            );
          }),
          const SizedBox(height: 12),
          AppCard(
            child: Row(
              children: [
                const Icon(Icons.savings_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    entradas <= 0
                        ? 'Sem entradas neste mês para calcular a taxa de economia.'
                        : 'Taxa de economia do mês: ${Fmt.percentual(taxa)} das entradas',
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader(titulo: 'Entradas x saídas · 6 meses'),
          AppCard(child: CashFlowBarChart(dados: fluxo)),
          const SectionHeader(titulo: 'Despesas por categoria'),
          AppCard(
            child: categorias.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Nenhuma despesa neste mês.'),
                  )
                : CategoryDonutChart(dados: categorias),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                key: const Key('botao-exportar-csv'),
                onPressed: () => mostrarExportacao(
                  context,
                  titulo: 'CSV · ${ctx.label} · ${Fmt.mesAno(mes)}',
                  conteudo: CsvExporter.gerar(lista, ctx, mes: mes),
                ),
                icon: const Icon(Icons.file_download_outlined),
                label: const Text('Exportar CSV do mês'),
              ),
              OutlinedButton.icon(
                key: const Key('botao-historico'),
                onPressed: () => Navigator.of(context).pushNamed(Routes.historico),
                icon: const Icon(Icons.history),
                label: const Text('Histórico mensal'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
