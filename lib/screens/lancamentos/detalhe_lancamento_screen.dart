import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../models/finance_context.dart';
import '../../models/transaction.dart';
import '../../state/app_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/context_selector.dart';

/// Tela 8 · Detalhe do lançamento, com a divisão entre contextos, quem
/// pagou e as ações de editar, ver comprovante e excluir.
class DetalheLancamentoScreen extends StatelessWidget {
  const DetalheLancamentoScreen({super.key, required this.id});

  final String id;

  Future<void> _confirmarExclusao(BuildContext context, FinanceTransaction t) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir lançamento?'),
        content: Text('"${t.descricao}" será removido de todos os contextos.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir')),
        ],
      ),
    );
    if (confirmou != true || !context.mounted) return;
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    final removida = await state.removerTransacao(t.id);
    if (removida == null) return;
    messenger.showSnackBar(SnackBar(
      content: const Text('Lançamento excluído'),
      action: SnackBarAction(
        label: 'Desfazer',
        onPressed: () => state.adicionarTransacao(removida),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final t = state.transacaoPorId(id);

    if (t == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lançamento')),
        body: const EmptyState(
          icone: Icons.search_off,
          titulo: 'Lançamento não encontrado',
          mensagem: 'Ele pode ter sido excluído.',
        ),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final pagoPor = state.participantePorId(t.pagoPorId);
    final ehReceita = t.tipo == TransactionType.receita;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lançamento'),
        actions: [
          IconButton(
            tooltip: 'Excluir',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmarExclusao(context, t),
          ),
        ],
      ),
      body: ResponsiveCenter(
        maxWidth: 640,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(iconeDaCategoria(t.categoria), color: scheme.onPrimaryContainer),
                  ),
                  const SizedBox(height: 12),
                  Text(t.descricao,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  MoneyText(ehReceita ? t.valor : -t.valor,
                      style: const TextStyle(fontSize: 28)),
                  const SizedBox(height: 4),
                  Text('${t.tipo.label} · ${t.categoria} · ${Fmt.data(t.data)}',
                      style: TextStyle(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
            const SectionHeader(titulo: 'Onde este valor entra'),
            AppCard(
              child: Column(
                children: [
                  _LinhaContexto(ctx: t.contexto, percentual: t.temRateio ? t.percentualPrincipal : 100,
                      valor: t.valorPara(t.contexto)),
                  if (t.temRateio) ...[
                    const Divider(height: 24),
                    _LinhaContexto(ctx: t.contextoRateio!, percentual: 100 - t.percentualPrincipal,
                        valor: t.valorPara(t.contextoRateio!)),
                  ],
                ],
              ),
            ),
            if (pagoPor != null || t.observacao.isNotEmpty) ...[
              const SectionHeader(titulo: 'Detalhes'),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (pagoPor != null)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.person_outline),
                        title: Text(ehReceita ? 'Recebido por' : 'Pago por'),
                        subtitle: Text(pagoPor.nome),
                      ),
                    if (t.observacao.isNotEmpty)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.notes_outlined),
                        title: const Text('Observação'),
                        subtitle: Text(t.observacao),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('botao-editar'),
              onPressed: () => Navigator.of(context).pushNamed(Routes.novoLancamento, arguments: t.id),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Editar'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('botao-comprovante'),
              onPressed: () => Navigator.of(context).pushNamed(Routes.comprovante, arguments: t.id),
              icon: const Icon(Icons.receipt_outlined),
              label: const Text('Ver comprovante'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinhaContexto extends StatelessWidget {
  const _LinhaContexto({required this.ctx, required this.percentual, required this.valor});

  final FinanceContext ctx;
  final int percentual;
  final double valor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ContextBadge(ctx: ctx),
        const SizedBox(width: 12),
        Expanded(child: Text('$percentual%')),
        Text(Fmt.moeda(valor), style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
