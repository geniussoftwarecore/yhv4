import 'package:dio/dio.dart';
import '../../../features/inspections/data/models/service_model.dart';
import '../api_constants.dart';

class ServiceRepository {
  final Dio _dio;

  ServiceRepository(this._dio);

  /// Fetch all services from the Service Catalog API
  Future<List<Service>> getServices({
    int skip = 0,
    int limit = 100,
    String? category,
    bool? isActive,
  }) async {
    try {
      final params = {
        'skip': skip,
        'limit': limit,
        if (category != null) 'category': category,
        if (isActive != null) 'is_active': isActive,
      };

      final response = await _dio.get(
        '${APIConstants.serviceCatalogServiceUrl}${APIEndpoints.services}',
        queryParameters: params,
      );

      final List<dynamic> data = response.data is List
          ? response.data
          : (response.data['data'] ?? []);
      return data
          .map((json) => Service.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Fetch a single service by ID
  Future<Service> getService(int id) async {
    try {
      final response = await _dio.get(
        '${APIConstants.serviceCatalogServiceUrl}${APIEndpoints.services}/$id',
      );

      return Service.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Create a new service (Admin only)
  Future<Service> createService(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(
        '${APIConstants.serviceCatalogServiceUrl}${APIEndpoints.services}',
        data: data,
      );

      return Service.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Update an existing service
  Future<Service> updateService(int id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put(
        '${APIConstants.serviceCatalogServiceUrl}${APIEndpoints.services}/$id',
        data: data,
      );

      return Service.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Delete a service
  Future<void> deleteService(int id) async {
    try {
      await _dio.delete(
        '${APIConstants.serviceCatalogServiceUrl}${APIEndpoints.services}/$id',
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle Dio errors and return user-friendly messages
  String _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'انتهت مهلة الاتصال بالخادم';
      case DioExceptionType.receiveTimeout:
        return 'انتهت مهلة استقبال البيانات';
      case DioExceptionType.badResponse:
        if (e.response?.statusCode == 404) {
          return 'الخدمة غير موجودة';
        } else if (e.response?.statusCode == 403) {
          return 'ليس لديك صلاحية للوصول إلى هذا المورد';
        }
        return 'خطأ من الخادم: ${e.response?.statusCode}';
      case DioExceptionType.cancel:
        return 'تم إلغاء الطلب';
      default:
        return e.message ?? 'حدث خطأ غير معروف';
    }
  }
}
