import 'package:contexto_financas/models/finance_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

Future<void> abrirNovoLancamento(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('fab-novo-lancamento')));
  await tester.pumpAndSettle();
}

/// O formulário é uma ListView: itens fora da tela ainda não foram
/// construídos, então é preciso rolar até eles antes de tocar.
Future<void> rolarAte(WidgetTester tester, Finder alvo) async {
  final lista = find.descendant(
    of: find.byKey(const Key('lista-formulario-lancamento')),
    matching: find.byType(Scrollable),
  ).first;
  await tester.scrollUntilVisible(alvo, 200, scrollable: lista);
  await tester.pumpAndSettle();
}

Future<void> tocarSalvar(WidgetTester tester) async {
  final botao = find.byKey(const Key('botao-salvar-lancamento'));
  await rolarAte(tester, botao);
  await tester.tap(botao);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('formulário vazio mostra os erros de validação e não salva', (tester) async {
    definirTela(tester, telaCelular);
    final state = await estadoLogado();
    final antes = state.transacoes.length;
    await abrirApp(tester, state);
    await abrirNovoLancamento(tester);

    expect(find.text('Será salvo em Pessoal.'), findsOneWidget);
    await tocarSalvar(tester);

    expect(find.text('Informe o valor'), findsOneWidget);
    expect(find.text('Escolha uma categoria'), findsOneWidget);
    expect(state.transacoes.length, antes);
  });

  testWidgets('lançamento em três toques: valor, categoria e salvar (D2)', (tester) async {
    definirTela(tester, telaCelular);
    final state = await estadoLogado();
    final antes = state.transacoes.length;
    await abrirApp(tester, state);
    await abrirNovoLancamento(tester);

    await tester.enterText(find.byKey(const Key('campo-valor')), '89,90');
    await tester.tap(find.byKey(const Key('categoria-Alimentação')));
    await tocarSalvar(tester);

    expect(state.transacoes.length, antes + 1);
    final nova = state.transacoes.last;
    expect(nova.valor, 89.90);
    expect(nova.categoria, 'Alimentação');
    expect(nova.descricao, 'Alimentação'); // descrição vazia usa a categoria
    expect(nova.contexto, FinanceContext.pessoal);
    expect(find.text('Lançamento salvo em Pessoal'), findsOneWidget);
  });

  testWidgets('rateio no ato do registro divide o valor entre dois contextos (D4)',
      (tester) async {
    definirTela(tester, telaCelular);
    final state = await estadoLogado();
    await abrirApp(tester, state);
    await abrirNovoLancamento(tester);

    await tester.enterText(find.byKey(const Key('campo-valor')), '100');
    await tester.tap(find.byKey(const Key('categoria-Fornecedores')));

    final rateio = find.byKey(const Key('switch-rateio'));
    await rolarAte(tester, rateio);
    await tester.tap(rateio);
    await tester.pumpAndSettle();

    // Padrão: 70% no contexto atual, 30% no outro.
    final resumo = find.byKey(const Key('resumo-rateio'));
    await rolarAte(tester, resumo);
    expect(find.descendant(of: resumo, matching: find.text('R\$ 70,00')), findsOneWidget);
    expect(find.descendant(of: resumo, matching: find.text('R\$ 30,00')), findsOneWidget);

    await tocarSalvar(tester);

    final nova = state.transacoes.last;
    expect(nova.temRateio, isTrue);
    expect(nova.contexto, FinanceContext.pessoal);
    expect(nova.contextoRateio, FinanceContext.empresa);
    expect(nova.valorPara(FinanceContext.pessoal), closeTo(70, 0.001));
    expect(nova.valorPara(FinanceContext.empresa), closeTo(30, 0.001));
  });

  testWidgets('busca filtra a lista de lançamentos', (tester) async {
    definirTela(tester, telaCelular);
    final state = await estadoLogado();
    await abrirApp(tester, state);

    final nav = find.byKey(const Key('nav-inferior'));
    await tester.tap(find.descendant(of: nav, matching: find.text('Lançamentos')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('campo-busca')), 'academia');
    await tester.pumpAndSettle();

    final esperado = state.transacoesDoContexto
        .where((t) => t.descricao.toLowerCase().contains('academia'))
        .length;
    expect(esperado, greaterThan(0));
    expect(find.text('$esperado lançamento(s)'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('campo-busca')), 'xyz-nao-existe');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('filtro-sem-resultado')), findsOneWidget);
  });
}
