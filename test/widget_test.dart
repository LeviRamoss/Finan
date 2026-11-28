// Teste de fumaça: o app abre sem erros.
// (Este arquivo também impede que o `flutter create .` gere o teste padrão
// do contador, que não existe neste projeto.)
import 'package:contexto_financas/screens/shell/home_shell.dart';
import 'package:flutter_test/flutter_test.dart';

import 'widget/test_helpers.dart';

void main() {
  testWidgets('o app abre no painel quando o usuário já está logado', (tester) async {
    definirTela(tester, telaCelular);
    final state = await estadoLogado();
    await abrirApp(tester, state);
    expect(find.byType(HomeShell), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
