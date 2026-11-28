import 'package:flutter/widgets.dart';

import 'app_state.dart';

/// Disponibiliza o [AppState] para toda a árvore de widgets.
///
/// É um InheritedNotifier: quando o estado chama notifyListeners(), só os
/// widgets que usaram `AppScope.of(context)` são reconstruídos. Assim não
/// precisamos de pacote externo de gerenciamento de estado.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope não encontrado na árvore de widgets.');
    return scope!.notifier!;
  }

  /// Lê o estado sem se inscrever para reconstruções (uso em callbacks).
  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope não encontrado na árvore de widgets.');
    return scope!.notifier!;
  }
}
