import '../core/formatters.dart';
import '../models/finance_context.dart';
import '../models/transaction.dart';

/// Gera o CSV de um contexto. Usa ponto e vírgula como separador, que é o
/// padrão do Excel em português.
class CsvExporter {
  CsvExporter._();

  static const cabecalho =
      'data;descricao;categoria;tipo;valor_no_contexto;valor_total;rateio';

  static String gerar(
    Iterable<FinanceTransaction> lista,
    FinanceContext ctx, {
    DateTime? mes,
  }) {
    final linhas = <String>[cabecalho];
    final filtrada = lista.where((t) {
      if (!t.pertenceA(ctx)) return false;
      if (mes == null) return true;
      return t.data.year == mes.year && t.data.month == mes.month;
    }).toList()
      ..sort((a, b) => a.data.compareTo(b.data));

    for (final t in filtrada) {
      final rateio = t.temRateio
          ? '${t.contexto.label} ${t.percentualPrincipal}% / '
              '${t.contextoRateio!.label} ${100 - t.percentualPrincipal}%'
          : '';
      linhas.add([
        Fmt.data(t.data),
        _escapar(t.descricao),
        _escapar(t.categoria),
        t.tipo.label,
        t.valorComSinalPara(ctx).toStringAsFixed(2),
        t.valor.toStringAsFixed(2),
        _escapar(rateio),
      ].join(';'));
    }
    return linhas.join('\n');
  }

  /// Coloca o campo entre aspas se ele tiver separador, aspas ou quebra de linha.
  static String _escapar(String campo) {
    if (campo.contains(';') || campo.contains('"') || campo.contains('\n')) {
      return '"${campo.replaceAll('"', '""')}"';
    }
    return campo;
  }
}
