import 'package:equatable/equatable.dart';

class Vehicle extends Equatable {
  final int? id;
  final int customerId;
  final String licensePlate;
  final String vin;
  final String make;
  final String model;
  final int year;
  final String color;
  final String? mileage;
  final String? fuelType;
  final String? engineNumber;
  final String? registrationExpiry;
  final DateTime? lastServiceDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Vehicle({
    this.id,
    required this.customerId,
    required this.licensePlate,
    required this.vin,
    required this.make,
    required this.model,
    required this.year,
    required this.color,
    this.mileage,
    this.fuelType,
    this.engineNumber,
    this.registrationExpiry,
    this.lastServiceDate,
    this.createdAt,
    this.updatedAt,
  });

  Vehicle copyWith({
    int? id,
    int? customerId,
    String? licensePlate,
    String? vin,
    String? make,
    String? model,
    int? year,
    String? color,
    String? mileage,
    String? fuelType,
    String? engineNumber,
    String? registrationExpiry,
    DateTime? lastServiceDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      licensePlate: licensePlate ?? this.licensePlate,
      vin: vin ?? this.vin,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      color: color ?? this.color,
      mileage: mileage ?? this.mileage,
      fuelType: fuelType ?? this.fuelType,
      engineNumber: engineNumber ?? this.engineNumber,
      registrationExpiry: registrationExpiry ?? this.registrationExpiry,
      lastServiceDate: lastServiceDate ?? this.lastServiceDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'license_plate': licensePlate,
      'vin': vin,
      'make': make,
      'model': model,
      'year': year,
      'color': color,
      'mileage': mileage,
      'fuel_type': fuelType,
      'engine_number': engineNumber,
      'registration_expiry': registrationExpiry,
      'last_service_date': lastServiceDate?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] as int?,
      customerId: json['customer_id'] as int? ?? 0,
      licensePlate: json['license_plate'] as String? ?? '',
      vin: json['vin'] as String? ?? '',
      make: json['make'] as String? ?? '',
      model: json['model'] as String? ?? '',
      year: json['year'] as int? ?? DateTime.now().year,
      color: json['color'] as String? ?? '',
      mileage: json['mileage'] as String?,
      fuelType: json['fuel_type'] as String?,
      engineNumber: json['engine_number'] as String?,
      registrationExpiry: json['registration_expiry'] as String?,
      lastServiceDate: json['last_service_date'] != null
          ? DateTime.tryParse(json['last_service_date'] as String)
          : null,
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
    licensePlate,
    vin,
    make,
    model,
    year,
    color,
    mileage,
    fuelType,
    engineNumber,
    registrationExpiry,
    lastServiceDate,
    createdAt,
    updatedAt,
  ];

  @override
  String toString() =>
      'Vehicle(id: $id, licensePlate: $licensePlate, make: $make, model: $model, year: $year)';
}
