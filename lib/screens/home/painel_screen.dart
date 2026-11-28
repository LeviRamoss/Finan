import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../models/finance_context.dart';
import '../../services/finance_calculator.dart';
import '../../state/app_scope.dart';
import '../../widgets/charts.dart';
import '../../widgets/common.dart';
import '../../widgets/goal_card.dart';
import '../../widgets/transaction_tile.dart';

/// Tela 4 · Painel do contexto ativo (Home).
///
/// Mostra saldo, entradas e saídas do mês, fluxo de caixa dos últimos seis
/// meses, metas e últimos lançamentos — tudo SÓ do contexto ativo. O saldo
/// dos contextos nunca é somado (dor D3).
class PainelScreen extends StatelessWidget {
  const PainelScreen({super.key, required this.onIrPara});

  /// Troca a aba do HomeShell (1 = Lançamentos, 2 = Metas).
  final ValueChanged<int> onIrPara;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final ctx = state.contextoAtivo;
    final agora = state.relogio();
    final todas = state.transacoes;
    final doContexto = state.transacoesDoContexto;

    if (doContexto.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Saudacao(nome: state.usuario?.primeiroNome ?? '', ctx: ctx, agora: agora),
          const SizedBox(height: 24),
          EmptyState(
            key: const Key('painel-vazio'),
            icone: ctx.icon,
            titulo: 'Nada lançado em ${ctx.label} ainda',
            mensagem:
                'Registre a primeira receita ou despesa deste contexto. '
                'Ela aparece só aqui, sem se misturar com os outros.',
            acaoTexto: 'Fazer o primeiro lançamento',
            onAcao: () => Navigator.of(context).pushNamed(Routes.novoLancamento),
          ),
        ],
      );
    }

    final saldo = FinanceCalculator.saldo(todas, ctx);
    final entradas = FinanceCalculator.entradasDoMes(todas, ctx, agora);
    final saidas = FinanceCalculator.saidasDoMes(todas, ctx, agora);
    final fluxo = FinanceCalculator.fluxoMensal(todas, ctx, agora);
    final metas = state.metasDoContexto;
    final ultimos = doContexto.take(5).toList();

    final cartaoSaldo = _CartaoSaldo(ctx: ctx, saldo: saldo);

    final indicadores = Row(
      children: [
        Expanded(
          child: StatCard(
            rotulo: 'Entradas no mês',
            valor: entradas,
            icone: Icons.south_west,
            cor: AppTheme.receitaCor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatCard(
            rotulo: 'Saídas no mês',
            valor: saidas,
            icone: Icons.north_east,
            cor: AppTheme.despesaCor,
          ),
        ),
      ],
    );

    final grafico = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fluxo de caixa · últimos 6 meses',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          CashFlowBarChart(dados: fluxo, altura: 180),
        ],
      ),
    );

    final blocoMetas = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(titulo: 'Metas', acao: 'Ver metas', onAcao: () => onIrPara(2)),
        if (metas.isEmpty)
          AppCard(
            child: Text('Sem metas em ${ctx.label}. Crie uma na aba Metas.'),
          )
        else
          for (final m in metas.take(2)) ...[
            GoalCard(meta: m, agora: agora),
            const SizedBox(height: 8),
          ],
        if (ctx == FinanceContext.familia) ...[
          const SizedBox(height: 4),
          AppCard(
            onTap: () => Navigator.of(context).pushNamed(Routes.divisao),
            child: const Row(
              children: [
                Icon(Icons.balance_outlined),
                SizedBox(width: 12),
                Expanded(child: Text('Ver a divisão do mês entre os participantes')),
                Icon(Icons.chevron_right),
              ],
            ),
          ),
        ],
      ],
    );

    final blocoUltimos = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(titulo: 'Últimos lançamentos', acao: 'Ver todos', onAcao: () => onIrPara(1)),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (final t in ultimos)
                TransactionTile(
                  transacao: t,
                  contexto: ctx,
                  onTap: () => Navigator.of(context)
                      .pushNamed(Routes.detalheLancamento, arguments: t.id),
                ),
            ],
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final duasColunas = constraints.maxWidth >= 900;
        final saudacao = _Saudacao(
          nome: state.usuario?.primeiroNome ?? '',
          ctx: ctx,
          agora: agora,
        );

        if (duasColunas) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ResponsiveCenter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  saudacao,
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            cartaoSaldo,
                            const SizedBox(height: 12),
                            indicadores,
                            const SizedBox(height: 12),
                            grafico,
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [blocoMetas, blocoUltimos],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            saudacao,
            const SizedBox(height: 12),
            cartaoSaldo,
            const SizedBox(height: 12),
            indicadores,
            const SizedBox(height: 12),
            grafico,
            blocoMetas,
            blocoUltimos,
          ],
        );
      },
    );
  }
}

class _Saudacao extends StatelessWidget {
  const _Saudacao({required this.nome, required this.ctx, required this.agora});

  final String nome;
  final FinanceContext ctx;
  final DateTime agora;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(nome.isEmpty ? 'Olá!' : 'Olá, $nome!',
            style: texto.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text('Contexto ${ctx.label} · ${Fmt.mesAno(agora)}',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

class _CartaoSaldo extends StatelessWidget {
  const _CartaoSaldo({required this.ctx, required this.saldo});

  final FinanceContext ctx;
  final double saldo;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('cartao-saldo'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ctx.icon, color: scheme.onPrimary, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text('Saldo do contexto ${ctx.label}',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: scheme.onPrimary.withAlpha(220))),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              Fmt.moeda(saldo),
              key: const Key('valor-saldo'),
              style: TextStyle(
                color: scheme.onPrimary,
                fontSize: 32,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Este valor considera só ${ctx.label}. Os contextos nunca são somados.',
            style: TextStyle(color: scheme.onPrimary.withAlpha(200), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
