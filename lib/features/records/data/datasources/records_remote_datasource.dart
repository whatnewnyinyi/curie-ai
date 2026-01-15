import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/medical_record_model.dart';

/// Remote data source for records operations using Supabase
abstract class RecordsRemoteDataSource {
  /// Get all records for a user
  Future<List<MedicalRecordModel>> getRecords(String userId);

  /// Watch records stream
  Stream<List<MedicalRecordModel>> watchRecords(String userId);

  /// Get a single record by ID
  Future<MedicalRecordModel> getRecordById({
    required String userId,
    required String recordId,
  });

  /// Delete a record
  Future<void> deleteRecord({
    required String userId,
    required String recordId,
  });

  /// Search records
  Future<List<MedicalRecordModel>> searchRecords({
    required String userId,
    required String query,
  });

  /// Get records by type
  Future<List<MedicalRecordModel>> getRecordsByType({
    required String userId,
    required String type,
  });

  /// Get records count
  Future<int> getRecordsCount(String userId);
}

class RecordsRemoteDataSourceImpl implements RecordsRemoteDataSource {
  final SupabaseClient _supabase;

  RecordsRemoteDataSourceImpl({
    required SupabaseClient supabase,
  }) : _supabase = supabase;

  @override
  Future<List<MedicalRecordModel>> getRecords(String userId) async {
    try {
      final response = await _supabase
          .from('records')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => MedicalRecordModel.fromJson(json))
          .toList();
    } catch (e) {
      throw DatabaseException(message: 'Failed to fetch records: $e');
    }
  }

  @override
  Stream<List<MedicalRecordModel>> watchRecords(String userId) {
    return _supabase
        .from('records')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => MedicalRecordModel.fromJson(json)).toList());
  }

  @override
  Future<MedicalRecordModel> getRecordById({
    required String userId,
    required String recordId,
  }) async {
    try {
      final response = await _supabase
          .from('records')
          .select()
          .eq('id', recordId)
          .eq('user_id', userId)
          .single();

      return MedicalRecordModel.fromJson(response);
    } catch (e) {
      throw DatabaseException(message: 'Failed to fetch record: $e');
    }
  }

  @override
  Future<void> deleteRecord({
    required String userId,
    required String recordId,
  }) async {
    try {
      // Get record to find image path
      final record = await getRecordById(userId: userId, recordId: recordId);
      
      if (record.imageUrl != null) {
        // Extract path from URL and delete from storage
        final uri = Uri.parse(record.imageUrl!);
        final pathSegments = uri.pathSegments;
        if (pathSegments.length >= 2) {
          final storagePath = pathSegments.sublist(pathSegments.indexOf('medical_images') + 1).join('/');
          await _supabase.storage.from('medical_images').remove([storagePath]);
        }
      }

      await _supabase.from('records').delete().eq('id', recordId).eq('user_id', userId);
    } catch (e) {
      throw DatabaseException(message: 'Failed to delete record: $e');
    }
  }

  @override
  Future<List<MedicalRecordModel>> searchRecords({
    required String userId,
    required String query,
  }) async {
    try {
      final response = await _supabase
          .from('records')
          .select()
          .eq('user_id', userId)
          .or('summary.ilike.%$query%,document_type.ilike.%$query%')
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => MedicalRecordModel.fromJson(json))
          .toList();
    } catch (e) {
      throw DatabaseException(message: 'Failed to search records: $e');
    }
  }

  @override
  Future<List<MedicalRecordModel>> getRecordsByType({
    required String userId,
    required String type,
  }) async {
    try {
      final response = await _supabase
          .from('records')
          .select()
          .eq('user_id', userId)
          .eq('type', type)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => MedicalRecordModel.fromJson(json))
          .toList();
    } catch (e) {
      throw DatabaseException(message: 'Failed to fetch records by type: $e');
    }
  }

  @override
  Future<int> getRecordsCount(String userId) async {
    try {
      final response = await _supabase
          .from('records')
          .select('id', const FetchOptions(count: CountOption.exact))
          .eq('user_id', userId);
      
      return response.length;
    } catch (e) {
      throw DatabaseException(message: 'Failed to get records count: $e');
    }
  }
}
