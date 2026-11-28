import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../services/finance_calculator.dart';

/// Gráfico de barras agrupadas (entradas x saídas por mês), desenhado com
/// CustomPainter, sem biblioteca externa (decisão da dor D3 no Bloco 2).
class CashFlowBarChart extends StatelessWidget {
  const CashFlowBarChart({super.key, required this.dados, this.altura = 200});

  final List<MonthlyFlow> dados;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: 'Gráfico de entradas e saídas dos últimos ${dados.length} meses',
          child: SizedBox(
            height: altura,
            width: double.infinity,
            child: CustomPaint(
              painter: _BarPainter(
                dados: dados,
                corEixo: scheme.outlineVariant,
                corTexto: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Wrap(
          spacing: 16,
          children: [
            _Legenda(cor: AppTheme.receitaCor, texto: 'Entradas'),
            _Legenda(cor: AppTheme.despesaCor, texto: 'Saídas'),
          ],
        ),
      ],
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({required this.dados, required this.corEixo, required this.corTexto});

  final List<MonthlyFlow> dados;
  final Color corEixo;
  final Color corTexto;

  static const _margemInferior = 22.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (dados.isEmpty) return;
    final alturaUtil = size.height - _margemInferior;

    var maximo = 0.0;
    for (final d in dados) {
      maximo = math.max(maximo, math.max(d.entradas, d.saidas));
    }
    if (maximo <= 0) maximo = 1;

    // Linhas de grade horizontais.
    final grade = Paint()
      ..color = corEixo
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = alturaUtil - alturaUtil * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grade);
    }

    final larguraGrupo = size.width / dados.length;
    final larguraBarra = math.min(18.0, larguraGrupo * 0.28);
    final entradaPaint = Paint()..color = AppTheme.receitaCor;
    final saidaPaint = Paint()..color = AppTheme.despesaCor;

    for (var i = 0; i < dados.length; i++) {
      final d = dados[i];
      final centro = larguraGrupo * i + larguraGrupo / 2;

      final hEntrada = alturaUtil * d.entradas / maximo;
      final hSaida = alturaUtil * d.saidas / maximo;

      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(centro - larguraBarra - 2, alturaUtil - hEntrada, larguraBarra, hEntrada),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        entradaPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(centro + 2, alturaUtil - hSaida, larguraBarra, hSaida),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        saidaPaint,
      );

      final rotulo = TextPainter(
        text: TextSpan(
          text: Fmt.mesCurto(d.mes),
          style: TextStyle(color: corTexto, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      rotulo.paint(canvas, Offset(centro - rotulo.width / 2, alturaUtil + 6));
    }
  }

  @override
  bool shouldRepaint(covariant _BarPainter old) =>
      old.dados != dados || old.corEixo != corEixo;
}

/// Gráfico de rosca com a distribuição das despesas por categoria.
class CategoryDonutChart extends StatelessWidget {
  const CategoryDonutChart({super.key, required this.dados, this.tamanho = 160});

  final List<MapEntry<String, double>> dados;
  final double tamanho;

  static const paleta = [
    Color(0xFF2F6FA3),
    Color(0xFF0E9F8A),
    Color(0xFFD9822B),
    Color(0xFF8E5BB5),
    Color(0xFFC0392B),
    Color(0xFF6B7A8F),
  ];

  /// Agrupa as categorias além da 5ª em "Outras" para o gráfico ficar legível.
  List<MapEntry<String, double>> get _agrupados {
    if (dados.length <= paleta.length) return dados;
    final principais = dados.take(paleta.length - 1).toList();
    final resto = dados.skip(paleta.length - 1).fold<double>(0, (s, e) => s + e.value);
    return [...principais, MapEntry('Outras', resto)];
  }

  @override
  Widget build(BuildContext context) {
    final itens = _agrupados;
    final total = itens.fold<double>(0, (s, e) => s + e.value);

    final grafico = Semantics(
      label: 'Gráfico de despesas por categoria',
      child: SizedBox(
        width: tamanho,
        height: tamanho,
        child: CustomPaint(
          painter: _DonutPainter(
            valores: itens.map((e) => e.value).toList(),
            cores: paleta,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Total', style: TextStyle(fontSize: 12)),
                Text(Fmt.moeda(total),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    );

    final legenda = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < itens.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: paleta[i], shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Text('${itens[i].key} · ${Fmt.percentual(total == 0 ? 0 : itens[i].value / total)}'),
              ],
            ),
          ),
      ],
    );

    return Wrap(
      spacing: 24,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [grafico, legenda],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.valores, required this.cores});

  final List<double> valores;
  final List<Color> cores;

  @override
  void paint(Canvas canvas, Size size) {
    final total = valores.fold<double>(0, (s, v) => s + v);
    if (total <= 0) return;
    const espessura = 22.0;
    final rect = Rect.fromLTWH(
      espessura / 2,
      espessura / 2,
      size.width - espessura,
      size.height - espessura,
    );
    var inicio = -math.pi / 2;
    for (var i = 0; i < valores.length; i++) {
      final angulo = 2 * math.pi * valores[i] / total;
      final paint = Paint()
        ..color = cores[i % cores.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = espessura;
      // Pequeno espaço entre as fatias.
      canvas.drawArc(rect, inicio, math.max(0.0, angulo - 0.03), false, paint);
      inicio += angulo;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => old.valores != valores;
}

class _Legenda extends StatelessWidget {
  const _Legenda({required this.cor, required this.texto});

  final Color cor;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 6),
        Text(texto, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
