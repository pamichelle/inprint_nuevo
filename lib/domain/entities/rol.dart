class Rol {
  final int id;
  final String nombre;
  final String descripcion;

  /// Los 3 roles base del sistema (cliente, operador, administrador) son
  /// fijos: no pueden eliminarse porque la navegación y los permisos de
  /// la app dependen de ellos. Solo puede editarse su descripción.
  final bool fijo;

  const Rol({
    required this.id,
    required this.nombre,
    required this.descripcion,
    this.fijo = false,
  });

  Rol copyWith({String? nombre, String? descripcion}) {
    return Rol(
      id: id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      fijo: fijo,
    );
  }

  factory Rol.desdeFila(Map<String, dynamic> fila) {
    return Rol(
      id: (fila['id'] as num).toInt(),
      nombre: fila['nombre'] as String? ?? '',
      descripcion: fila['descripcion'] as String? ?? '',
      fijo: fila['fijo'] as bool? ?? true,
    );
  }
}
