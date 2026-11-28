/// Formatação de moeda e data em português, sem depender do pacote intl.
class Fmt {
  Fmt._();

  static const meses = [
    'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho',
    'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
  ];

  static const mesesCurtos = [
    'jan', 'fev', 'mar', 'abr', 'mai', 'jun',
    'jul', 'ago', 'set', 'out', 'nov', 'dez',
  ];

  /// 1234.5 -> "R$ 1.234,50" e -12 -> "-R$ 12,00".
  static String moeda(double valor) {
    final negativo = valor < 0;
    final centavos = (valor.abs() * 100).round();
    final inteiro = centavos ~/ 100;
    final resto = (centavos % 100).toString().padLeft(2, '0');

    final digitos = inteiro.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digitos.length; i++) {
      final posicaoDaDireita = digitos.length - i;
      buffer.write(digitos[i]);
      if (posicaoDaDireita > 1 && posicaoDaDireita % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${negativo ? '-' : ''}R\$ ${buffer.toString()},$resto';
  }

  /// Lê o que o usuário digitou: aceita "1.234,56", "1234,56" e "1234.56".
  static double? lerValor(String texto) {
    var t = texto.trim().replaceAll('R\$', '').replaceAll(' ', '');
    if (t.isEmpty) return null;
    if (t.contains(',')) {
      t = t.replaceAll('.', '').replaceAll(',', '.');
    }
    return double.tryParse(t);
  }

  /// Valor para preencher um campo de texto: 1234.5 -> "1234,50".
  static String valorEditavel(double valor) =>
      valor.toStringAsFixed(2).replaceAll('.', ',');

  static String data(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  static String dataHora(DateTime d) =>
      '${data(d)} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  static String mesAno(DateTime d) => '${_capitalizar(meses[d.month - 1])} de ${d.year}';

  static String mesCurto(DateTime d) => mesesCurtos[d.month - 1];

  static String percentual(double fracao) => '${(fracao * 100).round()}%';

  static String _capitalizar(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
