import 'dart:convert';

import 'package:app_monedas/configuracion/configuracionapi.dart';
import 'package:app_monedas/modelos/usuariodto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'api_exception.dart';

class UsuarioServicio {
  final String urlBase = '${ConfiguracionApi.urlBase}/usuarios';
  final variablesApp = const FlutterSecureStorage();

  Future<UsuarioDto> login(String usuario, String clave) async {
    final url = Uri.parse(
      '$urlBase/validar/${Uri.encodeComponent(usuario)}/${Uri.encodeComponent(clave)}',
    );
    final respuesta = await http.get(url);

    if (respuesta.statusCode == 200) {
      final datos = jsonDecode(respuesta.body) as Map<String, dynamic>;
      final token = datos['token']?.toString() ?? '';
      if (datos['usuario'] == null || token.isEmpty) {
        throw const ApiException('Usuario o clave incorrectos');
      }

      final sesion = UsuarioDto.fromJson(datos);
      await variablesApp.write(key: 'token', value: sesion.token);
      await variablesApp.write(
        key: 'usuario',
        value: jsonEncode(sesion.usuario.toJson()),
      );

      return sesion;
    }

    throw ApiException(
      'No se pudo iniciar sesion',
      codigoEstado: respuesta.statusCode,
    );
  }

  Future<String?> obtenerToken() {
    return variablesApp.read(key: 'token');
  }

  Future<void> cerrarSesion() async {
    await variablesApp.delete(key: 'token');
    await variablesApp.delete(key: 'usuario');
  }
}
