import 'moneda.dart';

class CambioMoneda {
  final Moneda moneda;
  final DateTime fecha;
  final double valor;

  const CambioMoneda({
    required this.moneda,
    required this.fecha,
    required this.valor,
  });

  factory CambioMoneda.fromJson(Map<String, dynamic> json) {
    return CambioMoneda(
      moneda: Moneda.fromJson(json['moneda'] as Map<String, dynamic>),
      fecha: DateTime.parse(json['fecha'].toString()),
      valor: (json['valor'] as num?)?.toDouble() ?? 0,
    );
  }

  static List<CambioMoneda> desdeListaJson(dynamic jsonList) {
    if (jsonList is! List) return [];
    return jsonList
        .map((item) => CambioMoneda.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
