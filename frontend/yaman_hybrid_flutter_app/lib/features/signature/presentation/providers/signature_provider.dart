import 'package:flutter/foundation.dart';
import '../../data/models/signature_model.dart';
import '../../../../core/api/repositories/signature_repository.dart';

class SignatureProvider with ChangeNotifier {
  final SignatureRepository _signatureRepository;
  List<Signature> _signatures = [];
  bool _isLoading = false;
  String? _error;

  List<Signature> get signatures => _signatures;
  bool get isLoading => _isLoading;
  String? get error => _error;

  SignatureProvider(this._signatureRepository);

  /// Submit a new signature via API
  Future<Signature?> submitSignature(SignatureCreateModel signatureData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Make actual API call to submit signature
      final signature = await _signatureRepository.submitSignature(
        signatureData,
      );
      _signatures.add(signature);
      notifyListeners();
      return signature;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      debugPrint('❌ Error submitting signature: $_error');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load signatures from API with optional filters
  Future<void> loadSignatures({
    int? documentId,
    String? documentType,
    bool forceRefresh = false,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Fetch signatures from API
      _signatures = await _signatureRepository.getSignatures(
        documentId: documentId,
        documentType: documentType,
      );

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ Error loading signatures: $_error');
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Delete a signature via API
  Future<bool> deleteSignature(int id) async {
    try {
      await _signatureRepository.deleteSignature(id);
      _signatures.removeWhere((s) => s.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ Error deleting signature: $_error');
      notifyListeners();
      return false;
    }
  }

  /// Get a specific signature by ID
  Future<Signature?> getSignature(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final signature = await _signatureRepository.getSignature(id);
      return signature;
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ Error fetching signature: $_error');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Verify a signature via API
  Future<bool> verifySignature(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _signatureRepository.verifySignature(id);
      final isVerified = result['verified'] ?? false;
      return isVerified;
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ Error verifying signature: $_error');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
