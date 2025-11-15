import 'package:equatable/equatable.dart';

/// Main inspection model for data layer - kept as Inspection but exported as InspectionModel too
class Inspection extends Equatable {
  final int? id;
  final int customerId;
  final int vehicleId;
  final String inspectionType;
  final String findings;
  final String recommendations;
  final String? notes;
  final String status;
  final int priorityLevel;
  final List<int>? serviceIds;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Inspection({
    this.id,
    required this.customerId,
    required this.vehicleId,
    required this.inspectionType,
    required this.findings,
    required this.recommendations,
    this.notes,
    this.status = 'pending',
    this.priorityLevel = 1,
    this.serviceIds,
    this.createdAt,
    this.updatedAt,
  });

  Inspection copyWith({
    int? id,
    int? customerId,
    int? vehicleId,
    String? inspectionType,
    String? findings,
    String? recommendations,
    String? notes,
    String? status,
    int? priorityLevel,
    List<int>? serviceIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Inspection(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      vehicleId: vehicleId ?? this.vehicleId,
      inspectionType: inspectionType ?? this.inspectionType,
      findings: findings ?? this.findings,
      recommendations: recommendations ?? this.recommendations,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      priorityLevel: priorityLevel ?? this.priorityLevel,
      serviceIds: serviceIds ?? this.serviceIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'vehicle_id': vehicleId,
      'inspection_type': inspectionType,
      'findings': findings,
      'recommendations': recommendations,
      'notes': notes,
      'status': status,
      'priority_level': priorityLevel,
      'service_ids': serviceIds,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory Inspection.fromJson(Map<String, dynamic> json) {
    return Inspection(
      id: json['id'] as int?,
      customerId: json['customer_id'] as int? ?? 0,
      vehicleId: json['vehicle_id'] as int? ?? 0,
      inspectionType: json['inspection_type'] as String? ?? 'standard',
      findings: json['findings'] as String? ?? '',
      recommendations: json['recommendations'] as String? ?? '',
      notes: json['notes'] as String?,
      status: json['status'] as String? ?? 'pending',
      priorityLevel: json['priority_level'] as int? ?? 1,
      serviceIds: (json['service_ids'] as List<dynamic>?)
          ?.whereType<int>()
          .toList(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
    id,
    customerId,
    vehicleId,
    inspectionType,
    findings,
    recommendations,
    notes,
    status,
    priorityLevel,
    serviceIds,
    createdAt,
    updatedAt,
  ];

  @override
  String toString() =>
      'Inspection(id: $id, customerId: $customerId, vehicleId: $vehicleId, status: $status)';
}

/// Alias for compatibility with data layer - InspectionModel is the same as Inspection
typedef InspectionModel = Inspection;
