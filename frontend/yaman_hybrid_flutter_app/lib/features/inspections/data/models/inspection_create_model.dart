import 'service_model.dart';

/// Simple model for creating inspections
class InspectionCreateModel {
  final int? id;
  final int customerId;
  final int vehicleId;
  final String inspectionType;
  final int priorityLevel;
  final String findings;
  final String recommendations;
  final String notes;
  final List<Service> selectedServices;
  final List<String> attachedFilePaths;
  final List<String> attachedImagePaths;
  final DateTime createdAt;
  final DateTime? updatedAt;

  InspectionCreateModel({
    this.id,
    required this.customerId,
    required this.vehicleId,
    required this.inspectionType,
    required this.priorityLevel,
    required this.findings,
    required this.recommendations,
    required this.notes,
    required this.selectedServices,
    required this.attachedFilePaths,
    required this.attachedImagePaths,
    required this.createdAt,
    this.updatedAt,
  });

  factory InspectionCreateModel.fromJson(Map<String, dynamic> json) {
    return InspectionCreateModel(
      id: json['id'] as int?,
      customerId: json['customerId'] as int,
      vehicleId: json['vehicleId'] as int,
      inspectionType: json['inspectionType'] as String,
      priorityLevel: json['priorityLevel'] as int,
      findings: json['findings'] as String,
      recommendations: json['recommendations'] as String,
      notes: json['notes'] as String,
      selectedServices:
          (json['selectedServices'] as List?)
              ?.map((e) => Service.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      attachedFilePaths: List<String>.from(
        json['attachedFilePaths'] as List? ?? [],
      ),
      attachedImagePaths: List<String>.from(
        json['attachedImagePaths'] as List? ?? [],
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'vehicleId': vehicleId,
      'inspectionType': inspectionType,
      'priorityLevel': priorityLevel,
      'findings': findings,
      'recommendations': recommendations,
      'notes': notes,
      'selectedServices': selectedServices.map((s) => s.toJson()).toList(),
      'attachedFilePaths': attachedFilePaths,
      'attachedImagePaths': attachedImagePaths,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
