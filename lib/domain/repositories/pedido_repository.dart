import 'package:flutter/foundation.dart';

import '../entities/pedido.dart';
import '../entities/archivo_adjunto.dart';
import '../entities/detalle_pedido.dart';

abstract class PedidoRepository {
  VoidCallback? alCambiar;

  List<Pedido> obtenerPedidos();

  Future<void> cargarPedidos();

  Pedido? obtenerPorId(int id);

  Future<Pedido> agregarPedido({
    required String nombreCliente,
    required String correoCliente,
    required List<DetallePedido> detalles,
    required String comentarios,
    DateTime? fechaEntregaDeseada,
  });

  void cambiarEstado(int id, EstadoPedido nuevoEstado);

  /// Cancela el pedido solo si las reglas de negocio lo permiten.
  /// Devuelve `true` si se pudo cancelar.
  bool cancelarPedido(int id);

  void agregarArchivo(int pedidoId, ArchivoAdjunto archivo);

  /// Aplica el total aprobado por una cotización aceptada, para que el
  /// pedido lo use como valor único de total (evita valores
  /// contradictorios entre precio_unitario, precio_estimado y total).
  void aplicarTotalAprobado(int pedidoId, double total);
}
