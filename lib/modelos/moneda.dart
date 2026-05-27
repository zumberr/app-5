class Moneda {
  final int id;
  final String nombre;
  final String sigla;
  final String simbolo;
  final String emisor;

  const Moneda({
    required this.id,
    required this.nombre,
    required this.sigla,
    required this.simbolo,
    required this.emisor,
  });

  factory Moneda.fromJson(Map<String, dynamic> json) {
    return Moneda(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nombre: json['nombre']?.toString() ?? '',
      sigla: json['sigla']?.toString() ?? '',
      simbolo: json['simbolo']?.toString() ?? '',
      emisor: json['emisor']?.toString() ?? '',
    );
  }

  static List<Moneda> desdeListaJson(dynamic jsonList) {
    if (jsonList is! List) return [];
    return jsonList
        .map((item) => Moneda.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  String get etiqueta {
    if (sigla.isEmpty) return nombre;
    return '$nombre ($sigla)';
  }
}
