import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../../data/models/inspection_model.dart' as data_models;
import '../../data/repositories/inspection_repository.dart' as data_repos;
import '../../domain/usecases/get_inspections_usecase.dart';

// Repository Provider
final inspectionRepositoryProvider = Provider((ref) {
  return data_repos.InspectionRepositoryImpl(client: http.Client());
});

// Use Case Providers
final getInspectionsUseCaseProvider = Provider<GetInspectionsUseCase>((ref) {
  final repository = ref.watch(inspectionRepositoryProvider);
  return GetInspectionsUseCase(repository);
});

// State Notifier for Inspections
class InspectionsNotifier
    extends StateNotifier<AsyncValue<List<data_models.InspectionModel>>> {
  final GetInspectionsUseCase _getInspectionsUseCase;

  InspectionsNotifier(this._getInspectionsUseCase)
    : super(const AsyncValue.loading()) {
    loadInspections();
  }

  Future<void> loadInspections({int? customerId, int? inspectorId}) async {
    state = const AsyncValue.loading();
    try {
      final inspections = await _getInspectionsUseCase.execute(
        customerId: customerId,
        inspectorId: inspectorId,
      );
      // Convert entities to models for UI
      final models = inspections.map((entity) {
        return data_models.InspectionModel(
          id: entity.id,
          customerId: entity.customerId,
          vehicleId: 0,
          inspectionType: entity.inspectionType.toString().split('.').last,
          findings: entity.observations ?? '',
          recommendations: entity.recommendations ?? '',
          notes: '',
          status: entity.status.toString().split('.').last,
          priorityLevel: 1,
          serviceIds: const [],
          createdAt: entity.createdAt,
          updatedAt: entity.updatedAt,
        );
      }).toList();
      state = AsyncValue.data(models);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    await loadInspections();
  }
}

// State Notifier Provider
final inspectionsProvider =
    StateNotifierProvider<
      InspectionsNotifier,
      AsyncValue<List<data_models.InspectionModel>>
    >((ref) {
      final getInspectionsUseCase = ref.watch(getInspectionsUseCaseProvider);
      return InspectionsNotifier(getInspectionsUseCase);
    });

// Selected Inspection Provider
final selectedInspectionProvider = StateProvider<data_models.InspectionModel?>(
  (ref) => null,
);
