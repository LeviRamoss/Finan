import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../services/csv_exporter.dart';
import '../../services/finance_calculator.dart';
import '../../state/app_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/context_selector.dart';
import 'exportar_dialog.dart';

/// Tela 12 · Histórico mensal do contexto ativo (fechamento do mês, dor D4).
///
/// Cada mês vira um cartão com entradas, saídas, resultado e as principais
/// categorias. O mês atual aparece como "em aberto"; os anteriores como
/// "fechados". Cada mês pode ser exportado em CSV.
class HistoricoScreen extends StatelessWidget {
  const HistoricoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final ctx = state.contextoAtivo;
    final lista = state.transacoes;
    final agora = state.relogio();
    final meses = FinanceCalculator.mesesComMovimento(lista, ctx);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico mensal'),
        bottom: PreferredSize(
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
        ),
      ),
      body: meses.isEmpty
          ? ListView(
              children: [
                EmptyState(
                  key: const Key('historico-vazio'),
                  icone: Icons.history,
                  titulo: 'Histórico vazio em ${ctx.label}',
                  mensagem: 'O fechamento de cada mês aparece aqui conforme você lança.',
                ),
              ],
            )
          : ResponsiveCenter(
              maxWidth: 820,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: meses.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final mes = meses[i];
                  final entradas = FinanceCalculator.entradasDoMes(lista, ctx, mes);
                  final saidas = FinanceCalculator.saidasDoMes(lista, ctx, mes);
                  final resultado = entradas - saidas;
                  final emAberto = FinanceCalculator.mesmoMes(mes, agora);
                  final quantidade = lista
                      .where((t) => t.pertenceA(ctx) && FinanceCalculator.mesmoMes(t.data, mes))
                      .length;
                  final categorias =
                      FinanceCalculator.despesasPorCategoria(lista, ctx, mes).take(3).toList();

                  return AppCard(
                    key: Key('mes-${mes.year}-${mes.month}'),
                    padding: EdgeInsets.zero,
                    child: Theme(
                      // Remove as linhas do ExpansionTile dentro do cartão.
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        initiallyExpanded: i == 0,
                        title: Text(Fmt.mesAno(mes),
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('$quantidade lançamento(s) · '
                            '${emAberto ? 'em aberto' : 'fechado'}'),
                        trailing: MoneyText(resultado),
                        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Linha(rotulo: 'Entradas', valor: entradas),
                          _Linha(rotulo: 'Saídas', valor: -saidas),
                          const Divider(),
                          _Linha(rotulo: 'Resultado', valor: resultado, negrito: true),
                          if (categorias.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            const Text('Maiores despesas',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            for (final c in categorias)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  children: [
                                    Icon(iconeDaCategoria(c.key), size: 16),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(c.key)),
                                    Text(Fmt.moeda(c.value)),
                                  ],
                                ),
                              ),
                          ],
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => mostrarExportacao(
                              context,
                              titulo: 'CSV · ${ctx.label} · ${Fmt.mesAno(mes)}',
                              conteudo: CsvExporter.gerar(lista, ctx, mes: mes),
                            ),
                            icon: const Icon(Icons.file_download_outlined),
                            label: const Text('Exportar este mês'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({required this.rotulo, required this.valor, this.negrito = false});

  final String rotulo;
  final double valor;
  final bool negrito;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(rotulo,
                style: TextStyle(fontWeight: negrito ? FontWeight.w700 : FontWeight.normal)),
          ),
          MoneyText(valor, comSinal: false),
        ],
      ),
    );
  }
}
