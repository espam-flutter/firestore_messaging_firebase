import 'package:cloud_firestore/cloud_firestore.dart';

import 'item.dart';

class ItemModel {
  const ItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    this.fcmToken,
    this.authToken,
  });

  final String id;
  final String title;
  final String description;
  final DateTime createdAt;
  final String? fcmToken;
  final String? authToken;

  factory ItemModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final timestamp = data['createdAt'];
    return ItemModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      createdAt: timestamp is Timestamp
          ? timestamp.toDate()
          : DateTime.fromMillisecondsSinceEpoch(0),
      fcmToken: data['fcmToken'] as String?,
      authToken: data['authToken'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      // Timestamp local: permite ordenar y listar items sin conexión.
      'createdAt': Timestamp.fromDate(createdAt),
      if (fcmToken != null) 'fcmToken': fcmToken,
      if (authToken != null) 'authToken': authToken,
    };
  }

  Item toEntity() {
    return Item(
      id: id,
      title: title,
      description: description,
      createdAt: createdAt,
      fcmToken: fcmToken,
      authToken: authToken,
    );
  }
}
