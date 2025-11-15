import 'package:flutter/foundation.dart';
import '../../../../core/api/repositories/customer_repository.dart';
import '../../data/models/customer_model.dart';

class CustomerProvider extends ChangeNotifier {
  final CustomerRepository _customerRepository;
  List<Customer> _customers = [];
  Customer? _selectedCustomer;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Customer> get customers => _customers;
  Customer? get selectedCustomer => _selectedCustomer;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Constructor with repository injection
  CustomerProvider(this._customerRepository) {
    _initializeMockData();
  }

  void _initializeMockData() {
    _customers = [
      const Customer(
        id: 1,
        name: 'محمد أحمد',
        email: 'mohammed@example.com',
        phone: '9665555555',
        address: 'شارع الملك فهد',
        city: 'الرياض',
      ),
      const Customer(
        id: 2,
        name: 'فاطمة علي',
        email: 'fatima@example.com',
        phone: '9665555556',
        address: 'شارع العليا',
        city: 'جدة',
      ),
      const Customer(
        id: 3,
        name: 'سارة محمود',
        email: 'sarah@example.com',
        phone: '9665555557',
        address: 'حي النور',
        city: 'الدمام',
      ),
    ];
  }

  Future<void> loadCustomers({
    String? searchQuery,
    String? status,
    int skip = 0,
    int limit = 100,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final customerModels = await _customerRepository.getCustomers(
        searchQuery: searchQuery,
        status: status,
        skip: skip,
        limit: limit,
      );

      // Convert repository models to UI models
      _customers = customerModels
          .map(
            (m) => Customer(
              id: m.id,
              name: m.name,
              email: m.email,
              phone: m.phone,
              address: m.address,
              city: m.city,
            ),
          )
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'فشل تحميل العملاء: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectCustomer(Customer customer) {
    _selectedCustomer = customer;
    notifyListeners();
  }

  void clearSelection() {
    _selectedCustomer = null;
    notifyListeners();
  }

  Customer? getCustomerById(int? id) {
    if (id == null) return null;
    try {
      return _customers.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }
}
