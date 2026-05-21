import '../entities/item.dart';

/// Contrato del repositorio (DIP): la capa de presentación depende de la
/// abstracción, no de Firestore.
abstract interface class ItemsRepository {
  Stream<List<Item>> watchItems();

  Future<void> addItem({
    required String title,
    required String description,
  });
}
