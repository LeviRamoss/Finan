import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/goal.dart';
import 'common.dart';

/// Cartão de meta: progresso, prazo, responsável e próxima parcela (dor D6).
class GoalCard extends StatelessWidget {
  const GoalCard({super.key, required this.meta, required this.agora, this.onTap});

  final Goal meta;
  final DateTime agora;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    return AppCard(
      key: Key('meta-${meta.id}'),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  meta.titulo,
                  style: texto.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (meta.concluida)
                const Chip(
                  label: Text('Concluída'),
                  avatar: Icon(Icons.check_circle, size: 18),
                  visualDensity: VisualDensity.compact,
                )
              else
                Text(Fmt.percentual(meta.progresso),
                    style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: meta.progresso,
              minHeight: 10,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${Fmt.moeda(meta.valorAtual)} de ${Fmt.moeda(meta.valorAlvo)}',
            style: texto.bodyMedium,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              _Info(icone: Icons.person_outline, texto: meta.responsavel),
              _Info(icone: Icons.event_outlined, texto: 'até ${Fmt.data(meta.prazo)}'),
              if (!meta.concluida)
                _Info(
                  icone: Icons.savings_outlined,
                  texto: 'próxima parcela ${Fmt.moeda(meta.proximaParcela(agora))}/mês',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icone, required this.texto});

  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 16, color: cor),
        const SizedBox(width: 4),
        Flexible(child: Text(texto, style: TextStyle(color: cor, fontSize: 13))),
      ],
    );
  }
}
