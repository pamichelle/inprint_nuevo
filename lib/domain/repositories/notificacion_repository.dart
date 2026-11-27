import 'package:flutter/foundation.dart';

import '../entities/notificacion.dart';

abstract class NotificacionRepository {
  VoidCallback? alCambiar;

  List<Notificacion> obtenerPara(String correo);

  Future<void> cargarNotificaciones();

  int contarNoLeidas(String correo);

  void marcarLeida(int id);

  Notificacion crear({
    required String correoDestinatario,
    required String titulo,
    required String mensaje,
    int? pedidoId,
  });
}
