import 'package:contexto_financas/app.dart';
import 'package:contexto_financas/data/app_storage.dart';
import 'package:contexto_financas/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Data fixa usada em todos os testes, para os resultados não dependerem
/// do dia em que o teste roda.
final dataDosTestes = DateTime(2026, 11, 15, 12);

/// Tamanhos de tela usados nos testes de responsividade.
const telaCelular = Size(400, 860);
const telaDesktop = Size(1280, 800);

/// Cria um estado já com onboarding visto e usuário logado.
Future<AppState> estadoLogado({bool comDados = true}) async {
  final state = AppState(storage: MemoryStorage(), relogio: () => dataDosTestes);
  await state.carregar();
  await state.concluirOnboarding();
  await state.cadastrar(
    nome: 'Marina Souza',
    email: 'marina@email.com',
    senha: '123456',
    comDadosDeExemplo: comDados,
  );
  return state;
}

/// Define o tamanho da tela do teste e restaura no final.
void definirTela(WidgetTester tester, Size tamanho) {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Monta o app inteiro com o estado informado.
Future<void> abrirApp(WidgetTester tester, AppState state) async {
  await tester.pumpWidget(ContextoFinancasApp(state: state));
  await tester.pumpAndSettle();
}
