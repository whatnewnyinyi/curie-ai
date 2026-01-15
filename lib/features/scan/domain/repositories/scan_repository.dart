import 'dart:io';
import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../records/domain/entities/medical_record_entity.dart';

/// Scan repository interface
abstract class ScanRepository {
  /// Analyze medical image and save record
  Future<Either<Failure, MedicalRecordEntity>> analyzeAndSaveImage({
    required File imageFile,
    required String userId,
  });

  /// Analyze medical image from bytes
  Future<Either<Failure, String>> analyzeImageBytes({
    required Uint8List imageBytes,
    required String mimeType,
  });

  /// Upload image to storage
  Future<Either<Failure, String>> uploadImage({
    required File imageFile,
    required String userId,
  });

  /// Ask follow-up question about a record
  Future<Either<Failure, String>> askFollowUp({
    required String recordSummary,
    required String question,
  });
}
