/// Models do histórico do perfil (GET /api/noites e GET /api/checkins/spots).

/// Uma noite passada (ou a atual), com quantas bebidas teve.
class NoiteResumo {
  final int id;
  final DateTime iniciadaEm;
  final DateTime? terminadaEm; // null = noite ainda ativa
  final int nBebidas;

  const NoiteResumo({
    required this.id,
    required this.iniciadaEm,
    this.terminadaEm,
    required this.nBebidas,
  });

  factory NoiteResumo.fromJson(Map<String, dynamic> json) => NoiteResumo(
        id: json['id'] as int,
        iniciadaEm: DateTime.parse(json['iniciadaEm'] as String),
        terminadaEm: json['terminadaEm'] != null
            ? DateTime.parse(json['terminadaEm'] as String)
            : null,
        nBebidas: json['nBebidas'] as int,
      );
}

/// Um spot onde a pessoa já fez check-in.
class SpotVisitado {
  final int idSpot;
  final String nome;
  final String zona;
  final int visitas;
  final DateTime ultimaVisita;

  const SpotVisitado({
    required this.idSpot,
    required this.nome,
    required this.zona,
    required this.visitas,
    required this.ultimaVisita,
  });

  factory SpotVisitado.fromJson(Map<String, dynamic> json) => SpotVisitado(
        idSpot: json['id_spot'] as int,
        nome: json['nome'] as String,
        zona: json['zona'] as String,
        visitas: json['visitas'] as int,
        ultimaVisita: DateTime.parse(json['ultima_visita'] as String),
      );
}

/// "17 out." — data curta em português.
String dataCurta(DateTime d) {
  const meses = [
    'jan.',
    'fev.',
    'mar.',
    'abr.',
    'mai.',
    'jun.',
    'jul.',
    'ago.',
    'set.',
    'out.',
    'nov.',
    'dez.'
  ];
  return "${d.day} ${meses[d.month - 1]}";
}
