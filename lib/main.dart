import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spooky_bloc/views/app.dart';
import 'package:window_size/window_size.dart';

// Función main que establece las orientaciones de la pantalla
void main() async {
  // Asegurarse de que los bindings estén inicializados
  WidgetsFlutterBinding.ensureInitialized();

  // Configuración de ventana para escritorio
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    pantalla();
  }

  // Configuración de orientación para móviles
  if (Platform.isAndroid || Platform.isIOS) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  runApp(const App());
}

// Valores de la pantalla
void pantalla() {
  // Tamaño de la pantalla (Ancho y alto)
  const Size size = Size(500, 800);
  setWindowMaxSize(size);
  setWindowMinSize(size);

  // Obtener la información de la ventana y luego ajustarla
  getWindowInfo().then((window) {
    final Screen? screen = window.screen;
    if (screen != null) {
      final Rect screenFrame = screen.visibleFrame;
      final double left = screenFrame.left + (screenFrame.width - size.width) / 2;
      final double top = screenFrame.top + (screenFrame.height - size.height) / 2;
      setWindowFrame(Rect.fromLTWH(left, top, size.width, size.height));
    }
  });
}