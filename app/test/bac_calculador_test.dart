import 'package:flutter_test/flutter_test.dart';
import 'package:spotted/models/bebida.dart';
import 'package:spotted/models/consumo.dart';
import 'package:spotted/utils/bac_calculador.dart';

/// Valida o BACCalculador contra noites calculadas à mão:
/// 75 kg, sexo M, r = 0,68, beta = 0,15 g/L/h, absorção ao longo de 1 h.
void main() {
  const caneca = Bebida(id: 2, nome: 'Caneca', categoria: 'Cerveja', volumeMl: 500, teorAlcool: 5.0);
  const agua = Bebida(id: 9, nome: 'Água', categoria: 'Sem alcool', volumeMl: 330, teorAlcool: 0.0);
  const shot = Bebida(id: 7, nome: 'Shot de tequila', categoria: 'Shot', volumeMl: 40, teorAlcool: 38.0);

  Consumo consumo(int id, String hora, Bebida bebida) =>
      Consumo(id: id, consumidoEm: DateTime.parse(hora), bebida: bebida);

  final noiteRicardo = [
    consumo(1, '2026-09-26 23:10:00', caneca),
    consumo(2, '2026-09-26 23:50:00', caneca),
    consumo(3, '2026-09-27 00:20:00', agua),
    consumo(4, '2026-09-27 00:45:00', shot),
  ];

  final ricardo = BACCalculador(pesoKg: 75, sexo: 'M', consumos: noiteRicardo);

  group('Noite do Ricardo', () {
    test('taxa antes da primeira bebida é zero', () {
      expect(ricardo.taxaEm(DateTime.parse('2026-09-26 23:00:00')), 0);
    });

  });

  // Noite do Anexo B do relatório final, feita à mão:
  // 23:00 caneca, 23:30 caneca, 00:00 shot; r·P = 0,68 × 75 = 51.
  // Cada bebida é absorvida ao longo de 1 h.
  final noiteAnexoB = BACCalculador(pesoKg: 75, sexo: 'M', consumos: [
    consumo(1, '2026-09-26 23:00:00', caneca),
    consumo(2, '2026-09-26 23:30:00', caneca),
    consumo(3, '2026-09-27 00:00:00', shot),
  ]);

  group('Noite do Anexo B', () {
    test('00:00: 29,5875 g / 51 - 0,15 x 1 h = 0,430 g/L (absorção a meio)', () {
      expect(noiteAnexoB.taxaEm(DateTime.parse('2026-09-26 23:30:00')), closeTo(0.118, 0.001));
      expect(noiteAnexoB.taxaEm(DateTime.parse('2026-09-27 00:00:00')), closeTo(0.430, 0.001));
    });

    test('01:00: 51,443 g / 51 - 0,15 x 2 h = 0,709 g/L (tudo absorvido)', () {
      expect(noiteAnexoB.taxaEm(DateTime.parse('2026-09-27 01:00:00')), closeTo(0.709, 0.001));
    });

    test('bisseção: abaixo de 0,5 g/L às 02:23:29 (exato: 02:23:28)', () {
      final hora = noiteAnexoB.horaAbaixoDe(0.5)!;
      expect(hora, DateTime.parse('2026-09-27 02:23:29'));
      // precisão pedida: menos de 1 minuto em relação à solução exata
      expect(hora.difference(DateTime.parse('2026-09-27 02:23:28')).inSeconds.abs(), lessThan(60));
    });
  });

  group('Noite do Ricardo (série)', () {
    test('série começa na primeira bebida e acaba em zero', () {
      final pontos = ricardo.serie();
      expect(pontos.first.$1, DateTime.parse('2026-09-26 23:10:00'));
      expect(pontos.last.$2, 0);
      expect(pontos.length, 82);
    });
  });

  group('Noite só com água', () {
    final soAgua = BACCalculador(
      pesoKg: 75,
      sexo: 'M',
      consumos: [consumo(1, '2026-09-26 23:10:00', agua)],
    );

    test('taxa é zero', () {
      expect(soAgua.taxaEm(DateTime.parse('2026-09-27 00:00:00')), 0);
    });

    test('não há hora abaixo do limite nem série', () {
      expect(soAgua.horaAbaixoDe(0.5), isNull);
      expect(soAgua.serie(), isEmpty);
    });
  });

  test('mulher com o mesmo peso tem taxa mais alta (r = 0,55)', () {
    final ines = BACCalculador(pesoKg: 75, sexo: 'F', consumos: noiteRicardo);
    final momento = DateTime.parse('2026-09-27 00:45:00');
    expect(ines.taxaEm(momento), greaterThan(ricardo.taxaEm(momento)));
  });
}
