import 'package:flutter/material.dart';

import '../models/finance_context.dart';

/// Tema derivado do contexto ativo.
///
/// A cor do contexto vira a semente do ColorScheme do Material 3. Quando o
/// usuário troca de contexto, o MaterialApp anima a troca de tema e TODA a
/// interface muda de cor: o contexto é visto, não lembrado (Nielsen, 1994).
class AppTheme {
  AppTheme._();

  static const receitaCor = Color(0xFF1B8A4B);
  static const despesaCor = Color(0xFFC0392B);

  static ThemeData forContext(FinanceContext ctx) {
    final scheme = ColorScheme.fromSeed(
      seedColor: ctx.color,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF6F7F9),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFFF6F7F9),
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
