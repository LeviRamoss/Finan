/// Conta do usuário, guardada só no aparelho (o tema do projeto não exige
/// backend). A senha nunca é salva em texto puro: guardamos apenas um hash.
class UserAccount {
  UserAccount({
    required this.nome,
    required this.email,
    required this.senhaHash,
  });

  final String nome;
  final String email;
  final String senhaHash;

  String get primeiroNome => nome.trim().split(' ').first;

  UserAccount copyWith({String? nome, String? email}) => UserAccount(
        nome: nome ?? this.nome,
        email: email ?? this.email,
        senhaHash: senhaHash,
      );

  Map<String, dynamic> toJson() =>
      {'nome': nome, 'email': email, 'senhaHash': senhaHash};

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
        nome: json['nome'] as String,
        email: json['email'] as String,
        senhaHash: json['senhaHash'] as String,
      );

  /// Hash polinomial simples (módulo de um primo de 32 bits). Os números
  /// ficam abaixo de 2^53, então o resultado é o mesmo no Android e na Web.
  /// Serve para um protótipo local; numa versão com servidor a autenticação
  /// seria feita no backend.
  static String hashSenha(String senha) {
    const primo = 4294967291;
    var hash = 7;
    for (final unit in senha.codeUnits) {
      hash = (hash * 31 + unit) % primo;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
