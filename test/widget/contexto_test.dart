import 'package:contexto_financas/core/formatters.dart';
import 'package:contexto_financas/models/finance_context.dart';
import 'package:contexto_financas/services/finance_calculator.dart';
import 'package:contexto_financas/screens/shell/home_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('trocar o contexto troca saldo, título do cartão e cor do tema (D1/D3)',
      (tester) async {
    definirTela(tester, telaCelular);
    final state = await estadoLogado();
    await abrirApp(tester, state);

    expect(find.byType(HomeShell), findsOneWidget);
    expect(find.text('Saldo do contexto Pessoal'), findsOneWidget);
    final corPessoal = Theme.of(tester.element(find.byType(HomeShell))).colorScheme.primary;

    await tester.tap(find.byKey(const Key('ctx-empresa')));
    await tester.pumpAndSettle();

    expect(state.contextoAtivo, FinanceContext.empresa);
    expect(find.text('Saldo do contexto Empresa'), findsOneWidget);
    final saldoEmpresa = FinanceCalculator.saldo(state.transacoes, FinanceContext.empresa);
    final textoSaldo = tester.widget<Text>(find.byKey(const Key('valor-saldo')));
    expect(textoSaldo.data, Fmt.moeda(saldoEmpresa));

    final corEmpresa = Theme.of(tester.element(find.byType(HomeShell))).colorScheme.primary;
    expect(corEmpresa, isNot(corPessoal));
  });

  testWidgets('o contexto escolhido continua ativo ao trocar de aba', (tester) async {
    definirTela(tester, telaCelular);
    final state = await estadoLogado();
    await abrirApp(tester, state);

    await tester.tap(find.byKey(const Key('ctx-familia')));
    await tester.pumpAndSettle();

    final nav = find.byKey(const Key('nav-inferior'));
    await tester.tap(find.descendant(of: nav, matching: find.text('Metas')));
    await tester.pumpAndSettle();

    expect(state.contextoAtivo, FinanceContext.familia);
    // Na aba Metas da Família aparece o atalho para a divisão conjunta.
    expect(find.byKey(const Key('atalho-divisao')), findsOneWidget);
  });

  testWidgets('layout responsivo: barra inferior no celular, trilho lateral no desktop',
      (tester) async {
    final state = await estadoLogado();

    definirTela(tester, telaCelular);
    await abrirApp(tester, state);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    definirTela(tester, telaDesktop);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
