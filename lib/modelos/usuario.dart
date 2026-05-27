class Usuario {
  final int id;
  final String usuario;
  final String nombre;
  final String roles;

  const Usuario({
    required this.id,
    required this.usuario,
    required this.nombre,
    required this.roles,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: (json['id'] as num?)?.toInt() ?? 0,
      usuario: json['usuario']?.toString() ?? '',
      nombre: json['nombre']?.toString() ?? '',
      roles: json['roles']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'usuario': usuario,
      'nombre': nombre,
      'roles': roles,
    };
  }
}
