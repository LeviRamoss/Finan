import 'finance_context.dart';

enum TransactionType {
  receita('Receita'),
  despesa('Despesa');

  const TransactionType(this.label);
  final String label;
}

/// Categorias sugeridas no formulário de lançamento.
const Map<TransactionType, List<String>> kCategorias = {
  TransactionType.despesa: [
    'Alimentação',
    'Moradia',
    'Transporte',
    'Saúde',
    'Lazer',
    'Educação',
    'Fornecedores',
    'Impostos',
    'Outros',
  ],
  TransactionType.receita: [
    'Salário',
    'Vendas',
    'Serviços',
    'Pró-labore',
    'Outros',
  ],
};

/// Um lançamento financeiro (receita ou despesa).
///
/// O lançamento sempre pertence a um contexto principal. Opcionalmente
/// pode ser rateado com um segundo contexto (dor D4): por exemplo, uma conta
/// de internet paga 70% pela Empresa e 30% pelo Pessoal.
class FinanceTransaction {
  FinanceTransaction({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
    required this.data,
    required this.contexto,
    this.contextoRateio,
    this.percentualPrincipal = 100,
    this.pagoPorId,
    this.observacao = '',
  })  : assert(valor >= 0),
        assert(percentualPrincipal >= 0 && percentualPrincipal <= 100);

  final String id;
  final String descricao;
  final double valor;
  final TransactionType tipo;
  final String categoria;
  final DateTime data;
  final FinanceContext contexto;
  final FinanceContext? contextoRateio;
  final int percentualPrincipal;

  /// Participante que pagou (usado só no contexto Família, dor D5).
  final String? pagoPorId;
  final String observacao;

  bool get temRateio =>
      contextoRateio != null &&
      contextoRateio != contexto &&
      percentualPrincipal < 100;

  /// Parte do valor que cabe a [ctx], sempre positiva.
  double valorPara(FinanceContext ctx) {
    if (ctx == contexto) {
      return temRateio ? valor * percentualPrincipal / 100 : valor;
    }
    if (temRateio && ctx == contextoRateio) {
      return valor * (100 - percentualPrincipal) / 100;
    }
    return 0;
  }

  /// Parte do valor de [ctx] com sinal: receita positiva, despesa negativa.
  double valorComSinalPara(FinanceContext ctx) {
    final v = valorPara(ctx);
    return tipo == TransactionType.receita ? v : -v;
  }

  bool pertenceA(FinanceContext ctx) => valorPara(ctx) > 0;

  FinanceTransaction copyWith({
    String? descricao,
    double? valor,
    TransactionType? tipo,
    String? categoria,
    DateTime? data,
    FinanceContext? contexto,
    FinanceContext? contextoRateio,
    bool limparRateio = false,
    int? percentualPrincipal,
    String? pagoPorId,
    String? observacao,
  }) {
    return FinanceTransaction(
      id: id,
      descricao: descricao ?? this.descricao,
      valor: valor ?? this.valor,
      tipo: tipo ?? this.tipo,
      categoria: categoria ?? this.categoria,
      data: data ?? this.data,
      contexto: contexto ?? this.contexto,
      contextoRateio:
          limparRateio ? null : (contextoRateio ?? this.contextoRateio),
      percentualPrincipal:
          limparRateio ? 100 : (percentualPrincipal ?? this.percentualPrincipal),
      pagoPorId: pagoPorId ?? this.pagoPorId,
      observacao: observacao ?? this.observacao,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'descricao': descricao,
        'valor': valor,
        'tipo': tipo.name,
        'categoria': categoria,
        'data': data.toIso8601String(),
        'contexto': contexto.name,
        'contextoRateio': contextoRateio?.name,
        'percentualPrincipal': percentualPrincipal,
        'pagoPorId': pagoPorId,
        'observacao': observacao,
      };

  factory FinanceTransaction.fromJson(Map<String, dynamic> json) {
    final rateio = json['contextoRateio'] as String?;
    return FinanceTransaction(
      id: json['id'] as String,
      descricao: json['descricao'] as String,
      valor: (json['valor'] as num).toDouble(),
      tipo: TransactionType.values.byName(json['tipo'] as String),
      categoria: json['categoria'] as String,
      data: DateTime.parse(json['data'] as String),
      contexto: FinanceContext.fromName(json['contexto'] as String?),
      contextoRateio: rateio == null ? null : FinanceContext.fromName(rateio),
      percentualPrincipal: (json['percentualPrincipal'] as num?)?.toInt() ?? 100,
      pagoPorId: json['pagoPorId'] as String?,
      observacao: (json['observacao'] as String?) ?? '',
    );
  }
}
