import 'package:flutter/material.dart';

/// Claves globales para navegar y mostrar SnackBars sin depender de un
/// [BuildContext] de un widget hijo (evita errores de Navigator ausente).
abstract final class AppNavigator {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();
}
