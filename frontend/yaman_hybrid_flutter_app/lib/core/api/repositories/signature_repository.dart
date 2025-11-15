import 'package:dio/dio.dart';
import '../../../features/signature/data/models/signature_model.dart';
import '../api_constants.dart';

class SignatureRepository {
  final Dio _dio;

  SignatureRepository(this._dio);

  /// Submit a new signature
  Future<Signature> submitSignature(SignatureCreateModel signatureData) async {
    try {
      final response = await _dio.post(
        '${APIConstants.quotesServiceUrl}${APIEndpoints.signatures}',
        data: signatureData.toJson(),
      );

      return Signature.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get all signatures with optional filters
  Future<List<Signature>> getSignatures({
    int? documentId,
    String? documentType,
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      final params = {
        'skip': skip,
        'limit': limit,
        if (documentId != null) 'document_id': documentId,
        if (documentType != null) 'document_type': documentType,
      };

      final response = await _dio.get(
        '${APIConstants.quotesServiceUrl}${APIEndpoints.signatures}',
        queryParameters: params,
      );

      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => Signature.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get a specific signature by ID
  Future<Signature> getSignature(int id) async {
    try {
      final response = await _dio.get(
        '${APIConstants.quotesServiceUrl}${APIEndpoints.signatures}/$id',
      );

      return Signature.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Delete a signature by ID
  Future<void> deleteSignature(int id) async {
    try {
      await _dio.delete(
        '${APIConstants.quotesServiceUrl}${APIEndpoints.signatures}/$id',
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Verify a signature
  Future<Map<String, dynamic>> verifySignature(int id) async {
    try {
      final response = await _dio.post(
        '${APIConstants.quotesServiceUrl}${APIEndpoints.signatureVerify}/$id',
      );

      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get signatures for a specific document
  Future<List<Signature>> getSignaturesByDocument(
    int documentId,
    String documentType,
  ) async {
    try {
      final response = await _dio.get(
        '${APIConstants.quotesServiceUrl}${APIEndpoints.signatures}',
        queryParameters: {
          'document_id': documentId,
          'document_type': documentType,
        },
      );

      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => Signature.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle DioException and convert to user-friendly error message
  String _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.sendTimeout:
        return 'Request timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Response timeout. Please try again.';
      case DioExceptionType.badResponse:
        return error.response?.data?['message'] ??
            'Server error: ${error.response?.statusCode}';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.unknown:
        return error.message ?? 'An unexpected error occurred.';
      default:
        return 'An error occurred: ${error.message}';
    }
  }
}
