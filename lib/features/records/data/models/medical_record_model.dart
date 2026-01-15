import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/medical_record_entity.dart';

/// Medical record model for data layer operations
class MedicalRecordModel extends MedicalRecordEntity {
  const MedicalRecordModel({
    required super.id,
    required super.userId,
    required super.summary,
    super.imageUrl,
    required super.type,
    required super.createdAt,
    super.documentType,
    super.metadata,
  });

  /// Create from Firestore document
  factory MedicalRecordModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MedicalRecordModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      summary: data['summary'] ?? '',
      imageUrl: data['imageUrl'],
      type: data['type'] ?? 'SCAN',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      documentType: data['documentType'],
      metadata: data['metadata'],
    );
  }

  /// Create from JSON map
  factory MedicalRecordModel.fromJson(Map<String, dynamic> json) {
    return MedicalRecordModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      summary: json['summary'] ?? '',
      imageUrl: json['imageUrl'],
      type: json['type'] ?? 'SCAN',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      documentType: json['documentType'],
      metadata: json['metadata'],
    );
  }

  /// Convert to JSON map for Firestore
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'summary': summary,
      'imageUrl': imageUrl,
      'type': type,
      'createdAt': Timestamp.fromDate(createdAt),
      'documentType': documentType,
      'metadata': metadata,
    };
  }

  /// Convert to entity
  MedicalRecordEntity toEntity() {
    return MedicalRecordEntity(
      id: id,
      userId: userId,
      summary: summary,
      imageUrl: imageUrl,
      type: type,
      createdAt: createdAt,
      documentType: documentType,
      metadata: metadata,
    );
  }

  /// Create from entity
  factory MedicalRecordModel.fromEntity(MedicalRecordEntity entity) {
    return MedicalRecordModel(
      id: entity.id,
      userId: entity.userId,
      summary: entity.summary,
      imageUrl: entity.imageUrl,
      type: entity.type,
      createdAt: entity.createdAt,
      documentType: entity.documentType,
      metadata: entity.metadata,
    );
  }
}
