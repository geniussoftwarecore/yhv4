import 'package:dio/dio.dart';
import '../api_constants.dart';
import '../../../features/inspections/data/models/vehicle_model.dart';

class VehicleRepository {
  final Dio _dio;

  VehicleRepository(this._dio);

  /// Fetch all vehicles with optional filters
  Future<List<Vehicle>> getVehicles({
    int? customerId,
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      final params = {
        'skip': skip,
        'limit': limit,
        if (customerId != null) 'customer_id': customerId,
      };

      final response = await _dio.get(
        '${APIConstants.inspectionServiceUrl}${APIEndpoints.vehicles}',
        queryParameters: params,
      );

      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => Vehicle.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Fetch a single vehicle by ID
  Future<Vehicle> getVehicle(int id) async {
    try {
      final response = await _dio.get(
        '${APIConstants.inspectionServiceUrl}${APIEndpoints.vehicles}/$id',
      );

      return Vehicle.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Fetch vehicles for a specific customer
  Future<List<Vehicle>> getCustomerVehicles(int customerId) async {
    return getVehicles(customerId: customerId);
  }

  String _handleError(DioException e) {
    if (e.response?.statusCode == 404) {
      return 'المركبة غير موجودة';
    } else if (e.type == DioExceptionType.connectionTimeout) {
      return 'انتهت مهلة الاتصال';
    } else if (e.type == DioExceptionType.unknown) {
      return 'خطأ في الاتصال بالخادم';
    }
    return e.message ?? 'خطأ غير معروف';
  }
}
