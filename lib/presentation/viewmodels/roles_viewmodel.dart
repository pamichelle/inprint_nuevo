import 'package:flutter/material.dart';

import '../../domain/entities/rol.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/rol_repository.dart';
import '../../domain/repositories/usuario_repository.dart';

class RolesViewModel extends ChangeNotifier {
  final RolRepository _rolRepository;
  final UsuarioRepository _usuarioRepository;

  RolesViewModel(this._rolRepository, this._usuarioRepository) {
    _rolRepository.alCambiar = notifyListeners;
  }

  String busqueda = '';
  String? error;

  List<Rol> get roles {
    final texto = busqueda.trim().toLowerCase();

    return _rolRepository.obtenerRoles().where((rol) {
      return rol.nombre.toLowerCase().contains(texto) ||
          rol.descripcion.toLowerCase().contains(texto);
    }).toList();
  }

  Future<void> cargarRoles() => _rolRepository.cargarRoles();

  /// Cuenta cuántos usuarios tienen asignado un rol fijo.
  int usuariosAsociados(Rol rol) {
    final rolUsuario = RolUsuario.values.firstWhere(
      (r) => nombreRol(r).toLowerCase() == rol.nombre.toLowerCase(),
      orElse: () => RolUsuario.cliente,
    );

    return _usuarioRepository
        .obtenerUsuarios()
        .where((u) => u.rol == rolUsuario)
        .length;
  }

  void buscar(String texto) {
    busqueda = texto;
    notifyListeners();
  }

  void editarRol(Rol rol, {required String descripcion}) {
    _rolRepository.editarRol(rol.copyWith(descripcion: descripcion.trim()));
  }
}
