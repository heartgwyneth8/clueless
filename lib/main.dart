import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/app_theme.dart';
import 'models/clothing_item.dart';
import 'models/outfit.dart';
import 'screens/closet/closet_screen.dart';
import 'screens/match/match_screen.dart';
import 'screens/loves/loves_screen.dart';
import 'widgets/bottom_nav_bar.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const ChersClosetApp());
}

class ChersClosetApp extends StatelessWidget {
  const ChersClosetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Cher's Closet",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // ── Shared App State ──
  final List<ClothingItem> _closetItems = _generateSampleClothes();
  final List<Outfit> _allOutfits = [];

  List<Outfit> get _lovedOutfits =>
      _allOutfits.where((o) => o.isLoved).toList();

  // ── State Mutations ──
  void _addClothingItem(ClothingItem item) {
    setState(() => _closetItems.add(item));
  }

  void _removeClothingItem(String id) {
    setState(() => _closetItems.removeWhere((item) => item.id == id));
  }

  void _addOutfit(Outfit outfit) {
    setState(() => _allOutfits.add(outfit));
  }

  void _toggleOutfitLove(String outfitId) {
    setState(() {
      final index = _allOutfits.indexWhere((o) => o.id == outfitId);
      if (index != -1) {
        _allOutfits[index] = _allOutfits[index].copyWith(
          isLoved: !_allOutfits[index].isLoved,
        );
      }
    });
  }

  void _removeOutfit(String id) {
    setState(() => _allOutfits.removeWhere((o) => o.id == id));
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Tab 0: Closet
          ClosetScreen(
            items: _closetItems,
            onAddItem: _addClothingItem,
            onRemoveItem: _removeClothingItem,
          ),
          // Tab 1: Match (Outfit Generator)
          MatchScreen(
            closetItems: _closetItems,
            onOutfitGenerated: _addOutfit,
            onToggleLove: _toggleOutfitLove,
          ),
          // Tab 2: Loves (Saved Outfits)
          LovesScreen(
            lovedOutfits: _lovedOutfits,
            onToggleLove: _toggleOutfitLove,
            onRemoveOutfit: _removeOutfit,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _switchTab,
        closetCount: _closetItems.length,
        lovesCount: _lovedOutfits.length,
      ),
    );
  }

  // ── Sample Data ──
  static List<ClothingItem> _generateSampleClothes() {
    return [
      ClothingItem(
        id: '1',
        name: 'Pink Silk Blouse',
        imageUrl:
        'https://lh3.googleusercontent.com/aida-public/AB6AXuBxD4zZeGLNvv4R_i0SeWIrrNTtETs6hRfFma-IcEKGsdNxsIP6DJO9KBkYBm4xu8hlj-1K9WrPGY7OE_bN7RhWm5oqjfGAz9D8hZNqGrYqy63EagIS1dYXPhwUSH19l0Q7v9mYMBfc_zbVtZNXtt87jryBzuYYdft9ial8JKr_kU7lDkv1xa1FXqLDVFcCx1fa792O2lGTtB8UEmCOc3Tn9NYYqOXuHDcDXbOCkCwSzgcGCiTVkoxy',
        category: ClothingCategory.top,
        isAIIdentified: true,
        color: 'Pink',
      ),
      ClothingItem(
        id: '2',
        name: 'Pleated Plaid Skirt',
        imageUrl:
        'https://lh3.googleusercontent.com/aida-public/AB6AXuAKdxzAmBmGoP5P9jv1omeQTCdHshUHmZ1vvnZ3CINyURsKkwKn1GnS-YOHTfOyToB3T1f2jIjllZNEnkcJrRFiElCOLP2LM9aYEipN5jjHbPpDoQI5p7afLCWXT9ruWcM0sUOjUJJLddetu8FrS-oAgh_0g5V2zLxaPLxESwMGJWg7aSGk2oBUNYV4ZsAtQswFSUxwsIbvucFuahDn2zqYJtjTkYKQWdfoNtc4ek9hvuPB7SZmG5z-',
        category: ClothingCategory.bottom,
        isAIIdentified: true,
        color: 'Yellow Plaid',
      ),
      ClothingItem(
        id: '3',
        name: 'Silk Button-Down',
        imageUrl:
        'https://lh3.googleusercontent.com/aida-public/AB6AXuBXbtonMk93Y3XVGspFIsimrQ-vUu7FLb0zgfRv94L6W2YZs6ESC9MW60f1SrSk5oS2JtSWFEDR39AbZZz1tOns4lacSD372D3NzmoMw_D5mMJ98GhYNrRRCypQ6tcxlAuzT4TUJUzzFKDu7NwI4f2obZJAQOr9oFjrjjA3eW6PEqT3IcL9QQW5Do-61V499HLIFc3L_r3YblpM__JkjGy0Cqvp26U1zvBARpHjxKeuf3RkEqVACnd5',
        category: ClothingCategory.top,
        color: 'White',
      ),
      ClothingItem(
        id: '4',
        name: 'Patent Platforms',
        imageUrl:
        'https://lh3.googleusercontent.com/aida-public/AB6AXuD8QxJoVA5y-tJ_SRxpDgGoSVgHUfRJyK8VP89AkoDRxUS177ZZOr1fntxnDljfcaML5zxNgJ9jCUQ7ffrkrLJmhb8AkZkLWJHgbFU4AA6R_VLVIHB-4XVjdSZTkZ87JrOK8ldxCqFdOuU2uvGn-14FBrE_axbJI3Pp5UejmO31PxALk8FnbqaDr82XFZKn84VzBPmV5d-6rxFdhy9LuV7vX835a6bKtBZjY9X2RpXr2yBU5kGjIzLD',
        category: ClothingCategory.shoes,
        color: 'Black',
      ),
      ClothingItem(
        id: '5',
        name: 'Petite Satchel',
        imageUrl:
        'https://lh3.googleusercontent.com/aida-public/AB6AXuBhJW83ORTLS5blnzCZt8aBAc3vLqP3FOxwOSCRP_trYmhWnwoUEtLSyiaxMu41W4w6HmZ1_GFhowbYHHpIS0fzq5ixDPF-WODLdyB0F6ryAAh8zAfSX-PqQndko0EkOnAAdPDg2gsS36YNzXVNUHO-RbRL1Cmamp-wu7EGChBrWxDHVX4sQ-k_xI5rm7w5zTpmB8JrPdUUXIyi1ofPivvuCj6PFiJBwtUTLRMZV2NzGsa6vrAcUO8p',
        category: ClothingCategory.accessories,
        color: 'Yellow',
      ),
    ];
  }
}