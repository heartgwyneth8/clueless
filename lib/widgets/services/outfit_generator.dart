import 'dart:math';
import '../models/clothing_item.dart';
import '../models/outfit.dart';

class OutfitGenerator {
  static final Random _random = Random();

  static final List<String> _casualNames = [
    'Weekend Vibes',
    'Casual Cool',
    'Mall Crawler',
    'Coffee Date',
    'Laid Back Look',
  ];

  static final List<String> _dateNightNames = [
    'Date Night Chic',
    'Rodeo Drive Ready',
    'Romantic Evening',
    'Candlelit Charm',
    'Dinner Date Diva',
  ];

  static final List<String> _workNames = [
    'Boss Babe',
    'Boardroom Ready',
    'Professional Polish',
    'Power Player',
    'Office Elegance',
  ];

  static final List<String> _partyNames = [
    'Party Perfect',
    'As If! Evening',
    'Beverly Hills Bash',
    'Night Out Ready',
    'Glam Squad',
  ];

  static final List<String> _comments = [
    '"As if anyone could look better!"',
    '"Total Monet — gorgeous from every angle."',
    '"You\'re a full-on Betty in this."',
    '"Way existential. Way cool."',
    '"This look is so classic, it\'s Clueless!"',
    '"Ugh, this is totally happening."',
  ];

  /// Generate an outfit intelligently by picking one item per required category
  static Outfit? generate({
    required List<ClothingItem> closetItems,
    required String occasion,
  }) {
    if (closetItems.isEmpty) return null;

    // Group items by category
    final Map<ClothingCategory, List<ClothingItem>> itemsByCategory = {};
    for (final item in closetItems) {
      itemsByCategory.putIfAbsent(item.category, () => []).add(item);
    }

    final List<ClothingItem> outfitItems = [];

    // Priority 1: Try dress first (dress = complete outfit)
    final hasDress = itemsByCategory.containsKey(ClothingCategory.dress);
    final hasTop = itemsByCategory.containsKey(ClothingCategory.top);
    final hasBottom = itemsByCategory.containsKey(ClothingCategory.bottom);

    // 50% chance to use dress if available, otherwise use top+bottom
    if (hasDress && (_random.nextBool() || (!hasTop && !hasBottom))) {
      outfitItems.add(_pickRandom(itemsByCategory[ClothingCategory.dress]!));
    } else {
      // Add top
      if (hasTop) {
        outfitItems.add(_pickRandom(itemsByCategory[ClothingCategory.top]!));
      }
      // Add bottom
      if (hasBottom) {
        outfitItems
            .add(_pickRandom(itemsByCategory[ClothingCategory.bottom]!));
      }
    }

    // Add shoes if available
    if (itemsByCategory.containsKey(ClothingCategory.shoes)) {
      outfitItems.add(_pickRandom(itemsByCategory[ClothingCategory.shoes]!));
    }

    // Add outerwear based on occasion (Work/Date Night more likely)
    if (itemsByCategory.containsKey(ClothingCategory.outerwear)) {
      if (occasion == 'Work' ||
          occasion == 'Date Night' ||
          _random.nextInt(3) == 0) {
        outfitItems
            .add(_pickRandom(itemsByCategory[ClothingCategory.outerwear]!));
      }
    }

    // Add accessories (60% chance)
    if (itemsByCategory.containsKey(ClothingCategory.accessories) &&
        _random.nextInt(10) < 6) {
      outfitItems.add(
        _pickRandom(itemsByCategory[ClothingCategory.accessories]!),
      );
    }

    if (outfitItems.isEmpty) return null;

    // Sort outfit for consistent visual order:
    // 1. Outerwear (top layer)
    // 2. Dress OR (Top → Bottom)
    // 3. Shoes
    // 4. Accessories
    outfitItems.sort((a, b) {
      return _categoryOrder(a.category).compareTo(_categoryOrder(b.category));
    });

    return Outfit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _pickOutfitName(occasion),
      items: outfitItems,
      occasion: occasion,
      aiComment: _pickRandom(_comments),
    );
  }

  static T _pickRandom<T>(List<T> list) {
    return list[_random.nextInt(list.length)];
  }

  static String _pickOutfitName(String occasion) {
    switch (occasion) {
      case 'Casual':
        return _pickRandom(_casualNames);
      case 'Date Night':
        return _pickRandom(_dateNightNames);
      case 'Work':
        return _pickRandom(_workNames);
      case 'Party':
        return _pickRandom(_partyNames);
      default:
        return _pickRandom(_casualNames);
    }
  }

  static int _categoryOrder(ClothingCategory cat) {
    switch (cat) {
      case ClothingCategory.outerwear:
        return 0;
      case ClothingCategory.top:
        return 1;
      case ClothingCategory.dress:
        return 1;
      case ClothingCategory.bottom:
        return 2;
      case ClothingCategory.shoes:
        return 3;
      case ClothingCategory.accessories:
        return 4;
    }
  }
}