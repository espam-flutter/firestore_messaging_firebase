import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/routing/app_navigator.dart';
import 'core/routing/app_routes.dart';
import 'data/services/auth_service.dart';
import 'data/services/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final authService = AuthService();
  await authService.signInAnonymouslyIfNeeded();

  final pushService = PushNotificationService(
    navigatorKey: AppNavigator.navigatorKey,
    scaffoldMessengerKey: AppNavigator.scaffoldMessengerKey,
  );

  // c) Terminated: mensaje que abrió la app desde cerrada.
  final RemoteMessage? initialMessage = await FirebaseMessaging.instance
      .getInitialMessage();
  final openedFromTerminated = initialMessage != null;

  if (openedFromTerminated) {
    debugPrint('FCM opened from terminated: ${initialMessage.messageId}');
  }

  // ListScreen es la pantalla por defecto; si hubo tap en notificación con la
  // app cerrada, forzamos esa ruta como inicial.
  final initialRoute = AppRoutes.list;

  await pushService.initialize(openedFromTerminated: openedFromTerminated);

  runApp(
    FirestoreMessagingApp(
      authService: authService,
      pushNotificationService: pushService,
      initialRoute: initialRoute,
    ),
  );
}
