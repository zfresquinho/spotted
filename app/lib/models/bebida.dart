class Bebida {
  final int id;
  final String nome;
  final String categoria;
  final int volumeMl;
  final double teorAlcool;

  const Bebida({
    required this.id,
    required this.nome,
    required this.categoria,
    required this.volumeMl,
    required this.teorAlcool,
  });

  factory Bebida.fromJson(Map<String, dynamic> json) => Bebida(
        id: json["id"] as int,
        nome: json["nome"] as String,
        categoria: json["categoria"] as String,
        volumeMl: json["volumeMl"] as int,
        teorAlcool: (json["teorAlcool"] as num).toDouble(),
      );

  double get gramasAlcool => volumeMl * teorAlcool / 100 * 0.789;

  /// Foto da bebida (assets/images/bebidas). Se for uma bebida nova
  /// sem foto própria, usa a foto genérica da categoria.
  String get foto {
    const pasta = 'assets/images/bebidas/';
    switch (nome) {
      case 'Imperial':         return '${pasta}imperial.jpg';
      case 'Caneca':           return '${pasta}caneca.jpg';
      case 'Copo de vinho':    return '${pasta}vinho.jpg';
      case 'Mojito':           return '${pasta}mojito.jpg';
      case 'Gin tónico':       return '${pasta}gin.jpg';
      case 'Caipirinha':       return '${pasta}caipirinha.jpg';
      case 'Shot de tequila':  return '${pasta}tequila.jpg';
      case 'Ginjinha':         return '${pasta}ginjinha.jpg';
      case 'Água':             return '${pasta}agua.jpg';
      case 'Espresso Martini': return '${pasta}espresso_martini.jpg';
      case 'Negroni':          return '${pasta}negroni.jpg';
      case 'Sangria':          return '${pasta}sangria.jpg';
      case 'Whisky':           return '${pasta}whisky.jpg';
      case 'Sumo de laranja':  return '${pasta}sumo_laranja.jpg';
    }
    switch (categoria) {
      case 'Cerveja':   return '${pasta}imperial.jpg';
      case 'Vinho':     return '${pasta}vinho.jpg';
      case 'Shot':      return '${pasta}tequila.jpg';
      case 'Destilado': return '${pasta}whisky.jpg';
      case 'Sem alcool': return '${pasta}agua.jpg';
      default:          return '${pasta}mojito.jpg';
    }
  }
}

class BebidaAvaliada {
  final String nome;
  final double? media;

  const BebidaAvaliada({required this.nome, required this.media});

  factory BebidaAvaliada.fromJson(Map<String, dynamic> json) => BebidaAvaliada(
        nome: json["nome"] as String,
        media: (json["media"] as num?)?.toDouble(),
      );
}
