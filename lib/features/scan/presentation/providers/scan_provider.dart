import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../records/domain/entities/medical_record_entity.dart';
import '../../data/datasources/gemini_ai_service.dart';
import '../../data/datasources/scan_remote_datasource.dart';
import '../../data/repositories/scan_repository_impl.dart';
import '../../domain/repositories/scan_repository.dart';

/// Scan state
class ScanState {
  final bool isLoading;
  final bool isAnalyzing;
  final bool isUploading;
  final String? error;
  final File? selectedImage;
  final MedicalRecordEntity? analysisResult;
  final String? followUpResponse;
  final double uploadProgress;

  const ScanState({
    this.isLoading = false,
    this.isAnalyzing = false,
    this.isUploading = false,
    this.error,
    this.selectedImage,
    this.analysisResult,
    this.followUpResponse,
    this.uploadProgress = 0,
  });

  ScanState copyWith({
    bool? isLoading,
    bool? isAnalyzing,
    bool? isUploading,
    String? error,
    File? selectedImage,
    MedicalRecordEntity? analysisResult,
    String? followUpResponse,
    double? uploadProgress,
  }) {
    return ScanState(
      isLoading: isLoading ?? this.isLoading,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      isUploading: isUploading ?? this.isUploading,
      error: error,
      selectedImage: selectedImage ?? this.selectedImage,
      analysisResult: analysisResult ?? this.analysisResult,
      followUpResponse: followUpResponse ?? this.followUpResponse,
      uploadProgress: uploadProgress ?? this.uploadProgress,
    );
  }

  factory ScanState.initial() => const ScanState();
}

/// Gemini AI Service provider
final geminiAIServiceProvider = Provider<GeminiAIService>((ref) {
  return GeminiAIService();
});

/// Scan remote data source provider
final scanRemoteDataSourceProvider = Provider<ScanRemoteDataSource>((ref) {
  return ScanRemoteDataSourceImpl(
    supabase: ref.watch(supabaseClientProvider),
    aiService: ref.watch(geminiAIServiceProvider),
  );
});

/// Scan repository provider
final scanRepositoryProvider = Provider<ScanRepository>((ref) {
  return ScanRepositoryImpl(
    remoteDataSource: ref.watch(scanRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

/// Scan state notifier
class ScanNotifier extends StateNotifier<ScanState> {
  final ScanRepository _repository;
  final String? _userId;

  ScanNotifier(this._repository, this._userId) : super(ScanState.initial());

  /// Select image for analysis
  void selectImage(File image) {
    state = state.copyWith(
      selectedImage: image,
      analysisResult: null,
      error: null,
    );
  }

  /// Clear selected image
  void clearImage() {
    state = ScanState.initial();
  }

  /// Analyze the selected image
  Future<bool> analyzeImage() async {
    if (state.selectedImage == null) {
      state = state.copyWith(error: 'Please select an image first');
      return false;
    }

    if (_userId == null) {
      state = state.copyWith(error: 'User not authenticated');
      return false;
    }

    state = state.copyWith(
      isLoading: true,
      isAnalyzing: true,
      error: null,
    );

    final result = await _repository.analyzeAndSaveImage(
      imageFile: state.selectedImage!,
      userId: _userId!,
    );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          isAnalyzing: false,
          error: failure.message,
        );
        return false;
      },
      (record) {
        state = state.copyWith(
          isLoading: false,
          isAnalyzing: false,
          analysisResult: record,
        );
        return true;
      },
    );
  }

  /// Ask follow-up question about the analysis
  Future<bool> askFollowUp(String question) async {
    if (state.analysisResult == null) {
      state = state.copyWith(error: 'No analysis result available');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.askFollowUp(
      recordSummary: state.analysisResult!.summary,
      question: question,
    );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
        return false;
      },
      (response) {
        state = state.copyWith(
          isLoading: false,
          followUpResponse: response,
        );
        return true;
      },
    );
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Reset state for new scan
  void reset() {
    state = ScanState.initial();
  }
}

/// Scan provider
final scanProvider = StateNotifierProvider<ScanNotifier, ScanState>((ref) {
  final repository = ref.watch(scanRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  return ScanNotifier(repository, user?.id);
});
