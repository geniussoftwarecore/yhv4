import 'package:equatable/equatable.dart';

class Service extends Equatable {
  final int? id;
  final String name;
  final String? description;
  final double price;
  final String? category;
  final String? duration;
  final bool? isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Service({
    this.id,
    required this.name,
    this.description,
    required this.price,
    this.category,
    this.duration,
    this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  Service copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    String? category,
    String? duration,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Service(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      duration: duration ?? this.duration,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'duration': duration,
      'is_active': isActive,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] as int?,
      name: json['name'] as String? ?? 'Unknown',
      description: json['description'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] as String?,
      duration: json['duration'] as String?,
      isActive: json['is_active'] as bool? ?? true,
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
    name,
    description,
    price,
    category,
    duration,
    isActive,
    createdAt,
    updatedAt,
  ];

  @override
  String toString() =>
      'Service(id: $id, name: $name, price: $price, category: $category)';
}
