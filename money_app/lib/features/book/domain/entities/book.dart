import 'package:equatable/equatable.dart';

class Book extends Equatable {
  final String id;
  final String customerId;
  final String name;
  final String? description;
  final String currency;
  final String? icon;
  final String? color;
  final bool isDefault;
  final DateTime createdAt;

  const Book({
    required this.id,
    required this.customerId,
    required this.name,
    this.description,
    this.currency = 'VND',
    this.icon,
    this.color,
    this.isDefault = false,
    required this.createdAt,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      currency: json['currency'] as String? ?? 'VND',
      icon: json['icon'] as String?,
      color: json['color'] as String?,
      isDefault: json['isDefault'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'name': name,
      'description': description,
      'currency': currency,
      'icon': icon,
      'color': color,
      'isDefault': isDefault,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }

  Book copyWith({
    String? id,
    String? customerId,
    String? name,
    String? description,
    String? currency,
    String? icon,
    String? color,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return Book(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      name: name ?? this.name,
      description: description ?? this.description,
      currency: currency ?? this.currency,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        customerId,
        name,
        description,
        currency,
        icon,
        color,
        isDefault,
        createdAt,
      ];
}
