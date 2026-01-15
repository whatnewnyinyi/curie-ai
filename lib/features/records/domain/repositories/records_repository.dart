import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/medical_record_entity.dart';

/// Records repository interface
abstract class RecordsRepository {
  /// Get all records for a user
  Future<Either<Failure, List<MedicalRecordEntity>>> getRecords(String userId);

  /// Get records stream for real-time updates
  Stream<List<MedicalRecordEntity>> watchRecords(String userId);

  /// Get a single record by ID
  Future<Either<Failure, MedicalRecordEntity>> getRecordById({
    required String userId,
    required String recordId,
  });

  /// Delete a record
  Future<Either<Failure, void>> deleteRecord({
    required String userId,
    required String recordId,
  });

  /// Search records
  Future<Either<Failure, List<MedicalRecordEntity>>> searchRecords({
    required String userId,
    required String query,
  });

  /// Get records by type
  Future<Either<Failure, List<MedicalRecordEntity>>> getRecordsByType({
    required String userId,
    required String type,
  });

  /// Get records count
  Future<Either<Failure, int>> getRecordsCount(String userId);
}
