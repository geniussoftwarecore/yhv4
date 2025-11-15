import 'package:flutter/foundation.dart';
import '../../../../core/api/repositories/vehicle_repository.dart';
import '../../data/models/vehicle_model.dart';

class VehicleProvider extends ChangeNotifier {
  final VehicleRepository _vehicleRepository;

  List<Vehicle> _allVehicles = [];
  List<Vehicle> _customerVehicles = [];
  Vehicle? _selectedVehicle;
  bool _isLoading = false;
  String? _error;
  int? _selectedCustomerId;

  // Getters
  List<Vehicle> get allVehicles => _allVehicles;
  List<Vehicle> get customerVehicles => _customerVehicles;
  Vehicle? get selectedVehicle => _selectedVehicle;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int? get selectedCustomerId => _selectedCustomerId;

  // Constructor with dependency injection
  VehicleProvider({required VehicleRepository vehicleRepository})
    : _vehicleRepository = vehicleRepository;

  Future<void> loadVehicles() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _allVehicles = await _vehicleRepository.getVehicles();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'فشل تحميل المركبات: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void loadCustomerVehicles(int customerId) {
    _selectedCustomerId = customerId;
    _customerVehicles = _allVehicles
        .where((v) => v.customerId == customerId)
        .toList();
    notifyListeners();
  }

  void selectVehicle(Vehicle vehicle) {
    _selectedVehicle = vehicle;
    notifyListeners();
  }

  void clearSelection() {
    _selectedVehicle = null;
    notifyListeners();
  }

  Vehicle? getVehicleById(int? id) {
    if (id == null) return null;
    try {
      return _allVehicles.firstWhere((v) => v.id == id);
    } catch (e) {
      return null;
    }
  }
}
