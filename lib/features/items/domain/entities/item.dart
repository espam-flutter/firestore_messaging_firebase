/// Entidad de dominio desacoplada de Firestore.
class Item {
  const Item({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final DateTime createdAt;
}
