class ArchivoAdjunto {
  final int id;
  final String nombre;
  final String tipo;
  final DateTime fechaCarga;

  const ArchivoAdjunto({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.fechaCarga,
  });

  Map<String, dynamic> aJson() => {
        'id': id,
        'nombre': nombre,
        'tipo': tipo,
        'fechaCarga': fechaCarga.toIso8601String(),
      };

  factory ArchivoAdjunto.desdeJson(Map<String, dynamic> json) {
    return ArchivoAdjunto(
      id: (json['id'] as num).toInt(),
      nombre: json['nombre'] as String? ?? '',
      tipo: json['tipo'] as String? ?? '',
      fechaCarga: DateTime.parse(json['fechaCarga'] as String),
    );
  }
}
