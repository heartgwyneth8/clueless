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
    DateTime? generatedAt,
    bool? isLoved,
    String? aiComment,
  }) {
    return Outfit(
      id: id ?? this.id,
      name: name ?? this.name,
      items: items ?? this.items,
      occasion: occasion ?? this.occasion,
      generatedAt: generatedAt ?? this.generatedAt,
      isLoved: isLoved ?? this.isLoved,
      aiComment: aiComment ?? this.aiComment,
    );
  }

  String get thumbnailUrl =>
      items.isNotEmpty ? items.first.imageUrl : '';

  int get itemCount => items.length;
}