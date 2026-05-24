import 'package:flutter/material.dart';

import 'core/providers/app_providers.dart';
import 'core/routing/app_navigator.dart';
import 'core/routing/app_routes.dart';
import 'data/models/item.dart';
import 'data/services/auth_service.dart';
import 'ui/screens/input_screen.dart';
import 'ui/screens/list_screen.dart';
import 'data/services/push_notification_service.dart';
import 'package:provider/provider.dart';

class FirestoreMessagingApp extends StatelessWidget {
  const FirestoreMessagingApp({
    super.key,
    required this.authService,
    required this.pushNotificationService,
    required this.initialRoute,
  });

  final AuthService authService;
  final PushNotificationService pushNotificationService;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: AppProviders.build(
        authService: authService,
        pushNotificationService: pushNotificationService,
      ),
      child: MaterialApp(
        title: 'Firestore & FCM',
        debugShowCheckedModeBanner: false,
        navigatorKey: AppNavigator.navigatorKey,
        scaffoldMessengerKey: AppNavigator.scaffoldMessengerKey,
        initialRoute: initialRoute,
        routes: {
          AppRoutes.list: (_) => const ListScreen(),
          AppRoutes.input: (context) {
            final item = ModalRoute.of(context)?.settings.arguments as Item?;
            return InputScreen(item: item);
          },
        },
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
      ),
    );
  }
}
