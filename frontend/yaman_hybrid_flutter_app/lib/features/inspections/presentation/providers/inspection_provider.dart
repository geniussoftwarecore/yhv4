import 'package:flutter/foundation.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_constants.dart';
import '../../data/models/inspection_model.dart';

class InspectionProvider extends ChangeNotifier {
  final ApiClient _apiClient;
  final List<Inspection> _inspections = [];
  Inspection? _selectedInspection;
  bool _isLoading = false;
  String? _error;

  InspectionProvider(this._apiClient);

  // Getters
  List<Inspection> get inspections => _inspections;
  Inspection? get selectedInspection => _selectedInspection;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadInspections() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiClient.get(
        APIConstants.inspectionServiceUrl,
        APIEndpoints.inspections,
      );

      final inspectionsList = response['data'] as List<dynamic>? ?? [];
      _inspections.clear();
      _inspections.addAll(
        inspectionsList
            .map((i) => Inspection.fromJson(i as Map<String, dynamic>))
            .toList(),
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'فشل تحميل الفحوصات: $e';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> createInspection(Inspection inspection) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiClient.post(
        APIConstants.inspectionServiceUrl,
        APIEndpoints.inspections,
        inspection.toJson(),
      );

      final newInspection = Inspection.fromJson(
        response['data'] as Map<String, dynamic>,
      );
      _inspections.add(newInspection);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'فشل إنشاء الفحص: $e';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateInspection(Inspection inspection) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (inspection.id == null) {
        throw Exception('فشل تحديث الفحص: معرف الفحص غير موجود');
      }

      final endpoint = '${APIEndpoints.inspections}/${inspection.id}';
      final response = await _apiClient.put(
        APIConstants.inspectionServiceUrl,
        endpoint,
        inspection.toJson(),
      );

      final updatedInspection = Inspection.fromJson(
        response['data'] as Map<String, dynamic>,
      );
      final index = _inspections.indexWhere((i) => i.id == inspection.id);
      if (index >= 0) {
        _inspections[index] = updatedInspection;
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'فشل تحديث الفحص: $e';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteInspection(int inspectionId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final endpoint = '${APIEndpoints.inspections}/$inspectionId';
      await _apiClient.delete(APIConstants.inspectionServiceUrl, endpoint);
      _inspections.removeWhere((i) => i.id == inspectionId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'فشل حذف الفحص: $e';
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  void selectInspection(Inspection inspection) {
    _selectedInspection = inspection;
    notifyListeners();
  }

  void clearSelection() {
    _selectedInspection = null;
    notifyListeners();
  }

  Inspection? getInspectionById(int? id) {
    if (id == null) return null;
    try {
      return _inspections.firstWhere((i) => i.id == id);
    } catch (e) {
      return null;
    }
  }
}
