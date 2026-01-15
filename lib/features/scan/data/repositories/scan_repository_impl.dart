import 'dart:io';
import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../records/domain/entities/medical_record_entity.dart';
import '../../domain/repositories/scan_repository.dart';
import '../datasources/scan_remote_datasource.dart';
import '../../../../core/constants/app_constants.dart';

/// Implementation of ScanRepository
class ScanRepositoryImpl implements ScanRepository {
  final ScanRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  ScanRepositoryImpl({
    required ScanRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, MedicalRecordEntity>> analyzeAndSaveImage({
    required File imageFile,
    required String userId,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      // Step 1: Upload image to Firebase Storage
      final imageUrl = await _remoteDataSource.uploadImage(imageFile, userId);

      // Step 2: Analyze image with Gemini AI
      final analysisResult = await _remoteDataSource.analyzeImageFile(imageFile);

      // Step 3: Save record to Firestore
      final record = await _remoteDataSource.saveRecord(
        userId: userId,
        summary: analysisResult.summary,
        imageUrl: imageUrl,
        type: AppConstants.recordTypeScan,
        documentType: analysisResult.documentType,
      );

      return Right(record.toEntity());
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } on AIException catch (e) {
      return Left(AIFailure(message: e.message, code: e.code));
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> analyzeImageBytes({
    required Uint8List imageBytes,
    required String mimeType,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final result = await _remoteDataSource.analyzeImage(imageBytes, mimeType);
      return Right(result.summary);
    } on AIException catch (e) {
      return Left(AIFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> uploadImage({
    required File imageFile,
    required String userId,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final imageUrl = await _remoteDataSource.uploadImage(imageFile, userId);
      return Right(imageUrl);
    } on StorageException catch (e) {
      return Left(StorageFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> askFollowUp({
    required String recordSummary,
    required String question,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final response = await _remoteDataSource.askFollowUp(recordSummary, question);
      return Right(response);
    } on AIException catch (e) {
      return Left(AIFailure(message: e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
