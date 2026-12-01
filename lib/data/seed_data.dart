import '../models/finance_context.dart';
import '../models/goal.dart';
import '../models/participant.dart';
import '../models/transaction.dart';

/// Dados de exemplo para a demonstração, inspirados nas personas do Bloco 2
/// (Marina, designer MEI que divide a casa com o companheiro).
class SeedData {
  SeedData({
    required this.transacoes,
    required this.metas,
    required this.participantes,
  });

  final List<FinanceTransaction> transacoes;
  final List<Goal> metas;
  final List<Participant> participantes;

  static const idUsuario = 'p-usuario';
  static const idParceiro = 'p-parceiro';

  factory SeedData.gerar({required String nomeUsuario, required DateTime agora}) {
    final participantes = [
      Participant(id: idUsuario, nome: nomeUsuario, renda: 2400),
      Participant(id: idParceiro, nome: 'Lucas', renda: 2100),
    ];

    final transacoes = <FinanceTransaction>[];
    var contador = 0;

    // Variação determinística de -10% a +10%, para os gráficos não ficarem retos.
    double variar(double base, int mes, int item) {
      final fator = ((mes * 37 + item * 11) % 9 - 4) / 40;
      return (base * (1 + fator) * 100).roundToDouble() / 100;
    }

    void add({
      required String descricao,
      required double valor,
      required TransactionType tipo,
      required String categoria,
      required DateTime data,
      required FinanceContext contexto,
      FinanceContext? rateio,
      int percentual = 100,
      String? pagoPor,
    }) {
      if (data.isAfter(agora)) return;
      transacoes.add(FinanceTransaction(
        id: 'seed-${contador++}',
        descricao: descricao,
        valor: valor,
        tipo: tipo,
        categoria: categoria,
        data: data,
        contexto: contexto,
        contextoRateio: rateio,
        percentualPrincipal: percentual,
        pagoPorId: pagoPor,
      ));
    }

    const receita = TransactionType.receita;
    const despesa = TransactionType.despesa;
    const pessoal = FinanceContext.pessoal;
    const empresa = FinanceContext.empresa;
    const familia = FinanceContext.familia;

    for (var i = 5; i >= 0; i--) {
      // No mês atual, lançamentos de dias que ainda não chegaram vão para
      // hoje. Assim o painel nunca abre zerado (por exemplo, no dia 1º).
      DateTime dia(int d) => i == 0
          ? DateTime(agora.year, agora.month, d > agora.day ? agora.day : d)
          : DateTime(agora.year, agora.month - i, d, 10);

      // Empresa (MEI): receita irregular por projeto.
      add(descricao: 'Projeto de identidade visual', valor: variar(2200, i, 1),
          tipo: receita, categoria: 'Serviços', data: dia(3), contexto: empresa);
      if (i.isEven) {
        add(descricao: 'Landing page para cliente', valor: variar(1200, i, 2),
            tipo: receita, categoria: 'Serviços', data: dia(18), contexto: empresa);
      }
      add(descricao: 'DAS MEI', valor: 86.05, tipo: despesa,
          categoria: 'Impostos', data: dia(20), contexto: empresa);
      add(descricao: 'Assinatura de software de design', valor: 89.00,
          tipo: despesa, categoria: 'Fornecedores', data: dia(8), contexto: empresa);
      add(descricao: 'Internet (uso misto)', valor: 120.00, tipo: despesa,
          categoria: 'Fornecedores', data: dia(10), contexto: empresa,
          rateio: pessoal, percentual: 70);
      add(descricao: 'Pró-labore', valor: 1800.00, tipo: despesa,
          categoria: 'Outros', data: dia(5), contexto: empresa);

      // Pessoal.
      add(descricao: 'Pró-labore recebido', valor: 1800.00, tipo: receita,
          categoria: 'Pró-labore', data: dia(5), contexto: pessoal);
      add(descricao: 'Academia', valor: 89.90, tipo: despesa,
          categoria: 'Saúde', data: dia(6), contexto: pessoal);
      add(descricao: 'Transporte por aplicativo', valor: variar(140, i, 3),
          tipo: despesa, categoria: 'Transporte', data: dia(14), contexto: pessoal);
      add(descricao: 'Cinema e restaurante', valor: variar(120, i, 4),
          tipo: despesa, categoria: 'Lazer', data: dia(22), contexto: pessoal);
      if (i % 3 == 0) {
        add(descricao: 'Curso online', valor: 79.90, tipo: despesa,
            categoria: 'Educação', data: dia(12), contexto: pessoal);
      }
      add(descricao: 'Transferência para a casa', valor: 1000.00, tipo: despesa,
          categoria: 'Moradia', data: dia(7), contexto: pessoal);

      // Família (orçamento conjunto).
      add(descricao: 'Aporte de ${participantes[0].nome}', valor: 1000.00,
          tipo: receita, categoria: 'Outros', data: dia(7), contexto: familia,
          pagoPor: idUsuario);
      add(descricao: 'Aporte de Lucas', valor: 900.00, tipo: receita,
          categoria: 'Outros', data: dia(7), contexto: familia, pagoPor: idParceiro);
      add(descricao: 'Aluguel', valor: 950.00, tipo: despesa,
          categoria: 'Moradia', data: dia(10), contexto: familia, pagoPor: idUsuario);
      add(descricao: 'Mercado do mês', valor: variar(620, i, 5), tipo: despesa,
          categoria: 'Alimentação', data: dia(12), contexto: familia,
          pagoPor: idParceiro);
      add(descricao: 'Conta de luz', valor: variar(140, i, 6), tipo: despesa,
          categoria: 'Moradia', data: dia(15), contexto: familia,
          pagoPor: idUsuario);
      add(descricao: 'Passeio de fim de semana', valor: variar(110, i, 7),
          tipo: despesa, categoria: 'Lazer', data: dia(24), contexto: familia,
          pagoPor: idParceiro);
    }

    DateTime emMeses(int m) => DateTime(agora.year, agora.month + m, 28);

    final metas = [
      Goal(id: 'seed-meta-1', contexto: pessoal, titulo: 'Reserva de emergência',
          valorAlvo: 5000, valorAtual: 1200, prazo: emMeses(10),
          responsavel: participantes[0].nome),
      Goal(id: 'seed-meta-2', contexto: empresa, titulo: 'Notebook novo para trabalho',
          valorAlvo: 3500, valorAtual: 800, prazo: emMeses(9),
          responsavel: participantes[0].nome),
      Goal(id: 'seed-meta-3', contexto: familia, titulo: 'Viagem de férias',
          valorAlvo: 3000, valorAtual: 900, prazo: emMeses(8),
          responsavel: 'Lucas'),
      Goal(id: 'seed-meta-4', contexto: familia, titulo: 'Troca do sofá',
          valorAlvo: 1800, valorAtual: 400, prazo: emMeses(5),
          responsavel: participantes[0].nome),
    ];

    return SeedData(
      transacoes: transacoes,
      metas: metas,
      participantes: participantes,
    );
  }
}
