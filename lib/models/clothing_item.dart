enum ClothingCategory {
  top,
  bottom,
  dress,
  shoes,
  accessories,
  outerwear,
}

extension ClothingCategoryExtension on ClothingCategory {
  String get label {
    switch (this) {
      case ClothingCategory.top:
        return 'Top';
      case ClothingCategory.bottom:
        return 'Bottom';
      case ClothingCategory.dress:
        return 'Dress';
      case ClothingCategory.shoes:
        return 'Shoes';
      case ClothingCategory.accessories:
        return 'Accessories';
      case ClothingCategory.outerwear:
        return 'Outerwear';
    }
  }

  String get pluralLabel {
    switch (this) {
      case ClothingCategory.top:
        return 'Tops';
      case ClothingCategory.bottom:
        return 'Bottoms';
      case ClothingCategory.dress:
        return 'Dresses';
      case ClothingCategory.shoes:
        return 'Shoes';
      case ClothingCategory.accessories:
        return 'Accessories';
      case ClothingCategory.outerwear:
        return 'Outerwear';
    }
  }
}

class ClothingItem {
  final String id;
  final String name;
  final String imageUrl;
  final ClothingCategory category;
  final DateTime uploadedAt;
  final bool isAIIdentified;
  final String? color;
  final bool isLocalFile;

  ClothingItem({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.category,
    DateTime? uploadedAt,
    this.isAIIdentified = false,
    this.color,
    this.isLocalFile = false,
  }) : uploadedAt = uploadedAt ?? DateTime.now();

  ClothingItem copyWith({
    String? id,
    String? name,
    String? imageUrl,
    ClothingCategory? category,
    bool? isAIIdentified,
    String? color,
    bool? isLocalFile,
  }) {
    return ClothingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      isAIIdentified: isAIIdentified ?? this.isAIIdentified,
      color: color ?? this.color,
      isLocalFile: isLocalFile ?? this.isLocalFile,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
      'category': category.index,
      'uploadedAt': uploadedAt.toIso8601String(),
      'isAIIdentified': isAIIdentified,
      'color': color,
      'isLocalFile': isLocalFile,
    };
  }

  factory ClothingItem.fromJson(Map<String, dynamic> json) {
    return ClothingItem(
      id: json['id'] as String,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String,
      category: ClothingCategory.values[json['category'] as int],
      uploadedAt: DateTime.parse(json['uploadedAt'] as String),
      isAIIdentified: json['isAIIdentified'] as bool? ?? false,
      color: json['color'] as String?,
      isLocalFile: json['isLocalFile'] as bool? ?? false,
    );
  }
}