import 'package:flutter/material.dart';

import '../core/providers/app_providers.dart';
import '../core/routing/app_navigator.dart';
import '../core/routing/app_routes.dart';
import '../features/items/presentation/screens/input_screen.dart';
import '../features/items/presentation/screens/list_screen.dart';
import '../features/notifications/data/services/push_notification_service.dart';
import 'package:provider/provider.dart';

class FirestoreMessagingApp extends StatelessWidget {
  const FirestoreMessagingApp({
    super.key,
    required this.pushNotificationService,
    required this.initialRoute,
  });

  final PushNotificationService pushNotificationService;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: AppProviders.build(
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
          AppRoutes.input: (_) => const InputScreen(),
        },
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
      ),
    );
  }
}
