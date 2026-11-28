import 'package:cloud_firestore/cloud_firestore.dart';

class SectionModel {
  final String id;
  final String name;
  final DateTime createdAt;

  SectionModel({required this.id, required this.name, required this.createdAt});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'createdAt': Timestamp.fromDate(createdAt)};
  }

  factory SectionModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime createdDate;
    final rawCreatedAt = map['createdAt'];
    if (rawCreatedAt is Timestamp) {
      createdDate = rawCreatedAt.toDate();
    } else if (rawCreatedAt is String) {
      createdDate = DateTime.tryParse(rawCreatedAt) ?? DateTime.now();
    } else {
      createdDate = DateTime.now();
    }

    return SectionModel(
      id: docId.isNotEmpty ? docId : (map['id'] as String? ?? ''),
      name: map['name'] as String? ?? '',
      createdAt: createdDate,
    );
  }

  SectionModel copyWith({String? id, String? name, DateTime? createdAt}) {
    return SectionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
