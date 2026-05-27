import 'dart:convert';

import 'package:app_monedas/configuracion/configuracionapi.dart';
import 'package:app_monedas/modelos/cambio_moneda.dart';
import 'package:app_monedas/modelos/moneda.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'api_exception.dart';

class MonedaServicio {
  final String urlBase = '${ConfiguracionApi.urlBase}/monedas';
  final variablesApp = const FlutterSecureStorage();

  Future<Map<String, String>> _encabezados() async {
    final token = await variablesApp.read(key: 'token');
    if (token == null || token.isEmpty) {
      throw const ApiException('La sesion no tiene token');
    }

    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<List<Moneda>> listar() async {
    final respuesta = await http.get(
      Uri.parse('$urlBase/listar'),
      headers: await _encabezados(),
    );

    if (respuesta.statusCode == 200) {
      return Moneda.desdeListaJson(jsonDecode(respuesta.body));
    }

    throw ApiException(
      'No se pudieron cargar las monedas',
      codigoEstado: respuesta.statusCode,
    );
  }

  Future<List<CambioMoneda>> listarPorPeriodo({
    required int idMoneda,
    required DateTime desde,
    required DateTime hasta,
  }) async {
    final cuerpo = jsonEncode({
      'idMoneda': idMoneda,
      'desde': _formatearFecha(desde),
      'hasta': _formatearFecha(hasta),
    });

    final respuesta = await http.post(
      Uri.parse('$urlBase/listarporperiodo'),
      headers: await _encabezados(),
      body: cuerpo,
    );

    if (respuesta.statusCode == 200) {
      return CambioMoneda.desdeListaJson(jsonDecode(respuesta.body));
    }

    throw ApiException(
      'No se pudieron consultar los cambios',
      codigoEstado: respuesta.statusCode,
    );
  }

  String _formatearFecha(DateTime fecha) {
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');
    return '${fecha.year}-$mes-$dia';
  }
}
