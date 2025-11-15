import 'package:flutter/foundation.dart';
import '../../data/models/service_model.dart';
import '../../../../../../../core/api/repositories/service_repository.dart';

class ServiceProvider extends ChangeNotifier {
  final ServiceRepository _serviceRepository;
  List<Service> _services = [];
  final List<Service> _selectedServices = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Service> get services => _services;
  List<Service> get selectedServices => _selectedServices;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Constructor with dependency injection
  ServiceProvider(this._serviceRepository) {
    _initializeMockData();
  }

  void _initializeMockData() {
    // Keep mock data as fallback for offline scenarios
    _services = [
      const Service(
        id: 1,
        name: 'فحص شامل',
        description: 'فحص شامل للسيارة',
        price: 150.0,
        category: 'فحوصات',
        duration: '1 ساعة',
      ),
      const Service(
        id: 2,
        name: 'تغيير الزيت',
        description: 'تغيير زيت المحرك والفلتر',
        price: 75.0,
        category: 'صيانة',
        duration: '30 دقيقة',
      ),
      const Service(
        id: 3,
        name: 'فحص الفرامل',
        description: 'فحص شامل لنظام الفرامل',
        price: 100.0,
        category: 'فحوصات',
        duration: '45 دقيقة',
      ),
      const Service(
        id: 4,
        name: 'تبديل الإطارات',
        description: 'فحص وتوازن الإطارات',
        price: 120.0,
        category: 'صيانة',
        duration: '1 ساعة',
      ),
    ];
  }

  /// Load services from the Service Catalog API
  /// Falls back to mock data if the API call fails
  Future<void> loadServices({String? category}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final services = await _serviceRepository.getServices(
        category: category,
        isActive: true,
      );
      _services = services;
      _error = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      // Log error but use mock data as fallback
      _error = 'فشل تحميل الخدمات من الخادم، يتم استخدام البيانات المؤقتة: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleService(Service service) {
    if (_selectedServices.contains(service)) {
      _selectedServices.remove(service);
    } else {
      _selectedServices.add(service);
    }
    notifyListeners();
  }

  void addService(Service service) {
    if (!_selectedServices.any((s) => s.id == service.id)) {
      _selectedServices.add(service);
      notifyListeners();
    }
  }

  void removeService(Service service) {
    _selectedServices.removeWhere((s) => s.id == service.id);
    notifyListeners();
  }

  void clearSelection() {
    _selectedServices.clear();
    notifyListeners();
  }

  Service? getServiceById(int? id) {
    if (id == null) return null;
    try {
      return _services.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }

  double getTotalPrice() {
    return _selectedServices.fold(0.0, (sum, service) => sum + service.price);
  }
}
