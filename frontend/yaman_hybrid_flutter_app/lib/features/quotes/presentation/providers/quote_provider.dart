import 'package:flutter/foundation.dart';
import 'dart:async';
import '../../data/models/quote_model.dart';
import '../../../../../core/api/repositories/quote_repository.dart';

class QuoteProvider with ChangeNotifier {
  final QuoteRepository _quoteRepository;
  List<Quote> _quotes = [];
  List<Quote> _allQuotes = [];
  Map<String, dynamic> _quoteStats = {
    'totalQuotes': 0,
    'totalValue': 0.0,
    'acceptedValue': 0.0,
    'pendingValue': 0.0,
    'rejectedQuotes': 0,
    'draftQuotes': 0,
    'expiredQuotes': 0,
  };

  bool _isLoading = false;
  String? _error;
  String _sortBy = 'createdAt'; // createdAt, totalAmount, status
  bool _sortDescending = true;
  final Set<int> _selectedQuoteIds = {};
  DateTime? _lastLoadTime;

  static const int _cacheValidityMinutes = 5;

  QuoteProvider(this._quoteRepository);

  List<Quote> get quotes => _quotes;
  List<Quote> get allQuotes => _allQuotes;
  Map<String, dynamic> get quoteStats => _quoteStats;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get sortBy => _sortBy;
  bool get sortDescending => _sortDescending;
  Set<int> get selectedQuoteIds => _selectedQuoteIds;
  bool get hasSelection => _selectedQuoteIds.isNotEmpty;
  int get selectionCount => _selectedQuoteIds.length;

  /// Load quotes with caching support
  Future<void> loadQuotes({
    int? customerId,
    String? status,
    String? searchQuery,
    bool forceRefresh = false,
  }) async {
    // Check cache validity
    if (!forceRefresh &&
        _allQuotes.isNotEmpty &&
        _lastLoadTime != null &&
        DateTime.now().difference(_lastLoadTime!).inMinutes <
            _cacheValidityMinutes) {
      _applyFiltersAndSort(status: status, searchQuery: searchQuery);
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Fetch quotes from API
      final quoteModels = await _quoteRepository.getQuotes(
        customerId: customerId,
        status: status,
        limit: 1000,
      );

      // Convert QuoteModel to Quote
      _allQuotes = quoteModels.map(_convertQuoteModelToQuote).toList();
      _lastLoadTime = DateTime.now();

      _applyFiltersAndSort(status: status, searchQuery: searchQuery);
      _calculateStats();
    } catch (e) {
      _error = _formatError(e);
      debugPrint('Error loading quotes: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Apply filters and sorting to quotes
  void _applyFiltersAndSort({String? status, String? searchQuery}) {
    _quotes = List.from(_allQuotes);

    // Apply status filter
    if (status != null && status != 'all') {
      _quotes = _quotes.where((q) => q.status == status).toList();
    }

    // Apply search filter
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final query = searchQuery.toLowerCase();
      _quotes = _quotes
          .where(
            (q) =>
                q.quoteNumber.toLowerCase().contains(query) ||
                q.description.toLowerCase().contains(query) ||
                (q.customerName?.toLowerCase().contains(query) ?? false) ||
                (q.customerEmail?.toLowerCase().contains(query) ?? false),
          )
          .toList();
    }

    // Apply sorting
    _applySorting();
  }

  /// Apply sorting to quotes
  void _applySorting() {
    _quotes.sort((a, b) {
      int comparison = 0;

      switch (_sortBy) {
        case 'totalAmount':
          comparison = a.totalAmount.compareTo(b.totalAmount);
          break;
        case 'status':
          comparison = a.status.compareTo(b.status);
          break;
        case 'createdAt':
        default:
          comparison = a.createdAt.compareTo(b.createdAt);
      }

      return _sortDescending ? -comparison : comparison;
    });
  }

  /// Change sorting
  void setSorting(String sortBy, {bool? descending}) {
    if (_sortBy == sortBy && descending == null) {
      _sortDescending = !_sortDescending;
    } else {
      _sortBy = sortBy;
      if (descending != null) {
        _sortDescending = descending;
      }
    }
    _applySorting();
    notifyListeners();
  }

  /// Create a new quote (Fixed: Added validation)
  Future<void> createQuote(Quote quote) async {
    try {
      // Fixed: Validate quote data
      if (!quote.isValidStatus()) {
        throw ArgumentError('Invalid status: ${quote.status}');
      }
      if (quote.totalAmount < 0) {
        throw ArgumentError('Total amount cannot be negative');
      }
      if (quote.quoteNumber.isEmpty) {
        throw ArgumentError('Quote number cannot be empty');
      }

      // Create API request
      final request = CreateQuoteRequest(
        customerId: quote.customerId,
        items: quote.items?.map((item) => item.toJson()).toList() ?? [],
        totalAmount: quote.totalAmount,
        currency: 'YER',
        validUntil: quote.expiryDate,
        notes: quote.description,
        createdBy: 1, // Should get from auth provider
      );

      // Call API
      final createdQuoteModel = await _quoteRepository.createQuote(request);
      final createdQuote = _convertQuoteModelToQuote(createdQuoteModel);

      _allQuotes.add(createdQuote);
      _quotes.add(createdQuote);
      _calculateStats();
      _selectedQuoteIds.clear();
      notifyListeners();
    } catch (e) {
      _error = _formatError(e);
      notifyListeners();
      rethrow;
    }
  }

  /// Update existing quote
  Future<void> updateQuote(Quote quote) async {
    try {
      // Create API request
      final request = CreateQuoteRequest(
        customerId: quote.customerId,
        items: quote.items?.map((item) => item.toJson()).toList() ?? [],
        totalAmount: quote.totalAmount,
        currency: 'YER',
        validUntil: quote.expiryDate,
        notes: quote.description,
        createdBy: 1, // Should get from auth provider
      );

      // Call API
      final updatedQuoteModel = await _quoteRepository.updateQuote(
        quote.id,
        request,
      );
      final updatedQuote = _convertQuoteModelToQuote(updatedQuoteModel);

      final allIndex = _allQuotes.indexWhere((q) => q.id == quote.id);
      final filteredIndex = _quotes.indexWhere((q) => q.id == quote.id);

      if (allIndex != -1) {
        _allQuotes[allIndex] = updatedQuote;
      }
      if (filteredIndex != -1) {
        _quotes[filteredIndex] = updatedQuote;
      }

      _calculateStats();
      notifyListeners();
    } catch (e) {
      _error = _formatError(e);
      notifyListeners();
      rethrow;
    }
  }

  /// Delete single quote
  Future<void> deleteQuote(int id) async {
    try {
      // Call API
      await _quoteRepository.deleteQuote(id);

      _allQuotes.removeWhere((q) => q.id == id);
      _quotes.removeWhere((q) => q.id == id);
      _selectedQuoteIds.remove(id);
      _calculateStats();
      notifyListeners();
    } catch (e) {
      _error = _formatError(e);
      notifyListeners();
      rethrow;
    }
  }

  /// Delete multiple quotes
  Future<void> deleteSelectedQuotes() async {
    if (_selectedQuoteIds.isEmpty) return;

    try {
      final ids = List.from(_selectedQuoteIds);

      for (final id in ids) {
        _allQuotes.removeWhere((q) => q.id == id);
        _quotes.removeWhere((q) => q.id == id);
      }

      _selectedQuoteIds.clear();
      _calculateStats();
      notifyListeners();
    } catch (e) {
      _error = _formatError(e);
      notifyListeners();
      rethrow;
    }
  }

  /// Duplicate a quote
  Future<Quote> duplicateQuote(Quote quote) async {
    try {
      // Call API to duplicate
      final duplicatedQuoteModel = await _quoteRepository.duplicateQuote(
        quote.id,
      );
      final newQuote = _convertQuoteModelToQuote(duplicatedQuoteModel);

      _allQuotes.add(newQuote);
      _quotes.add(newQuote);
      _calculateStats();
      notifyListeners();

      return newQuote;
    } catch (e) {
      _error = _formatError(e);
      notifyListeners();
      rethrow;
    }
  }

  /// Update quote status
  Future<void> updateQuoteStatus(int id, String newStatus) async {
    try {
      final quote = _allQuotes.firstWhere((q) => q.id == id);
      final updatedQuote = quote.copyWith(
        status: newStatus,
        updatedAt: DateTime.now(),
      );

      await updateQuote(updatedQuote);
    } catch (e) {
      _error = _formatError(e);
      notifyListeners();
      rethrow;
    }
  }

  /// Select/deselect quote for batch operations
  void toggleQuoteSelection(int id) {
    if (_selectedQuoteIds.contains(id)) {
      _selectedQuoteIds.remove(id);
    } else {
      _selectedQuoteIds.add(id);
    }
    notifyListeners();
  }

  /// Select all visible quotes
  void selectAllVisibleQuotes() {
    _selectedQuoteIds.addAll(_quotes.map((q) => q.id));
    notifyListeners();
  }

  /// Deselect all quotes
  void clearSelection() {
    _selectedQuoteIds.clear();
    notifyListeners();
  }

  /// Calculate statistics (Fixed: Unified status handling)
  void _calculateStats() {
    final totalQuotes = _allQuotes.length;
    final approvedQuotes = _allQuotes
        .where(
          (q) => q.status == 'approved',
        ) // Fixed: using 'approved' consistently
        .length;
    final sentQuotes = _allQuotes.where((q) => q.status == 'sent').length;
    final rejectedQuotes = _allQuotes
        .where((q) => q.status == 'rejected')
        .length;
    final draftQuotes = _allQuotes.where((q) => q.status == 'draft').length;
    final expiredQuotes = _allQuotes.where((q) => q.isExpired).length;

    // Calculate totals safely
    final totalValue = _allQuotes.isEmpty
        ? 0.0
        : _allQuotes.fold(0.0, (sum, q) => sum + q.totalAmount);

    final approvedValue = _allQuotes
        .where(
          (q) => q.status == 'approved',
        ) // Fixed: using 'approved' consistently
        .fold(0.0, (sum, q) => sum + q.totalAmount);

    final pendingValue = _allQuotes
        .where((q) => q.status == 'sent' || q.status == 'draft')
        .fold(0.0, (sum, q) => sum + q.totalAmount);

    _quoteStats = {
      'totalQuotes': totalQuotes,
      'approvedQuotes': approvedQuotes,
      'sentQuotes': sentQuotes,
      'rejectedQuotes': rejectedQuotes,
      'draftQuotes': draftQuotes,
      'expiredQuotes': expiredQuotes,
      'totalValue': totalValue,
      'approvedValue': approvedValue, // Fixed: renamed from 'acceptedValue'
      'pendingValue': pendingValue,
    };
  }

  /// Convert QuoteModel from API to Quote for the provider
  Quote _convertQuoteModelToQuote(QuoteModel model) {
    return Quote(
      id: model.id,
      customerId: model.customerId,
      quoteNumber: model.quoteNumber,
      status: model.status,
      totalAmount: model.totalAmount,
      description: model.notes ?? '',
      createdAt: model.createdAt,
      expiryDate: model.validUntil,
      updatedAt: model.updatedAt,
      items: model.items.asMap().entries.map((entry) {
        final item = entry.value;
        final index = entry.key;
        return QuoteItem(
          id: index, // Use index as temporary ID since API model doesn't provide id
          quoteId: item.quoteId ?? model.id,
          serviceId: 0,
          serviceName: item.serviceName,
          quantity: item.quantity,
          unitPrice: item.unitPrice,
          totalPrice: item.totalPrice,
          notes: item.notes,
        );
      }).toList(),
    );
  }

  /// Format error message
  String _formatError(dynamic error) {
    if (error is String) return error;
    return error.toString();
  }

  /// Clear cache and reload
  Future<void> refreshQuotes({String? status, String? searchQuery}) async {
    _lastLoadTime = null;
    await loadQuotes(
      status: status,
      searchQuery: searchQuery,
      forceRefresh: true,
    );
  }

  /// Clear all data
  void clearAllData() {
    _quotes.clear();
    _allQuotes.clear();
    _selectedQuoteIds.clear();
    _error = null;
    _lastLoadTime = null;
    notifyListeners();
  }
}
