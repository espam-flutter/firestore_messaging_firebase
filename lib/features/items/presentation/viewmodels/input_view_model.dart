import 'package:flutter/foundation.dart';

import '../../domain/repositories/items_repository.dart';

class InputViewModel extends ChangeNotifier {
  InputViewModel(this._repository);

  final ItemsRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> saveItem({
    required String title,
    required String description,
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
      await _repository.addItem(title: title, description: description);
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
