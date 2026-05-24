import 'package:flutter/foundation.dart';

import '../../data/repositories/items_repository.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/push_notification_service.dart';

class InputViewModel extends ChangeNotifier {
  InputViewModel(
    this._repository,
    this._authService,
    this._pushNotificationService,
  );

  final ItemsRepository _repository;
  final AuthService _authService;
  final PushNotificationService _pushNotificationService;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> saveItem({
    required String title,
    required String description,
    String? itemId,
  }) async {
    if (title.trim().isEmpty || description.trim().isEmpty) {
      _errorMessage = 'Título y descripción son obligatorios.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (itemId != null) {
        await _repository.updateItem(
          id: itemId,
          title: title,
          description: description,
        );
      } else {
        final fcmToken = await _pushNotificationService.getFcmToken();
        final authToken = await _authService.getIdToken();

        await _repository.addItem(
          title: title,
          description: description,
          fcmToken: fcmToken,
          authToken: authToken,
        );
      }
      return true;
    } catch (error) {
      _errorMessage = 'No se pudo guardar: $error';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
