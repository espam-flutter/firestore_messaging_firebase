import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../../core/routing/app_navigator.dart';
import '../../core/routing/app_routes.dart';

/// Servicio dedicado a FCM. La navegación usa [AppNavigator.navigatorKey]
/// inyectada en el constructor para no depender de un [BuildContext] de un
/// widget que aún no está bajo el árbol del [Navigator] de [MaterialApp].
///
/// Patrón de inyección en `main.dart`:
/// ```dart
/// final pushService = PushNotificationService(
///   navigatorKey: AppNavigator.navigatorKey,
///   scaffoldMessengerKey: AppNavigator.scaffoldMessengerKey,
/// );
/// await pushService.initialize();
/// ```
///
/// Y en [MaterialApp]:
/// ```dart
/// navigatorKey: AppNavigator.navigatorKey,
/// scaffoldMessengerKey: AppNavigator.scaffoldMessengerKey,
/// ```
class PushNotificationService {
  PushNotificationService({
    GlobalKey<NavigatorState>? navigatorKey,
    GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey,
    FirebaseMessaging? messaging,
  }) : _navigatorKey = navigatorKey ?? AppNavigator.navigatorKey,
       _scaffoldMessengerKey =
           scaffoldMessengerKey ?? AppNavigator.scaffoldMessengerKey,
       _messaging = messaging ?? FirebaseMessaging.instance;

  final GlobalKey<NavigatorState> _navigatorKey;
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey;
  final FirebaseMessaging _messaging;

  /// Si la app se abrió desde estado terminado con un mensaje, navegar tras
  /// el primer frame por si la ruta inicial ya es [AppRoutes.list].
  bool _pendingNavigateToList = false;

  Future<void> initialize({bool openedFromTerminated = false}) async {
    _pendingNavigateToList = openedFromTerminated;

    await _requestPermissions();
    await _logToken();

    // a) Foreground
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // b) Background (app en segundo plano, usuario toca la notificación)
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationOpen);

    if (_pendingNavigateToList) {
      _scheduleNavigateToList();
    }
  }

  Future<void> _requestPermissions() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    debugPrint('FCM permission: ${settings.authorizationStatus}');
  }

  Future<void> _logToken() async {
    _cachedFcmToken = await _messaging.getToken();
    debugPrint('FCM Token: $_cachedFcmToken');
  }

  String? _cachedFcmToken;

  /// Token de registro FCM del dispositivo actual.
  Future<String?> getFcmToken() async {
    _cachedFcmToken ??= await _messaging.getToken();
    return _cachedFcmToken;
  }

  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('FCM foreground: ${message.notification?.title}');

    final title = message.notification?.title ?? 'Nueva notificación';
    final body = message.notification?.body ?? '';

    _scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(body.isEmpty ? title : '$title\n$body'),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(label: 'Ver lista', onPressed: navigateToList),
      ),
    );
  }

  void _handleNotificationOpen(RemoteMessage message) {
    debugPrint('FCM opened from background: ${message.messageId}');
    navigateToList();
  }

  /// Navega a [ListScreen] usando la clave global del [Navigator].
  void navigateToList() {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) {
      debugPrint('Navigator aún no disponible; reintentando...');
      _scheduleNavigateToList();
      return;
    }

    _pendingNavigateToList = false;
    navigator.pushNamedAndRemoveUntil(AppRoutes.list, (route) => false);
  }

  void _scheduleNavigateToList() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigateToList();
    });
  }
}
