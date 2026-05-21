import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/item.dart';
import '../../domain/repositories/items_repository.dart';
import '../models/item_model.dart';

class FirestoreItemsRepository implements ItemsRepository {
  FirestoreItemsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const String _collection = 'items';

  CollectionReference<Map<String, dynamic>> get _itemsRef =>
      _firestore.collection(_collection);

  @override
  Stream<List<Item>> watchItems() {
    return _itemsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(ItemModel.fromFirestore)
              .map((model) => model.toEntity())
              .toList(),
        );
  }

  @override
  Future<void> addItem({
    required String title,
    required String description,
  }) async {
    final model = ItemModel(
      id: '',
      title: title.trim(),
      description: description.trim(),
      createdAt: DateTime.now(),
    );
    await _itemsRef.add(model.toFirestore());
  }
}
