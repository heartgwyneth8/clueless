import 'clothing_item.dart';

class Outfit {
  final String id;
  final String name;
  final List<ClothingItem> items;
  final String occasion;
  final DateTime generatedAt;
  final bool isLoved;
  final String? aiComment;

  Outfit({
    required this.id,
    required this.name,
    required this.items,
    required this.occasion,
    DateTime? generatedAt,
    this.isLoved = false,
    this.aiComment,
  }) : generatedAt = generatedAt ?? DateTime.now();

  Outfit copyWith({
    String? id,
    String? name,
    List<ClothingItem>? items,
    String? occasion,
    bool? isLoved,
    String? aiComment,
  }) {
    return Outfit(
      id: id ?? this.id,
      name: name ?? this.name,
      items: items ?? this.items,
      occasion: occasion ?? this.occasion,
      isLoved: isLoved ?? this.isLoved,
      aiComment: aiComment ?? this.aiComment,
    );
  }

  int get itemCount => items.length;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'items': items.map((i) => i.toJson()).toList(),
      'occasion': occasion,
      'generatedAt': generatedAt.toIso8601String(),
      'isLoved': isLoved,
      'aiComment': aiComment,
    };
  }

  factory Outfit.fromJson(Map<String, dynamic> json) {
    return Outfit(
      id: json['id'] as String,
      name: json['name'] as String,
      items: (json['items'] as List)
          .map((item) =>
          ClothingItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      occasion: json['occasion'] as String,
      generatedAt: DateTime.parse(json['generatedAt'] as String),
      isLoved: json['isLoved'] as bool? ?? false,
      aiComment: json['aiComment'] as String?,
    );
  }
}