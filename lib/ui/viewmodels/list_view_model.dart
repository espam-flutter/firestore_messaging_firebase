import 'package:flutter/foundation.dart';

import '../../data/models/item.dart';
import '../../data/repositories/items_repository.dart';

class ListViewModel extends ChangeNotifier {
  ListViewModel(this._repository);

  final ItemsRepository _repository;

  Stream<List<Item>> get itemsStream => _repository.watchItems();

  Future<bool> deleteItem(String id) async {
    try {
      await _repository.deleteItem(id);
      return true;
    } catch (_) {
      return false;
    }
  }
}
