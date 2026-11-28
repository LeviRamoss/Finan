import 'package:flutter/material.dart';

import '../models/finance_context.dart';
import '../state/app_scope.dart';

/// Seletor de contexto persistente (dor D1).
///
/// Fica no MESMO lugar em todas as telas principais (topo), mostra os três
/// contextos lado a lado e troca com um toque. Como o estado é global, a
/// troca vale para o app inteiro e o tema muda de cor junto.
class ContextSelector extends StatelessWidget {
  const ContextSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<FinanceContext>(
        key: const Key('seletor-contexto'),
        showSelectedIcon: false,
        segments: [
          for (final ctx in FinanceContext.values)
            ButtonSegment<FinanceContext>(
              value: ctx,
              icon: Icon(ctx.icon, size: 18),
              label: Text(ctx.label, key: Key('ctx-${ctx.name}')),
              tooltip: 'Ver contexto ${ctx.label}',
            ),
        ],
        selected: {state.contextoAtivo},
        onSelectionChanged: (selecao) {
          AppScope.read(context).trocarContexto(selecao.first);
        },
      ),
    );
  }
}

/// Faixa colorida com o nome do contexto, usada em telas de formulário para
/// reforçar onde o dado será salvo.
class ContextBadge extends StatelessWidget {
  const ContextBadge({super.key, required this.ctx});

  final FinanceContext ctx;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: ctx.color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ctx.color.withAlpha(120)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ctx.icon, size: 14, color: ctx.color),
          const SizedBox(width: 4),
          Text(
            ctx.label,
            style: TextStyle(color: ctx.color, fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
