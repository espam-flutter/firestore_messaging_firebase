import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../features/items/data/repositories/firestore_items_repository.dart';
import '../../features/items/domain/repositories/items_repository.dart';
import '../../features/items/presentation/viewmodels/input_view_model.dart';
import '../../features/items/presentation/viewmodels/list_view_model.dart';
import '../../features/notifications/data/services/push_notification_service.dart';

/// Registro central de dependencias (Provider) respetando SOLID.
class AppProviders {
  AppProviders._();

  static List<SingleChildWidget> build({
    required PushNotificationService pushNotificationService,
  }) {
    return [
      Provider<ItemsRepository>(
        create: (_) => FirestoreItemsRepository(FirebaseFirestore.instance),
      ),
      Provider<PushNotificationService>.value(
        value: pushNotificationService,
      ),
      ChangeNotifierProvider(
        create: (context) => ListViewModel(context.read<ItemsRepository>()),
      ),
      ChangeNotifierProvider(
        create: (context) => InputViewModel(context.read<ItemsRepository>()),
      ),
    ];
  }
}
