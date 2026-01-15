import 'dart:io';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../records/data/models/medical_record_model.dart';
import 'gemini_ai_service.dart';

/// Remote data source for scan operations using Supabase
abstract class ScanRemoteDataSource {
  /// Analyze medical image
  Future<MedicalAnalysisResult> analyzeImage(Uint8List imageBytes, String mimeType);

  /// Analyze medical image from file
  Future<MedicalAnalysisResult> analyzeImageFile(File imageFile);

  /// Upload image to Supabase Storage
  Future<String> uploadImage(File imageFile, String userId);

  /// Save medical record to Supabase
  Future<MedicalRecordModel> saveRecord({
    required String userId,
    required String summary,
    required String imageUrl,
    required String type,
    String? documentType,
  });

  /// Ask follow-up question
  Future<String> askFollowUp(String recordSummary, String question);
}

class ScanRemoteDataSourceImpl implements ScanRemoteDataSource {
  final SupabaseClient _supabase;
  final GeminiAIService _aiService;
  final Uuid _uuid = const Uuid();

  ScanRemoteDataSourceImpl({
    required SupabaseClient supabase,
    required GeminiAIService aiService,
  })  : _supabase = supabase,
        _aiService = aiService;

  @override
  Future<MedicalAnalysisResult> analyzeImage(Uint8List imageBytes, String mimeType) async {
    try {
      return await _aiService.analyzeMedicalImage(imageBytes, mimeType);
    } catch (e) {
      if (e is AIException) rethrow;
      throw AIException(message: 'Failed to analyze image: $e');
    }
  }

  @override
  Future<MedicalAnalysisResult> analyzeImageFile(File imageFile) async {
    try {
      return await _aiService.analyzeMedicalImageFile(imageFile);
    } catch (e) {
      if (e is AIException) rethrow;
      throw AIException(message: 'Failed to analyze image file: $e');
    }
  }

  @override
  Future<String> uploadImage(File imageFile, String userId) async {
    try {
      final fileName = '${_uuid.v4()}_${DateTime.now().millisecondsSinceEpoch}';
      final extension = imageFile.path.split('.').last;
      final path = '$userId/$fileName.$extension';

      await _supabase.storage.from('medical_images').upload(
            path,
            imageFile,
            fileOptions: FileOptions(
              contentType: _getContentType(extension),
              cacheControl: '3600',
              upsert: false,
            ),
          );

      return _supabase.storage.from('medical_images').getPublicUrl(path);
    } catch (e) {
      throw StorageException(message: 'Failed to upload image: $e');
    }
  }

  @override
  Future<MedicalRecordModel> saveRecord({
    required String userId,
    required String summary,
    required String imageUrl,
    required String type,
    String? documentType,
  }) async {
    try {
      final recordId = _uuid.v4();
      final record = MedicalRecordModel(
        id: recordId,
        userId: userId,
        summary: summary,
        imageUrl: imageUrl,
        type: type,
        createdAt: DateTime.now(),
        documentType: documentType,
      );

      await _supabase.from('records').insert(record.toJson());

      return record;
    } catch (e) {
      throw DatabaseException(message: 'Failed to save record: $e');
    }
  }

  @override
  Future<String> askFollowUp(String recordSummary, String question) async {
    try {
      return await _aiService.askFollowUp(recordSummary, question);
    } catch (e) {
      if (e is AIException) rethrow;
      throw AIException(message: 'Failed to get AI response: $e');
    }
  }

  String _getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'pdf':
        return 'application/pdf';
      default:
        return 'application/octet-stream';
    }
  }
}
