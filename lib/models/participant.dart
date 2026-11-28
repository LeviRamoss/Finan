/// Pessoa que participa do orçamento da Família (dor D5).
class Participant {
  Participant({required this.id, required this.nome, required this.renda});

  final String id;
  final String nome;
  final double renda;

  Participant copyWith({String? nome, double? renda}) =>
      Participant(id: id, nome: nome ?? this.nome, renda: renda ?? this.renda);

  Map<String, dynamic> toJson() => {'id': id, 'nome': nome, 'renda': renda};

  factory Participant.fromJson(Map<String, dynamic> json) => Participant(
        id: json['id'] as String,
        nome: json['nome'] as String,
        renda: (json['renda'] as num).toDouble(),
      );
}
