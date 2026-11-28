import 'package:flutter/material.dart';

/// Os três contextos financeiros do aplicativo.
///
/// Cada contexto tem nome, cor e ícone próprios. A cor é usada como
/// semente do tema (ver `AppTheme.forContext`), de modo que o usuário
/// sempre enxerga em qual contexto está (dor D1).
enum FinanceContext {
  pessoal('Pessoal', Color(0xFF0E9F8A), Icons.person_outline),
  empresa('Empresa', Color(0xFFD9822B), Icons.storefront_outlined),
  familia('Família', Color(0xFF2F6FA3), Icons.diversity_3_outlined);

  const FinanceContext(this.label, this.color, this.icon);

  final String label;
  final Color color;
  final IconData icon;

  /// Converte o nome salvo no armazenamento de volta para o enum.
  static FinanceContext fromName(String? name) {
    return FinanceContext.values.firstWhere(
      (c) => c.name == name,
      orElse: () => FinanceContext.pessoal,
    );
  }
}
