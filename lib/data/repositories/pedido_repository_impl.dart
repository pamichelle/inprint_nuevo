import 'package:flutter/foundation.dart';

import '../../core/config/supabase_client.dart';
import '../../domain/entities/pedido.dart';
import '../../domain/entities/archivo_adjunto.dart';
import '../../domain/entities/detalle_pedido.dart';
import '../../domain/repositories/pedido_repository.dart';

class PedidoRepositoryImpl implements PedidoRepository {
  @override
  VoidCallback? alCambiar;

  List<Pedido> _pedidos = [];

  @override
  List<Pedido> obtenerPedidos() => List.unmodifiable(_pedidos);

  @override
  Future<void> cargarPedidos() async {
    final filas = await supabase.from('pedidos').select().order('fecha');
    _pedidos = filas.map((f) => Pedido.desdeFila(f)).toList();
    alCambiar?.call();
  }

  @override
  Pedido? obtenerPorId(int id) {
    for (final pedido in _pedidos) {
      if (pedido.id == id) {
        return pedido;
      }
    }
    return null;
  }

  @override
  Future<Pedido> agregarPedido({
    required String nombreCliente,
    required String correoCliente,
    required List<DetallePedido> detalles,
    required String comentarios,
    DateTime? fechaEntregaDeseada,
  }) async {
    final primerServicio =
        detalles.isNotEmpty ? detalles.first.servicio : 'Servicio';

    final descripcionCombinada = detalles
        .map(
          (d) =>
              '${d.servicio}: ${d.cantidad} pzas, ${d.tamano}, '
              '${d.material}, ${d.acabado}'
              '${d.especificaciones.trim().isEmpty ? '' : ' (${d.especificaciones.trim()})'}',
        )
        .join('\n');

    final fila = await supabase
        .from('pedidos')
        .insert({
          'nombre_cliente': nombreCliente.trim(),
          'correo_cliente': correoCliente.trim().toLowerCase(),
          'servicio': primerServicio,
          'descripcion': descripcionCombinada,
          'comentarios': comentarios.trim(),
          'fecha_entrega_deseada': fechaEntregaDeseada?.toIso8601String(),
          'detalles': detalles.map((d) => d.aJson()).toList(),
        })
        .select()
        .single();

    final pedido = Pedido.desdeFila(fila);
    _pedidos.add(pedido);
    alCambiar?.call();
    return pedido;
  }

  @override
  void cambiarEstado(int id, EstadoPedido nuevoEstado) {
    final indice = _pedidos.indexWhere((pedido) => pedido.id == id);

    if (indice != -1) {
      _pedidos[indice].estado = nuevoEstado;
    }
    alCambiar?.call();

    supabase
        .from('pedidos')
        .update({'estado': nuevoEstado.name})
        .eq('id', id)
        .catchError((_) => <Map<String, dynamic>>[]);
  }

  @override
  bool cancelarPedido(int id) {
    final indice = _pedidos.indexWhere((pedido) => pedido.id == id);

    if (indice == -1) {
      return false;
    }

    final pedido = _pedidos[indice];

    if (!pedido.puedeCancelarse) {
      return false;
    }

    pedido.estado = EstadoPedido.cancelado;
    alCambiar?.call();

    supabase
        .from('pedidos')
        .update({'estado': 'cancelado'})
        .eq('id', id)
        .catchError((_) => <Map<String, dynamic>>[]);

    return true;
  }

  @override
  void agregarArchivo(int pedidoId, ArchivoAdjunto archivo) {
    final pedido = obtenerPorId(pedidoId);
    if (pedido == null) return;

    pedido.archivos.add(archivo);
    alCambiar?.call();

    supabase
        .from('pedidos')
        .update({'archivos': pedido.archivos.map((a) => a.aJson()).toList()})
        .eq('id', pedidoId)
        .catchError((_) => <Map<String, dynamic>>[]);
  }

  @override
  void aplicarTotalAprobado(int pedidoId, double total) {
    final pedido = obtenerPorId(pedidoId);
    if (pedido == null) return;

    pedido.totalAprobado = total;
    alCambiar?.call();

    supabase
        .from('pedidos')
        .update({'total_aprobado': total})
        .eq('id', pedidoId)
        .catchError((_) => <Map<String, dynamic>>[]);
  }
}
