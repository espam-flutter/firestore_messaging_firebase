import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/item.dart';
import 'items_repository.dart';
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
    String? fcmToken,
    String? authToken,
  }) async {
    final docRef = _itemsRef.doc();
    final model = ItemModel(
      id: docRef.id,
      title: title.trim(),
      description: description.trim(),
      createdAt: DateTime.now(),
      fcmToken: fcmToken,
      authToken: authToken,
    );

    // El Future de set() suele resolverse solo tras confirmación del servidor.
    // Offline la escritura queda en caché local; completamos al detectarla ahí.
    final localWrite = Completer<void>();
    final subscription = docRef
        .snapshots(includeMetadataChanges: true)
        .listen(
          (snapshot) {
            if (snapshot.exists &&
                snapshot.metadata.hasPendingWrites &&
                !localWrite.isCompleted) {
              localWrite.complete();
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!localWrite.isCompleted) {
              localWrite.completeError(error, stackTrace);
            }
          },
        );

    try {
      await Future.any([docRef.set(model.toFirestore()), localWrite.future]);
    } finally {
      await subscription.cancel();
    }
  }

  @override
  Future<void> updateItem({
    required String id,
    required String title,
    required String description,
  }) async {
    await _itemsRef.doc(id).update({
      'title': title.trim(),
      'description': description.trim(),
    });
  }

  @override
  Future<void> deleteItem(String id) async {
    await _itemsRef.doc(id).delete();
  }
}
