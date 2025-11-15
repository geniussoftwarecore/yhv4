import 'package:flutter/foundation.dart';

class Quote {
  final int id;
  final int customerId;
  final String quoteNumber;
  final String status; // draft, sent, approved, rejected, expired
  final double totalAmount;
  final String description;
  final DateTime createdAt;
  final DateTime? expiryDate;
  final DateTime? updatedAt;
  final List<QuoteItem>? items;
  final String? customerName;
  final String? customerEmail;
  final int? validityDays; // Fixed: Changed from String to int

  // Status constants for type safety
  static const String statusDraft = 'draft';
  static const String statusSent = 'sent';
  static const String statusApproved = 'approved';
  static const String statusRejected = 'rejected';
  static const String statusExpired = 'expired';

  static const List<String> validStatuses = [
    statusDraft,
    statusSent,
    statusApproved,
    statusRejected,
    statusExpired,
  ];

  Quote({
    required this.id,
    required this.customerId,
    required this.quoteNumber,
    required this.status,
    required this.totalAmount,
    required this.description,
    required this.createdAt,
    this.expiryDate,
    this.updatedAt,
    this.items,
    this.customerName,
    this.customerEmail,
    this.validityDays,
  });

  /// Check if quote is expired (Fixed: Better null safety)
  bool get isExpired {
    if (expiryDate == null) return false;
    return DateTime.now().isAfter(expiryDate!);
  }

  /// Get days remaining for expiry (Fixed: Better calculation)
  int get daysUntilExpiry {
    if (expiryDate == null) return -1; // -1 means no expiry date
    final difference = expiryDate!.difference(DateTime.now()).inDays;
    return difference >= 0 ? difference : 0;
  }

  /// Check if status is valid
  bool isValidStatus() => validStatuses.contains(status);

  /// Create a copy with modified fields
  Quote copyWith({
    int? id,
    int? customerId,
    String? quoteNumber,
    String? status,
    double? totalAmount,
    String? description,
    DateTime? createdAt,
    DateTime? expiryDate,
    DateTime? updatedAt,
    List<QuoteItem>? items,
    String? customerName,
    String? customerEmail,
    int? validityDays,
  }) {
    return Quote(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      quoteNumber: quoteNumber ?? this.quoteNumber,
      status: status ?? this.status,
      totalAmount: totalAmount ?? this.totalAmount,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      expiryDate: expiryDate ?? this.expiryDate,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      validityDays: validityDays ?? this.validityDays,
    );
  }

  factory Quote.fromJson(Map<String, dynamic> json) {
    try {
      // Fixed: Better error handling and type safety
      String status = json['status'] as String? ?? statusDraft;
      if (!validStatuses.contains(status)) {
        status = statusDraft;
      }

      final parsedCreatedAt = _parseDateTime(json['createdAt']);
      return Quote(
        id: json['id'] as int? ?? 0,
        customerId: json['customerId'] as int? ?? 0,
        quoteNumber: (json['quoteNumber'] as String? ?? '').trim(),
        status: status,
        totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
        description: (json['description'] as String? ?? '').trim(),
        createdAt: parsedCreatedAt ?? DateTime.now(),
        expiryDate: _parseDateTime(json['expiryDate']),
        updatedAt: _parseDateTime(json['updatedAt']),
        items: (json['items'] as List?)
            ?.map((e) => QuoteItem.fromJson(e as Map<String, dynamic>))
            .whereType<QuoteItem>()
            .toList(),
        customerName: (json['customerName'] as String? ?? '').isEmpty
            ? null
            : (json['customerName'] as String?),
        customerEmail: (json['customerEmail'] as String? ?? '').isEmpty
            ? null
            : (json['customerEmail'] as String?),
        validityDays: json['validityDays'] as int?,
      );
    } catch (e) {
      throw FormatException('Invalid Quote JSON: $e');
    }
  }

  /// Helper method to safely parse DateTime (Fixed: Centralized parsing)
  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    try {
      if (value is DateTime) return value;
      if (value is String && value.isNotEmpty) {
        return DateTime.parse(value);
      }
    } catch (e) {
      debugPrint('Error parsing datetime: $e');
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'quoteNumber': quoteNumber,
      'status': status,
      'totalAmount': totalAmount,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'expiryDate': expiryDate?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'items': items?.map((e) => e.toJson()).toList(),
      'customerName': customerName,
      'customerEmail': customerEmail,
      'validityDays': validityDays,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Quote && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'Quote(id: $id, quoteNumber: $quoteNumber, status: $status, totalAmount: $totalAmount)';
}

class QuoteItem {
  final int id;
  final int quoteId;
  final int serviceId;
  final String serviceName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? notes;

  QuoteItem({
    required this.id,
    required this.quoteId,
    required this.serviceId,
    required this.serviceName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.notes,
  });

  /// Create a copy with modified fields (Fixed: Added missing copyWith)
  QuoteItem copyWith({
    int? id,
    int? quoteId,
    int? serviceId,
    String? serviceName,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
    String? notes,
  }) {
    return QuoteItem(
      id: id ?? this.id,
      quoteId: quoteId ?? this.quoteId,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      notes: notes ?? this.notes,
    );
  }

  factory QuoteItem.fromJson(Map<String, dynamic> json) {
    try {
      // Fixed: Better error handling
      return QuoteItem(
        id: json['id'] as int? ?? 0,
        quoteId: json['quoteId'] as int? ?? 0,
        serviceId: json['serviceId'] as int? ?? 0,
        serviceName: (json['serviceName'] as String? ?? '').trim(),
        quantity: json['quantity'] as int? ?? 1,
        unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
        totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
        notes: (json['notes'] as String? ?? '').isEmpty
            ? null
            : (json['notes'] as String?),
      );
    } catch (e) {
      throw FormatException('Invalid QuoteItem JSON: $e');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quoteId': quoteId,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
      'notes': notes,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuoteItem && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'QuoteItem(id: $id, serviceName: $serviceName, quantity: $quantity)';
}

class QuoteItemModel {
  final int? id;
  final int? quoteId;
  final int? serviceId;
  final String serviceName;
  final String? description;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? notes;
  final String? estimatedDuration;
  final DateTime? createdAt;

  QuoteItemModel({
    this.id,
    this.quoteId,
    this.serviceId,
    required this.serviceName,
    this.description,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.notes,
    this.estimatedDuration,
    this.createdAt,
  });

  QuoteItemModel copyWith({
    int? id,
    int? quoteId,
    int? serviceId,
    String? serviceName,
    String? description,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
    String? notes,
    String? estimatedDuration,
    DateTime? createdAt,
  }) {
    return QuoteItemModel(
      id: id ?? this.id,
      quoteId: quoteId ?? this.quoteId,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      notes: notes ?? this.notes,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
