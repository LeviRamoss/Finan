import '../models/finance_context.dart';
import '../models/participant.dart';
import '../models/transaction.dart';

/// Resumo do fluxo de caixa de um mês em um contexto.
class MonthlyFlow {
  MonthlyFlow({required this.mes, required this.entradas, required this.saidas});

  final DateTime mes;
  final double entradas;
  final double saidas;

  double get resultado => entradas - saidas;
}

/// Situação de um participante na divisão da Família.
class ShareStatus {
  ShareStatus({
    required this.participante,
    required this.proporcao,
    required this.devido,
    required this.pago,
  });

  final Participant participante;

  /// Fração da renda total da casa (0 a 1).
  final double proporcao;

  /// Quanto essa pessoa deveria pagar das despesas, pela proporção da renda.
  final double devido;

  /// Quanto ela de fato pagou.
  final double pago;

  /// Positivo: pagou a mais e tem a receber. Negativo: deve acertar.
  double get saldoAcerto => pago - devido;

  double get progresso => devido <= 0 ? 1 : (pago / devido).clamp(0, 1).toDouble();
}

/// Regras de negócio puras, sem Flutter, fáceis de testar.
class FinanceCalculator {
  FinanceCalculator._();

  static bool mesmoMes(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  static Iterable<FinanceTransaction> doContexto(
    Iterable<FinanceTransaction> lista,
    FinanceContext ctx,
  ) =>
      lista.where((t) => t.pertenceA(ctx));

  /// Saldo acumulado de um contexto. Nunca soma contextos diferentes (D3).
  static double saldo(Iterable<FinanceTransaction> lista, FinanceContext ctx) {
    var total = 0.0;
    for (final t in lista) {
      total += t.valorComSinalPara(ctx);
    }
    return total;
  }

  static double entradasDoMes(
    Iterable<FinanceTransaction> lista,
    FinanceContext ctx,
    DateTime mes,
  ) =>
      _somaDoMes(lista, ctx, mes, TransactionType.receita);

  static double saidasDoMes(
    Iterable<FinanceTransaction> lista,
    FinanceContext ctx,
    DateTime mes,
  ) =>
      _somaDoMes(lista, ctx, mes, TransactionType.despesa);

  static double _somaDoMes(
    Iterable<FinanceTransaction> lista,
    FinanceContext ctx,
    DateTime mes,
    TransactionType tipo,
  ) {
    var total = 0.0;
    for (final t in lista) {
      if (t.tipo == tipo && mesmoMes(t.data, mes)) {
        total += t.valorPara(ctx);
      }
    }
    return total;
  }

  /// Fluxo dos últimos [quantidade] meses, do mais antigo para o mais recente.
  static List<MonthlyFlow> fluxoMensal(
    Iterable<FinanceTransaction> lista,
    FinanceContext ctx,
    DateTime referencia, {
    int quantidade = 6,
  }) {
    final resultado = <MonthlyFlow>[];
    for (var i = quantidade - 1; i >= 0; i--) {
      final mes = DateTime(referencia.year, referencia.month - i);
      resultado.add(MonthlyFlow(
        mes: mes,
        entradas: entradasDoMes(lista, ctx, mes),
        saidas: saidasDoMes(lista, ctx, mes),
      ));
    }
    return resultado;
  }

  /// Despesas do mês agrupadas por categoria, da maior para a menor.
  static List<MapEntry<String, double>> despesasPorCategoria(
    Iterable<FinanceTransaction> lista,
    FinanceContext ctx,
    DateTime mes,
  ) {
    final mapa = <String, double>{};
    for (final t in lista) {
      if (t.tipo == TransactionType.despesa && mesmoMes(t.data, mes)) {
        final v = t.valorPara(ctx);
        if (v > 0) mapa[t.categoria] = (mapa[t.categoria] ?? 0) + v;
      }
    }
    final entradas = mapa.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entradas;
  }

  /// Divisão das despesas da Família proporcional à renda (D5).
  static List<ShareStatus> divisaoProporcional(
    Iterable<FinanceTransaction> lista,
    List<Participant> participantes,
    DateTime mes,
  ) {
    if (participantes.isEmpty) return [];
    final rendaTotal = participantes.fold<double>(0, (s, p) => s + p.renda);
    final despesas = saidasDoMes(lista, FinanceContext.familia, mes);

    return participantes.map((p) {
      final proporcao = rendaTotal <= 0
          ? 1 / participantes.length
          : p.renda / rendaTotal;
      var pago = 0.0;
      for (final t in lista) {
        if (t.tipo == TransactionType.despesa &&
            t.pagoPorId == p.id &&
            mesmoMes(t.data, mes)) {
          pago += t.valorPara(FinanceContext.familia);
        }
      }
      return ShareStatus(
        participante: p,
        proporcao: proporcao,
        devido: despesas * proporcao,
        pago: pago,
      );
    }).toList();
  }

  /// Meses (do mais recente para o mais antigo) que têm algum lançamento.
  static List<DateTime> mesesComMovimento(
    Iterable<FinanceTransaction> lista,
    FinanceContext ctx,
  ) {
    final chaves = <int>{};
    for (final t in lista) {
      if (t.pertenceA(ctx)) chaves.add(t.data.year * 12 + (t.data.month - 1));
    }
    final ordenadas = chaves.toList()..sort((a, b) => b.compareTo(a));
    return ordenadas.map((k) => DateTime(k ~/ 12, k % 12 + 1)).toList();
  }
}
