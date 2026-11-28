import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../models/transaction.dart';
import '../../services/csv_exporter.dart';
import '../../state/app_scope.dart';
import '../../widgets/common.dart';
import 'exportar_dialog.dart';

/// Tela 13 · Comprovante do lançamento.
///
/// Mostra o registro em formato de recibo (com o rateio entre contextos e
/// quem pagou) e permite copiar o comprovante em texto ou exportar o CSV do
/// mês do lançamento.
class ComprovanteScreen extends StatelessWidget {
  const ComprovanteScreen({super.key, required this.id});

  final String id;

  /// Versão em texto do comprovante, para colar em e-mail ou mensagem.
  static String gerarTexto(FinanceTransaction t, {String? pagoPor, required DateTime geradoEm}) {
    final linhas = <String>[
      'COMPROVANTE DE LANÇAMENTO',
      'Contexto Finanças',
      '-----------------------------',
      'Código: ${t.id}',
      'Data: ${Fmt.data(t.data)}',
      'Descrição: ${t.descricao}',
      'Categoria: ${t.categoria}',
      'Tipo: ${t.tipo.label}',
      'Valor total: ${Fmt.moeda(t.valor)}',
      if (t.temRateio) ...[
        'Rateio:',
        '  ${t.contexto.label} (${t.percentualPrincipal}%): ${Fmt.moeda(t.valorPara(t.contexto))}',
        '  ${t.contextoRateio!.label} (${100 - t.percentualPrincipal}%): '
            '${Fmt.moeda(t.valorPara(t.contextoRateio!))}',
      ] else
        'Contexto: ${t.contexto.label}',
      if (pagoPor != null)
        '${t.tipo == TransactionType.receita ? 'Recebido' : 'Pago'} por: $pagoPor',
      if (t.observacao.isNotEmpty) 'Observação: ${t.observacao}',
      '-----------------------------',
      'Gerado em ${Fmt.dataHora(geradoEm)}',
    ];
    return linhas.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final t = state.transacaoPorId(id);

    if (t == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Comprovante')),
        body: const EmptyState(
          icone: Icons.receipt_outlined,
          titulo: 'Comprovante indisponível',
          mensagem: 'O lançamento foi excluído.',
        ),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final pagoPor = state.participantePorId(t.pagoPorId)?.nome;
    final geradoEm = state.relogio();

    Widget linha(String rotulo, String valor, {bool destaque = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 120,
                child: Text(rotulo, style: TextStyle(color: scheme.onSurfaceVariant)),
              ),
              Expanded(
                child: Text(
                  valor,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontWeight: destaque ? FontWeight.w800 : FontWeight.w500,
                    fontSize: destaque ? 18 : 14,
                  ),
                ),
              ),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Comprovante')),
      body: ResponsiveCenter(
        maxWidth: 520,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              key: const Key('cartao-comprovante'),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.check_circle, color: scheme.primary, size: 48),
                  const SizedBox(height: 8),
                  Text('Lançamento registrado',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  Text('Contexto Finanças',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 16),
                  const Divider(),
                  linha('Valor total', Fmt.moeda(t.valor), destaque: true),
                  linha('Tipo', t.tipo.label),
                  linha('Descrição', t.descricao),
                  linha('Categoria', t.categoria),
                  linha('Data', Fmt.data(t.data)),
                  if (t.temRateio) ...[
                    linha('${t.contexto.label} (${t.percentualPrincipal}%)',
                        Fmt.moeda(t.valorPara(t.contexto))),
                    linha('${t.contextoRateio!.label} (${100 - t.percentualPrincipal}%)',
                        Fmt.moeda(t.valorPara(t.contextoRateio!))),
                  ] else
                    linha('Contexto', t.contexto.label),
                  if (pagoPor != null)
                    linha(t.tipo == TransactionType.receita ? 'Recebido por' : 'Pago por', pagoPor),
                  if (t.observacao.isNotEmpty) linha('Observação', t.observacao),
                  const Divider(),
                  linha('Código', t.id),
                  Text('Gerado em ${Fmt.dataHora(geradoEm)}',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const Key('botao-copiar-comprovante'),
              onPressed: () => mostrarExportacao(
                context,
                titulo: 'Comprovante em texto',
                conteudo: gerarTexto(t, pagoPor: pagoPor, geradoEm: geradoEm),
              ),
              icon: const Icon(Icons.share_outlined),
              label: const Text('Compartilhar comprovante'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => mostrarExportacao(
                context,
                titulo: 'CSV · ${t.contexto.label} · ${Fmt.mesAno(t.data)}',
                conteudo: CsvExporter.gerar(state.transacoes, t.contexto, mes: t.data),
              ),
              icon: const Icon(Icons.table_view_outlined),
              label: const Text('Exportar CSV do mês'),
            ),
          ],
        ),
      ),
    );
  }
}
