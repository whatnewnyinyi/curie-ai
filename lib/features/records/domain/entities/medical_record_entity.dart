import 'package:equatable/equatable.dart';

/// Medical record entity
class MedicalRecordEntity extends Equatable {
  final String id;
  final String userId;
  final String summary;
  final String? imageUrl;
  final String type; // 'SCAN' or 'CHAT'
  final DateTime createdAt;
  final String? documentType;
  final Map<String, dynamic>? metadata;

  const MedicalRecordEntity({
    required this.id,
    required this.userId,
    required this.summary,
    this.imageUrl,
    required this.type,
    required this.createdAt,
    this.documentType,
    this.metadata,
  });

  /// Check if record is a scan type
  bool get isScan => type == 'SCAN';

  /// Check if record is a chat type
  bool get isChat => type == 'CHAT';

  /// Check if record has an image
  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;

  /// Get short summary (first 100 characters)
  String get shortSummary {
    if (summary.length <= 100) return summary;
    return '${summary.substring(0, 100)}...';
  }

  MedicalRecordEntity copyWith({
    String? id,
    String? userId,
    String? summary,
    String? imageUrl,
    String? type,
    DateTime? createdAt,
    String? documentType,
    Map<String, dynamic>? metadata,
  }) {
    return MedicalRecordEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      summary: summary ?? this.summary,
      imageUrl: imageUrl ?? this.imageUrl,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      documentType: documentType ?? this.documentType,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        summary,
        imageUrl,
        type,
        createdAt,
        documentType,
        metadata,
      ];
}
