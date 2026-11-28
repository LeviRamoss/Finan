import 'package:flutter/material.dart';

import '../screens/auth/cadastro_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/lancamentos/detalhe_lancamento_screen.dart';
import '../screens/lancamentos/novo_lancamento_screen.dart';
import '../screens/metas/divisao_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/relatorios/comprovante_screen.dart';
import '../screens/relatorios/historico_screen.dart';
import '../screens/shell/home_shell.dart';

/// Nomes das rotas e a fábrica de telas. Navegação nomeada (Navigator 1.0),
/// que é a abordagem vista na disciplina.
class Routes {
  Routes._();

  static const onboarding = '/onboarding';
  static const login = '/login';
  static const cadastro = '/cadastro';
  static const home = '/home';
  static const novoLancamento = '/lancamento/novo';
  static const detalheLancamento = '/lancamento/detalhe';
  static const comprovante = '/comprovante';
  static const historico = '/historico';
  static const divisao = '/divisao';

  static Route<dynamic>? gerar(RouteSettings settings) {
    Widget? tela;
    switch (settings.name) {
      case onboarding:
        tela = const OnboardingScreen();
      case login:
        tela = const LoginScreen();
      case cadastro:
        tela = const CadastroScreen();
      case home:
        tela = const HomeShell();
      case novoLancamento:
        // Argumento opcional: id do lançamento a editar.
        tela = NovoLancamentoScreen(idEdicao: settings.arguments as String?);
      case detalheLancamento:
        tela = DetalheLancamentoScreen(id: settings.arguments! as String);
      case comprovante:
        tela = ComprovanteScreen(id: settings.arguments! as String);
      case historico:
        tela = const HistoricoScreen();
      case divisao:
        tela = const DivisaoScreen();
    }
    final destino = tela;
    if (destino == null) return null;
    return MaterialPageRoute(builder: (_) => destino, settings: settings);
  }
}
