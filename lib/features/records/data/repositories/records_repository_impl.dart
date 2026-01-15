import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/medical_record_entity.dart';
import '../../domain/repositories/records_repository.dart';
import '../datasources/records_remote_datasource.dart';

/// Implementation of RecordsRepository
class RecordsRepositoryImpl implements RecordsRepository {
  final RecordsRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  RecordsRepositoryImpl({
    required RecordsRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, List<MedicalRecordEntity>>> getRecords(
      String userId) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final records = await _remoteDataSource.getRecords(userId);
      return Right(records.map((r) => r.toEntity()).toList());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Stream<List<MedicalRecordEntity>> watchRecords(String userId) {
    return _remoteDataSource
        .watchRecords(userId)
        .map((records) => records.map((r) => r.toEntity()).toList());
  }

  @override
  Future<Either<Failure, MedicalRecordEntity>> getRecordById({
    required String userId,
    required String recordId,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final record = await _remoteDataSource.getRecordById(
        userId: userId,
        recordId: recordId,
      );
      return Right(record.toEntity());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteRecord({
    required String userId,
    required String recordId,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      await _remoteDataSource.deleteRecord(
        userId: userId,
        recordId: recordId,
      );
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<MedicalRecordEntity>>> searchRecords({
    required String userId,
    required String query,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final records = await _remoteDataSource.searchRecords(
        userId: userId,
        query: query,
      );
      return Right(records.map((r) => r.toEntity()).toList());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<MedicalRecordEntity>>> getRecordsByType({
    required String userId,
    required String type,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final records = await _remoteDataSource.getRecordsByType(
        userId: userId,
        type: type,
      );
      return Right(records.map((r) => r.toEntity()).toList());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> getRecordsCount(String userId) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final count = await _remoteDataSource.getRecordsCount(userId);
      return Right(count);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
