import 'package:contexto_financas/app.dart';
import 'package:contexto_financas/data/app_storage.dart';
import 'package:contexto_financas/screens/auth/cadastro_screen.dart';
import 'package:contexto_financas/screens/auth/login_screen.dart';
import 'package:contexto_financas/screens/onboarding/onboarding_screen.dart';
import 'package:contexto_financas/screens/shell/home_shell.dart';
import 'package:contexto_financas/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('primeira abertura: onboarding -> cadastro -> app', (tester) async {
    definirTela(tester, telaCelular);
    final state = AppState(storage: MemoryStorage(), relogio: () => dataDosTestes);
    await state.carregar();
    await tester.pumpWidget(ContextoFinancasApp(state: state));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    await tester.tap(find.byKey(const Key('botao-pular')));
    await tester.pumpAndSettle();

    expect(find.byType(CadastroScreen), findsOneWidget);
    await tester.enterText(find.byKey(const Key('cadastro-nome')), 'Marina Souza');
    await tester.enterText(find.byKey(const Key('cadastro-email')), 'marina@email.com');
    await tester.enterText(find.byKey(const Key('cadastro-senha')), '123456');
    await tester.enterText(find.byKey(const Key('cadastro-confirmacao')), '123456');
    final botao = find.byKey(const Key('botao-cadastrar'));
    await tester.ensureVisible(botao);
    await tester.pumpAndSettle();
    await tester.tap(botao);
    await tester.pumpAndSettle();

    expect(find.byType(HomeShell), findsOneWidget);
    expect(find.text('Olá, Marina!'), findsOneWidget);
  });

  testWidgets('cadastro recusa senhas diferentes', (tester) async {
    definirTela(tester, telaCelular);
    final state = AppState(storage: MemoryStorage(), relogio: () => dataDosTestes);
    await state.carregar();
    await state.concluirOnboarding();
    await abrirApp(tester, state);

    await tester.enterText(find.byKey(const Key('cadastro-nome')), 'Marina');
    await tester.enterText(find.byKey(const Key('cadastro-email')), 'marina@email.com');
    await tester.enterText(find.byKey(const Key('cadastro-senha')), '123456');
    await tester.enterText(find.byKey(const Key('cadastro-confirmacao')), '654321');
    final botao = find.byKey(const Key('botao-cadastrar'));
    await tester.ensureVisible(botao);
    await tester.pumpAndSettle();
    await tester.tap(botao);
    await tester.pumpAndSettle();

    expect(find.text('As senhas não conferem'), findsOneWidget);
    expect(state.usuario, isNull);
  });

  testWidgets('login: campos vazios, senha errada e senha certa', (tester) async {
    definirTela(tester, telaCelular);
    final state = await estadoLogado();
    await state.sair();
    await abrirApp(tester, state);

    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.tap(find.byKey(const Key('botao-entrar')));
    await tester.pumpAndSettle();
    expect(find.text('Informe o e-mail'), findsOneWidget);
    expect(find.text('Informe a senha'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-email')), 'marina@email.com');
    await tester.enterText(find.byKey(const Key('login-senha')), 'errada');
    await tester.tap(find.byKey(const Key('botao-entrar')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-erro')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-senha')), '123456');
    await tester.tap(find.byKey(const Key('botao-entrar')));
    await tester.pumpAndSettle();
    expect(find.byType(HomeShell), findsOneWidget);
  });

  testWidgets('estados vazios aparecem quando não há dados', (tester) async {
    definirTela(tester, telaCelular);
    final state = await estadoLogado(comDados: false);
    await abrirApp(tester, state);

    expect(find.byKey(const Key('painel-vazio')), findsOneWidget);

    final nav = find.byKey(const Key('nav-inferior'));
    await tester.tap(find.descendant(of: nav, matching: find.text('Lançamentos')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lancamentos-vazio')), findsOneWidget);

    await tester.tap(find.descendant(of: nav, matching: find.text('Metas')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('metas-vazio')), findsOneWidget);

    await tester.tap(find.descendant(of: nav, matching: find.text('Relatórios')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('relatorios-vazio')), findsOneWidget);
  });
}
