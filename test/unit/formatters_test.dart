import 'package:contexto_financas/core/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Fmt.moeda', () {
    test('formata com separador de milhar e vírgula decimal', () {
      expect(Fmt.moeda(1234.5), 'R\$ 1.234,50');
      expect(Fmt.moeda(1234567.89), 'R\$ 1.234.567,89');
      expect(Fmt.moeda(0), 'R\$ 0,00');
      expect(Fmt.moeda(999), 'R\$ 999,00');
    });

    test('valores negativos recebem sinal antes do R\$', () {
      expect(Fmt.moeda(-12), '-R\$ 12,00');
    });

    test('arredonda centavos corretamente', () {
      expect(Fmt.moeda(0.005), 'R\$ 0,01');
      expect(Fmt.moeda(10.999), 'R\$ 11,00');
    });
  });

  group('Fmt.lerValor', () {
    test('aceita formatos brasileiro e internacional', () {
      expect(Fmt.lerValor('1.234,56'), 1234.56);
      expect(Fmt.lerValor('1234,56'), 1234.56);
      expect(Fmt.lerValor('1234.56'), 1234.56);
      expect(Fmt.lerValor('R\$ 50'), 50);
    });

    test('retorna null para entrada vazia ou inválida', () {
      expect(Fmt.lerValor(''), isNull);
      expect(Fmt.lerValor('abc'), isNull);
    });
  });

  test('datas em português', () {
    final d = DateTime(2026, 3, 7, 9, 5);
    expect(Fmt.data(d), '07/03/2026');
    expect(Fmt.dataHora(d), '07/03/2026 09:05');
    expect(Fmt.mesAno(d), 'Março de 2026');
    expect(Fmt.mesCurto(d), 'mar');
  });
}
