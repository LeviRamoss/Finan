import 'package:flutter/material.dart';

import 'app.dart';
import 'data/app_storage.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState(storage: PrefsStorage());
  runApp(ContextoFinancasApp(state: state));
  await state.carregar();
}
