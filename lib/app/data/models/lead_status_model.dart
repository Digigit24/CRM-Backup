class LeadStatusModel {
  final int id;
  final String name;
  final int orderIndex;
  final String colorHex;
  final bool isWon;
  final bool isLost;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  LeadStatusModel({
    required this.id,
    required this.name,
    required this.orderIndex,
    required this.colorHex,
    required this.isWon,
    required this.isLost,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LeadStatusModel.fromJson(Map<String, dynamic> json) {
    return LeadStatusModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      orderIndex: json['order_index'] as int? ?? 0,
      colorHex: json['color_hex'] as String? ?? '#000000',
      isWon: json['is_won'] as bool? ?? false,
      isLost: json['is_lost'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'order_index': orderIndex,
      'color_hex': colorHex,
      'is_won': isWon,
      'is_lost': isLost,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toInsertJson() {
    final json = <String, dynamic>{
      'name': name,
      'order_index': orderIndex,
      'color_hex': colorHex,
      'is_won': isWon,
      'is_lost': isLost,
      'is_active': isActive,
    };

    return json;
  }

  LeadStatusModel copyWith({
    int? id,
    String? name,
    int? orderIndex,
    String? colorHex,
    bool? isWon,
    bool? isLost,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LeadStatusModel(
      id: id ?? this.id,
      name: name ?? this.name,
      orderIndex: orderIndex ?? this.orderIndex,
      colorHex: colorHex ?? this.colorHex,
      isWon: isWon ?? this.isWon,
      isLost: isLost ?? this.isLost,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'LeadStatusModel(id: $id, name: $name, orderIndex: $orderIndex, colorHex: $colorHex, isWon: $isWon, isLost: $isLost, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LeadStatusModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
