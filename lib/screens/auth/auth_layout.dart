import 'package:flutter/material.dart';

import '../../models/finance_context.dart';

/// Layout comum de Login e Cadastro.
///
/// No celular é uma coluna rolável. Em telas largas (≥ 900 px) ganha um
/// painel lateral de apresentação, aproveitando o espaço.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.child,
    this.mostrarVoltar = false,
  });

  final String titulo;
  final String subtitulo;
  final Widget child;
  final bool mostrarVoltar;

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= 900;

    final formulario = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!largo) ...[
                const _Marca(),
                const SizedBox(height: 32),
              ],
              Text(
                titulo,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(subtitulo,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              const SizedBox(height: 24),
              child,
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: mostrarVoltar ? AppBar() : null,
      body: SafeArea(
        child: largo
            ? Row(
                children: [
                  const Expanded(child: _PainelLateral()),
                  Expanded(child: formulario),
                ],
              )
            : formulario,
      ),
    );
  }
}

/// Validação de e-mail compartilhada por Login e Cadastro.
String? validarEmail(String? v) {
  final email = (v ?? '').trim();
  if (email.isEmpty) return 'Informe o e-mail';
  final valido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  return valido ? null : 'E-mail inválido';
}

class _Marca extends StatelessWidget {
  const _Marca();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final c in FinanceContext.values)
          Container(
            margin: const EdgeInsets.only(right: 4),
            width: 12,
            height: 28,
            decoration: BoxDecoration(color: c.color, borderRadius: BorderRadius.circular(4)),
          ),
        const SizedBox(width: 8),
        Flexible(
          child: Text('Contexto Finanças',
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}

class _PainelLateral extends StatelessWidget {
  const _PainelLateral();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.primaryContainer,
      padding: const EdgeInsets.all(48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Marca(),
          const SizedBox(height: 32),
          for (final c in FinanceContext.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: c.color,
                    child: Icon(c.icon, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Text(c.label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'Cada contexto com seu saldo. Nada somado, nada misturado.',
            style: TextStyle(fontSize: 16, color: scheme.onPrimaryContainer),
          ),
        ],
      ),
    );
  }
}
