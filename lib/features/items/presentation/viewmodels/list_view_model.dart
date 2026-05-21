import 'package:flutter/foundation.dart';

import '../../domain/entities/item.dart';
import '../../domain/repositories/items_repository.dart';

class ListViewModel extends ChangeNotifier {
  ListViewModel(this._repository);

  final ItemsRepository _repository;

  Stream<List<Item>> get itemsStream => _repository.watchItems();
}
