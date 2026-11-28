import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/finance_context.dart';
import '../models/transaction.dart';
import 'common.dart';

/// Linha de um lançamento na lista. Mostra só a parte do valor que pertence
/// ao contexto exibido e sinaliza quando há rateio.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transacao,
    required this.contexto,
    this.onTap,
  });

  final FinanceTransaction transacao;
  final FinanceContext contexto;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = transacao;
    final scheme = Theme.of(context).colorScheme;
    final outro = t.contexto == contexto ? t.contextoRateio : t.contexto;

    return ListTile(
      key: Key('lancamento-${t.id}'),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      leading: CircleAvatar(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        child: Icon(iconeDaCategoria(t.categoria), size: 20),
      ),
      title: Text(t.descricao, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        t.temRateio
            ? '${Fmt.data(t.data)} · ${t.categoria} · rateio com ${outro?.label}'
            : '${Fmt.data(t.data)} · ${t.categoria}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: MoneyText(t.valorComSinalPara(contexto)),
    );
  }
}
