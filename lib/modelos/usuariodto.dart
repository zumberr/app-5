import 'usuario.dart';

class UsuarioDto {
  final Usuario usuario;
  final String token;

  const UsuarioDto({
    required this.usuario,
    required this.token,
  });

  factory UsuarioDto.fromJson(Map<String, dynamic> json) {
    return UsuarioDto(
      usuario: Usuario.fromJson(json['usuario'] as Map<String, dynamic>),
      token: json['token']?.toString() ?? '',
    );
  }
}
