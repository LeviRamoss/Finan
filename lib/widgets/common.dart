import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';

/// Centraliza o conteúdo e limita a largura em telas grandes (tablet/web),
/// para as linhas de texto não ficarem longas demais.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child, this.maxWidth = 1100});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Estado vazio com ícone, explicação e uma ação para sair dele.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icone,
    required this.titulo,
    required this.mensagem,
    this.acaoTexto,
    this.onAcao,
  });

  final IconData icone;
  final String titulo;
  final String mensagem;
  final String? acaoTexto;
  final VoidCallback? onAcao;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: scheme.primaryContainer,
            child: Icon(icone, size: 36, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(height: 16),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            mensagem,
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          if (acaoTexto != null && onAcao != null) ...[
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: onAcao, child: Text(acaoTexto!)),
          ],
        ],
      ),
    );
  }
}

/// Título de seção com ação opcional à direita ("Ver tudo").
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.titulo, this.acao, this.onAcao});

  final String titulo;
  final String? acao;
  final VoidCallback? onAcao;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              titulo,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (acao != null) TextButton(onPressed: onAcao, child: Text(acao!)),
        ],
      ),
    );
  }
}

/// Cartão branco com borda suave, usado em todo o app.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Indicador numérico (KPI) com rótulo, valor e ícone.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.icone,
    this.cor,
  });

  final String rotulo;
  final double valor;
  final IconData icone;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    final c = cor ?? Theme.of(context).colorScheme.primary;
    return AppCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.withAlpha(28),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icone, color: c),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rotulo, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    Fmt.moeda(valor),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Valor em reais colorido: verde para receita, vermelho para despesa.
class MoneyText extends StatelessWidget {
  const MoneyText(this.valor, {super.key, this.style, this.comSinal = true});

  final double valor;
  final TextStyle? style;
  final bool comSinal;

  @override
  Widget build(BuildContext context) {
    final cor = valor >= 0 ? AppTheme.receitaCor : AppTheme.despesaCor;
    final texto = comSinal && valor > 0 ? '+${Fmt.moeda(valor)}' : Fmt.moeda(valor);
    return Text(
      texto,
      style: (style ?? const TextStyle()).copyWith(color: cor, fontWeight: FontWeight.w600),
    );
  }
}

/// Ícone de cada categoria.
IconData iconeDaCategoria(String categoria) {
  switch (categoria) {
    case 'Alimentação':
      return Icons.restaurant_outlined;
    case 'Moradia':
      return Icons.home_outlined;
    case 'Transporte':
      return Icons.directions_car_outlined;
    case 'Saúde':
      return Icons.favorite_outline;
    case 'Lazer':
      return Icons.celebration_outlined;
    case 'Educação':
      return Icons.school_outlined;
    case 'Fornecedores':
      return Icons.inventory_2_outlined;
    case 'Impostos':
      return Icons.receipt_long_outlined;
    case 'Salário':
    case 'Pró-labore':
      return Icons.payments_outlined;
    case 'Vendas':
      return Icons.point_of_sale_outlined;
    case 'Serviços':
      return Icons.work_outline;
    default:
      return Icons.category_outlined;
  }
}

/// Mostra uma SnackBar de confirmação padronizada.
void mostrarAviso(BuildContext context, String mensagem, {SnackBarAction? acao}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensagem), action: acao));
}
