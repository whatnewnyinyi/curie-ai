import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/records_remote_datasource.dart';
import '../../data/repositories/records_repository_impl.dart';
import '../../domain/entities/medical_record_entity.dart';
import '../../domain/repositories/records_repository.dart';

/// Records state
class RecordsState {
  final List<MedicalRecordEntity> records;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final String? selectedType;

  const RecordsState({
    this.records = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
    this.selectedType,
  });

  RecordsState copyWith({
    List<MedicalRecordEntity>? records,
    bool? isLoading,
    String? error,
    String? searchQuery,
    String? selectedType,
  }) {
    return RecordsState(
      records: records ?? this.records,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedType: selectedType ?? this.selectedType,
    );
  }

  /// Get filtered records based on search query and type
  List<MedicalRecordEntity> get filteredRecords {
    var filtered = records;

    // Filter by type
    if (selectedType != null && selectedType!.isNotEmpty) {
      filtered = filtered.where((r) => r.type == selectedType).toList();
    }

    // Filter by search query
    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filtered = filtered.where((r) {
        return r.summary.toLowerCase().contains(query) ||
            (r.documentType?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    return filtered;
  }

  /// Group records by date
  Map<String, List<MedicalRecordEntity>> get groupedByDate {
    final grouped = <String, List<MedicalRecordEntity>>{};
    
    for (final record in filteredRecords) {
      final date = _formatDateKey(record.createdAt);
      grouped.putIfAbsent(date, () => []).add(record);
    }
    
    return grouped;
  }

  String _formatDateKey(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final recordDate = DateTime(date.year, date.month, date.day);

    if (recordDate == today) {
      return 'Today';
    } else if (recordDate == yesterday) {
      return 'Yesterday';
    } else if (now.difference(recordDate).inDays < 7) {
      return 'This Week';
    } else if (now.month == date.month && now.year == date.year) {
      return 'This Month';
    } else {
      return '${_monthName(date.month)} ${date.year}';
    }
  }

  String _monthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  factory RecordsState.initial() => const RecordsState();
}

/// Records remote data source provider
final recordsRemoteDataSourceProvider = Provider<RecordsRemoteDataSource>((ref) {
  return RecordsRemoteDataSourceImpl(
    supabase: ref.watch(supabaseClientProvider),
  );
});

/// Records repository provider
final recordsRepositoryProvider = Provider<RecordsRepository>((ref) {
  return RecordsRepositoryImpl(
    remoteDataSource: ref.watch(recordsRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

/// Records state notifier
class RecordsNotifier extends StateNotifier<RecordsState> {
  final RecordsRepository _repository;
  final String? _userId;

  RecordsNotifier(this._repository, this._userId) : super(RecordsState.initial()) {
    if (_userId != null) {
      loadRecords();
    }
  }

  /// Load all records
  Future<void> loadRecords() async {
    if (_userId == null) return;

    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.getRecords(_userId!);

    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message,
      ),
      (records) => state = state.copyWith(
        isLoading: false,
        records: records,
      ),
    );
  }

  /// Search records
  void search(String query) {
    state = state.copyWith(searchQuery: query);
  }

  /// Filter by type
  void filterByType(String? type) {
    state = state.copyWith(selectedType: type);
  }

  /// Clear filters
  void clearFilters() {
    state = state.copyWith(searchQuery: '', selectedType: null);
  }

  /// Delete a record
  Future<bool> deleteRecord(String recordId) async {
    if (_userId == null) return false;

    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.deleteRecord(
      userId: _userId!,
      recordId: recordId,
    );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
        return false;
      },
      (_) {
        // Remove from local state
        final updatedRecords = state.records
            .where((r) => r.id != recordId)
            .toList();
        state = state.copyWith(
          isLoading: false,
          records: updatedRecords,
        );
        return true;
      },
    );
  }

  /// Refresh records
  Future<void> refresh() async {
    await loadRecords();
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Records provider
final recordsProvider = StateNotifierProvider<RecordsNotifier, RecordsState>((ref) {
  final repository = ref.watch(recordsRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  return RecordsNotifier(repository, user?.id);
});

/// Records stream provider for real-time updates
final recordsStreamProvider = StreamProvider<List<MedicalRecordEntity>>((ref) {
  final repository = ref.watch(recordsRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  
  if (user == null) {
    return Stream.value([]);
  }
  
  return repository.watchRecords(user.id);
});

/// Records count provider
final recordsCountProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(recordsRepositoryProvider);
  final user = ref.watch(currentUserProvider);
  
  if (user == null) return 0;
  
  final result = await repository.getRecordsCount(user.id);
  return result.fold((failure) => 0, (count) => count);
});
