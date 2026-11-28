import 'finance_context.dart';

/// Meta orçamentária com prazo e responsável (dor D6).
class Goal {
  Goal({
    required this.id,
    required this.contexto,
    required this.titulo,
    required this.valorAlvo,
    required this.valorAtual,
    required this.prazo,
    required this.responsavel,
  });

  final String id;
  final FinanceContext contexto;
  final String titulo;
  final double valorAlvo;
  final double valorAtual;
  final DateTime prazo;
  final String responsavel;

  double get progresso =>
      valorAlvo <= 0 ? 0 : (valorAtual / valorAlvo).clamp(0, 1).toDouble();

  double get faltante => (valorAlvo - valorAtual).clamp(0, double.infinity).toDouble();

  bool get concluida => valorAtual >= valorAlvo;

  /// Meses inteiros entre [agora] e o prazo, com mínimo de 1.
  int mesesRestantes(DateTime agora) {
    final meses = (prazo.year - agora.year) * 12 + (prazo.month - agora.month);
    return meses < 1 ? 1 : meses;
  }

  /// Valor que precisa ser guardado por mês para bater a meta no prazo.
  double proximaParcela(DateTime agora) {
    if (concluida) return 0;
    return faltante / mesesRestantes(agora);
  }

  Goal copyWith({double? valorAtual}) => Goal(
        id: id,
        contexto: contexto,
        titulo: titulo,
        valorAlvo: valorAlvo,
        valorAtual: valorAtual ?? this.valorAtual,
        prazo: prazo,
        responsavel: responsavel,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'contexto': contexto.name,
        'titulo': titulo,
        'valorAlvo': valorAlvo,
        'valorAtual': valorAtual,
        'prazo': prazo.toIso8601String(),
        'responsavel': responsavel,
      };

  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
        id: json['id'] as String,
        contexto: FinanceContext.fromName(json['contexto'] as String?),
        titulo: json['titulo'] as String,
        valorAlvo: (json['valorAlvo'] as num).toDouble(),
        valorAtual: (json['valorAtual'] as num).toDouble(),
        prazo: DateTime.parse(json['prazo'] as String),
        responsavel: json['responsavel'] as String,
      );
}
