import 'package:contexto_financas/models/finance_context.dart';
import 'package:contexto_financas/models/goal.dart';
import 'package:contexto_financas/models/participant.dart';
import 'package:contexto_financas/models/transaction.dart';
import 'package:contexto_financas/services/finance_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

FinanceTransaction tx({
  required String id,
  required double valor,
  required TransactionType tipo,
  required FinanceContext ctx,
  DateTime? data,
  FinanceContext? rateio,
  int pct = 100,
  String categoria = 'Outros',
  String? pagoPor,
}) {
  return FinanceTransaction(
    id: id,
    descricao: id,
    valor: valor,
    tipo: tipo,
    categoria: categoria,
    data: data ?? DateTime(2026, 11, 10),
    contexto: ctx,
    contextoRateio: rateio,
    percentualPrincipal: pct,
    pagoPorId: pagoPor,
  );
}

void main() {
  const pessoal = FinanceContext.pessoal;
  const empresa = FinanceContext.empresa;
  const familia = FinanceContext.familia;
  const receita = TransactionType.receita;
  const despesa = TransactionType.despesa;
  final novembro = DateTime(2026, 11);

  group('Rateio entre contextos (D4)', () {
    final internet = tx(id: 'internet', valor: 150, tipo: despesa, ctx: empresa, rateio: pessoal, pct: 70);

    test('divide o valor pelo percentual', () {
      expect(internet.valorPara(empresa), closeTo(105, 0.001));
      expect(internet.valorPara(pessoal), closeTo(45, 0.001));
      expect(internet.valorPara(familia), 0);
    });

    test('a soma das partes é igual ao valor total', () {
      final soma = FinanceContext.values.fold<double>(0, (s, c) => s + internet.valorPara(c));
      expect(soma, closeTo(150, 0.001));
    });

    test('despesa entra negativa no saldo de cada contexto', () {
      expect(internet.valorComSinalPara(empresa), closeTo(-105, 0.001));
      expect(internet.valorComSinalPara(pessoal), closeTo(-45, 0.001));
    });

    test('rateio com o próprio contexto é ignorado', () {
      final t = tx(id: 'x', valor: 100, tipo: despesa, ctx: pessoal, rateio: pessoal, pct: 50);
      expect(t.temRateio, isFalse);
      expect(t.valorPara(pessoal), 100);
    });
  });

  group('Saldo por contexto (D3)', () {
    final lista = [
      tx(id: 'r1', valor: 5000, tipo: receita, ctx: empresa),
      tx(id: 'd1', valor: 1000, tipo: despesa, ctx: empresa),
      tx(id: 'r2', valor: 3000, tipo: receita, ctx: pessoal),
      tx(id: 'd2', valor: 200, tipo: despesa, ctx: empresa, rateio: pessoal, pct: 50),
    ];

    test('cada contexto tem saldo próprio, sem somar os outros', () {
      expect(FinanceCalculator.saldo(lista, empresa), closeTo(3900, 0.001));
      expect(FinanceCalculator.saldo(lista, pessoal), closeTo(2900, 0.001));
      expect(FinanceCalculator.saldo(lista, familia), 0);
    });

    test('entradas e saídas do mês só consideram o mês pedido', () {
      final outubro = [
        ...lista,
        tx(id: 'antigo', valor: 999, tipo: receita, ctx: empresa, data: DateTime(2026, 10, 5)),
      ];
      expect(FinanceCalculator.entradasDoMes(outubro, empresa, novembro), 5000);
      expect(FinanceCalculator.saidasDoMes(outubro, empresa, novembro), closeTo(1100, 0.001));
    });
  });

  test('fluxo mensal devolve N meses em ordem cronológica, atravessando o ano', () {
    final lista = [
      tx(id: 'jan', valor: 100, tipo: receita, ctx: pessoal, data: DateTime(2027, 1, 5)),
      tx(id: 'dez', valor: 50, tipo: despesa, ctx: pessoal, data: DateTime(2026, 12, 5)),
    ];
    final fluxo = FinanceCalculator.fluxoMensal(lista, pessoal, DateTime(2027, 1), quantidade: 3);
    expect(fluxo.map((f) => '${f.mes.year}-${f.mes.month}'), ['2026-11', '2026-12', '2027-1']);
    expect(fluxo.last.entradas, 100);
    expect(fluxo[1].saidas, 50);
    expect(fluxo[1].resultado, -50);
  });

  test('despesas por categoria vêm ordenadas da maior para a menor', () {
    final lista = [
      tx(id: 'a', valor: 100, tipo: despesa, ctx: pessoal, categoria: 'Lazer'),
      tx(id: 'b', valor: 300, tipo: despesa, ctx: pessoal, categoria: 'Moradia'),
      tx(id: 'c', valor: 50, tipo: despesa, ctx: pessoal, categoria: 'Lazer'),
      tx(id: 'd', valor: 900, tipo: receita, ctx: pessoal, categoria: 'Salário'),
    ];
    final r = FinanceCalculator.despesasPorCategoria(lista, pessoal, novembro);
    expect(r.map((e) => e.key), ['Moradia', 'Lazer']);
    expect(r.last.value, 150);
  });

  group('Divisão proporcional à renda (D5)', () {
    final ana = Participant(id: 'ana', nome: 'Ana', renda: 6000);
    final bia = Participant(id: 'bia', nome: 'Bia', renda: 4000);
    final lista = [
      tx(id: 'aluguel', valor: 2000, tipo: despesa, ctx: familia, pagoPor: 'ana'),
      tx(id: 'mercado', valor: 1000, tipo: despesa, ctx: familia, pagoPor: 'bia'),
    ];

    test('cada um deve a fração da própria renda', () {
      final r = FinanceCalculator.divisaoProporcional(lista, [ana, bia], novembro);
      expect(r[0].proporcao, closeTo(0.6, 0.0001));
      expect(r[0].devido, closeTo(1800, 0.001));
      expect(r[1].devido, closeTo(1200, 0.001));
    });

    test('calcula quem pagou a mais e quem deve acertar', () {
      final r = FinanceCalculator.divisaoProporcional(lista, [ana, bia], novembro);
      expect(r[0].saldoAcerto, closeTo(200, 0.001)); // Ana pagou 2000, devia 1800
      expect(r[1].saldoAcerto, closeTo(-200, 0.001)); // Bia pagou 1000, devia 1200
    });

    test('sem renda informada, divide igualmente', () {
      final semRenda = [ana.copyWith(renda: 0), bia.copyWith(renda: 0)];
      final r = FinanceCalculator.divisaoProporcional(lista, semRenda, novembro);
      expect(r[0].devido, closeTo(1500, 0.001));
    });

    test('lista vazia de participantes não quebra', () {
      expect(FinanceCalculator.divisaoProporcional(lista, [], novembro), isEmpty);
    });
  });

  group('Metas com prazo e próxima parcela (D6)', () {
    final meta = Goal(
      id: 'm',
      contexto: pessoal,
      titulo: 'Reserva',
      valorAlvo: 12000,
      valorAtual: 3000,
      prazo: DateTime(2027, 8, 30),
      responsavel: 'Ana',
    );

    test('próxima parcela = faltante / meses restantes', () {
      final agora = DateTime(2026, 11, 15);
      expect(meta.mesesRestantes(agora), 9);
      expect(meta.proximaParcela(agora), closeTo(1000, 0.001));
      expect(meta.progresso, closeTo(0.25, 0.0001));
    });

    test('prazo vencido conta como 1 mês e meta concluída não tem parcela', () {
      expect(meta.mesesRestantes(DateTime(2028, 1, 1)), 1);
      final concluida = meta.copyWith(valorAtual: 12500);
      expect(concluida.concluida, isTrue);
      expect(concluida.proximaParcela(DateTime(2026, 11, 15)), 0);
      expect(concluida.progresso, 1);
    });
  });

  test('meses com movimento vêm do mais recente para o mais antigo', () {
    final lista = [
      tx(id: 'a', valor: 1, tipo: receita, ctx: pessoal, data: DateTime(2026, 9, 1)),
      tx(id: 'b', valor: 1, tipo: receita, ctx: pessoal, data: DateTime(2026, 11, 1)),
      tx(id: 'c', valor: 1, tipo: receita, ctx: pessoal, data: DateTime(2026, 11, 20)),
      tx(id: 'd', valor: 1, tipo: receita, ctx: empresa, data: DateTime(2026, 10, 1)),
    ];
    final meses = FinanceCalculator.mesesComMovimento(lista, pessoal);
    expect(meses, [DateTime(2026, 11), DateTime(2026, 9)]);
  });
}
