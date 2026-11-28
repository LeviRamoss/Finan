import 'package:contexto_financas/models/finance_context.dart';
import 'package:contexto_financas/models/transaction.dart';
import 'package:contexto_financas/services/csv_exporter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final lista = [
    FinanceTransaction(
      id: '1',
      descricao: 'Internet; fibra',
      valor: 150,
      tipo: TransactionType.despesa,
      categoria: 'Fornecedores',
      data: DateTime(2026, 11, 10),
      contexto: FinanceContext.empresa,
      contextoRateio: FinanceContext.pessoal,
      percentualPrincipal: 70,
    ),
    FinanceTransaction(
      id: '2',
      descricao: 'Projeto',
      valor: 3000,
      tipo: TransactionType.receita,
      categoria: 'Serviços',
      data: DateTime(2026, 11, 3),
      contexto: FinanceContext.empresa,
    ),
    FinanceTransaction(
      id: '3',
      descricao: 'Mês passado',
      valor: 10,
      tipo: TransactionType.receita,
      categoria: 'Outros',
      data: DateTime(2026, 10, 3),
      contexto: FinanceContext.empresa,
    ),
  ];

  test('gera cabeçalho e linhas em ordem de data, filtrando o mês', () {
    final csv = CsvExporter.gerar(lista, FinanceContext.empresa, mes: DateTime(2026, 11));
    final linhas = csv.split('\n');
    expect(linhas.first, CsvExporter.cabecalho);
    expect(linhas.length, 3);
    expect(linhas[1], startsWith('03/11/2026;Projeto;Serviços;Receita;3000.00;3000.00;'));
  });

  test('escapa campos com ponto e vírgula e mostra o rateio', () {
    final csv = CsvExporter.gerar(lista, FinanceContext.empresa, mes: DateTime(2026, 11));
    final linhaInternet = csv.split('\n')[2];
    expect(linhaInternet, contains('"Internet; fibra"'));
    expect(linhaInternet, contains('-105.00;150.00'));
    expect(linhaInternet, contains('Empresa 70% / Pessoal 30%'));
  });

  test('no outro contexto do rateio aparece só a parte dele', () {
    final csv = CsvExporter.gerar(lista, FinanceContext.pessoal);
    final linhas = csv.split('\n');
    expect(linhas.length, 2);
    expect(linhas[1], contains('-45.00;150.00'));
  });

  test('contexto sem lançamentos gera só o cabeçalho', () {
    expect(CsvExporter.gerar(lista, FinanceContext.familia), CsvExporter.cabecalho);
  });
}
