import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../data/repositories/firestore_items_repository.dart';
import '../../data/repositories/items_repository.dart';
import '../../data/services/auth_service.dart';
import '../../ui/viewmodels/input_view_model.dart';
import '../../ui/viewmodels/list_view_model.dart';
import '../../data/services/push_notification_service.dart';

/// Registro central de dependencias (Provider) respetando SOLID.
class AppProviders {
  AppProviders._();

  static List<SingleChildWidget> build({
    required AuthService authService,
    required PushNotificationService pushNotificationService,
  }) {
    return [
      Provider<AuthService>.value(value: authService),
      Provider<ItemsRepository>(
        create: (_) => FirestoreItemsRepository(FirebaseFirestore.instance),
      ),
      Provider<PushNotificationService>.value(value: pushNotificationService),
      ChangeNotifierProvider(
        create: (context) => ListViewModel(context.read<ItemsRepository>()),
      ),
      ChangeNotifierProvider(
        create: (context) => InputViewModel(
          context.read<ItemsRepository>(),
          context.read<AuthService>(),
          context.read<PushNotificationService>(),
        ),
      ),
    ];
  }
}
