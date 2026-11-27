
import 'package:flutter/material.dart';

import '../../../domain/entities/usuario.dart';
import '../../viewmodels/login_viewmodel.dart';
import '../../viewmodels/registro_viewmodel.dart';

class MiCuentaView extends StatefulWidget {
  final Usuario usuario;
  final RegistroViewModel registroViewModel;
  final LoginViewModel loginViewModel;

  const MiCuentaView({
    super.key,
    required this.usuario,
    required this.registroViewModel,
    required this.loginViewModel,
  });

  @override
  State<MiCuentaView> createState() => _MiCuentaViewState();
}

class _MiCuentaViewState extends State<MiCuentaView> {
  bool _editando = false;
  late final _nombreController =
      TextEditingController(text: widget.usuario.nombre);
  late final _apellidosController =
      TextEditingController(text: widget.usuario.apellidos);
  late final _telefonoController =
      TextEditingController(text: widget.usuario.telefono);

  Usuario get _usuarioActual =>
      widget.loginViewModel.usuarioAutenticado ?? widget.usuario;

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidosController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  void _guardar() {
    final actualizado = widget.registroViewModel.actualizarPerfilPropio(
      _usuarioActual,
      nombre: _nombreController.text,
      apellidos: _apellidosController.text,
      telefono: _telefonoController.text,
    );

    if (actualizado != null) {
      widget.loginViewModel.actualizarUsuarioActual(actualizado);
      setState(() => _editando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tus datos se actualizaron.')),
      );
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.loginViewModel,
      builder: (context, _) {
        final usuario = _usuarioActual;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Mi cuenta',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                tooltip: _editando ? 'Cancelar' : 'Editar datos',
                onPressed: () {
                  setState(() {
                    if (_editando) {
                      _nombreController.text = usuario.nombre;
                      _apellidosController.text = usuario.apellidos;
                      _telefonoController.text = usuario.telefono;
                    }
                    _editando = !_editando;
                  });
                },
                icon: Icon(_editando ? Icons.close : Icons.edit_outlined),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 20),
                const CircleAvatar(
                  radius: 48,
                  backgroundColor: Color(0xFFFFE1EF),
                  child: Icon(
                    Icons.person_outline,
                    size: 54,
                    color: Color(0xFFEE1A80),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  usuario.nombreCompleto,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF171923),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Información de tu cuenta',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 30),
                if (!_editando) ...[
                  _DatoCuenta(
                    icono: Icons.person_outline,
                    titulo: 'Nombre completo',
                    valor: usuario.nombreCompleto,
                  ),
                  const SizedBox(height: 14),
                  _DatoCuenta(
                    icono: Icons.email_outlined,
                    titulo: 'Correo electrónico',
                    valor: usuario.correo,
                  ),
                  const SizedBox(height: 14),
                  _DatoCuenta(
                    icono: Icons.phone_outlined,
                    titulo: 'Teléfono',
                    valor:
                        usuario.telefono.isEmpty ? 'No registrado' : usuario.telefono,
                  ),
                  const SizedBox(height: 14),
                  _DatoCuenta(
                    icono: Icons.badge_outlined,
                    titulo: 'Tipo de cuenta',
                    valor: nombreRol(usuario.rol),
                  ),
                ] else ...[
                  TextField(
                    controller: _nombreController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre(s)',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _apellidosController,
                    decoration: const InputDecoration(
                      labelText: 'Apellidos',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _telefonoController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono',
                      prefixIcon: Icon(Icons.phone_outlined),
                      counterText: '',
                    ),
                  ),
                  if (widget.registroViewModel.error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      widget.registroViewModel.error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _guardar,
                    child: const Text('Guardar cambios'),
                  ),
                ],
                const SizedBox(height: 30),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFE8E1E5),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.favorite_outline,
                        color: Color(0xFFEE1A80),
                        size: 28,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Gracias por confiar en InPrint. '
                          '¡Tu idea en tus manos!',
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DatoCuenta extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;

  const _DatoCuenta({
    required this.icono,
    required this.titulo,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE8E1E5),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFFFE1EF),
            child: Icon(
              icono,
              color: const Color(0xFFEE1A80),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  valor,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
