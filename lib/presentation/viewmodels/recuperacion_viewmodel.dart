import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_client.dart';

/// Recuperación de acceso real: Supabase manda un correo con un enlace
/// para restablecer la contraseña (configurable en "Authentication →
/// Email Templates" dentro del proyecto de Supabase).
class RecuperacionViewModel extends ChangeNotifier {
  bool enviando = false;
  String? error;
  String? mensajeExito;

  Future<void> solicitarRecuperacion(String correo) async {
    error = null;
    mensajeExito = null;

    final correoLimpio = correo.trim();

    if (correoLimpio.isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correoLimpio)) {
      error = 'Ingresa un correo válido.';
      notifyListeners();
      return;
    }

    enviando = true;
    notifyListeners();

    try {
      await supabase.auth.resetPasswordForEmail(correoLimpio);
    } on AuthException {
      // Por seguridad no se revela si el correo existe o no: se
      // muestra el mismo mensaje de éxito en cualquier caso.
    } catch (_) {
      // Ídem: no revelar nada, ni siquiera errores de red, para no dar
      // pistas de qué correos existen.
    }

    enviando = false;
    mensajeExito = 'Si el correo está registrado, enviaremos instrucciones '
        'para recuperar tu acceso.';

    notifyListeners();
  }
}
