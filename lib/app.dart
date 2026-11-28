import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_theme.dart';
import 'core/routes.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/cadastro_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/shell/home_shell.dart';
import 'state/app_scope.dart';
import 'state/app_state.dart';

/// Raiz do aplicativo. O [AppScope] fica acima do MaterialApp (e portanto
/// acima do Navigator): o contexto ativo é estado global.
class ContextoFinancasApp extends StatelessWidget {
  const ContextoFinancasApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: const _ThemedApp(),
    );
  }
}

class _ThemedApp extends StatelessWidget {
  const _ThemedApp();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return MaterialApp(
      title: 'Contexto Finanças',
      debugShowCheckedModeBanner: false,
      // Tema derivado do contexto ativo: trocar o contexto troca a cor do app.
      theme: AppTheme.forContext(state.contextoAtivo),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      onGenerateRoute: Routes.gerar,
      home: const RootGate(),
    );
  }
}

/// Decide a primeira tela conforme o estado: onboarding, login/cadastro
/// ou o app em si.
class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (!state.carregado) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!state.onboardingVisto) return const OnboardingScreen();
    if (!state.logado) {
      return state.usuario == null ? const CadastroScreen() : const LoginScreen();
    }
    return const HomeShell();
  }
}
