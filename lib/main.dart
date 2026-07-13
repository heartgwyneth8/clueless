import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/app_theme.dart';
import 'models/clothing_item.dart';
import 'models/outfit.dart';
import 'services/storage_service.dart';
import 'screens/landing/welcome_screen.dart';
import 'screens/landing/landing_screen.dart';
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
      home: const AppRoot(),
    );
  }
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  bool _isLoading = true;
  bool _hasOnboarded = false;
  bool _showLanding = true; // welcome → landing → main

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    final hasCompleted = await StorageService.hasCompletedOnboarding();
    setState(() {
      _hasOnboarded = hasCompleted;
      _isLoading = false;
    });
  }

  void _finishWelcome() {
    setState(() => _showLanding = false);
  }

  void _finishOnboarding() async {
    await StorageService.markOnboardingComplete();
    setState(() => _hasOnboarded = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppTheme.primaryContainer,
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        ),
      );
    }

    // Already onboarded, go directly to main app
    if (_hasOnboarded) {
      return const MainShell();
    }

    // Show welcome screen first
    if (_showLanding) {
      return WelcomeScreen(onContinue: _finishWelcome);
    }

    // Then show onboarding
    return LandingScreen(onGetStarted: _finishOnboarding);
  }
}

// ═══════════════════════════════════════════════════════════
// MAIN SHELL - The app after onboarding
// ═══════════════════════════════════════════════════════════

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  bool _isLoading = true;

  List<ClothingItem> _closetItems = [];
  List<Outfit> _allOutfits = [];

  List<Outfit> get _lovedOutfits =>
      _allOutfits.where((o) => o.isLoved).toList();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final items = await StorageService.loadClosetItems();
    final outfits = await StorageService.loadOutfits();
    final isFirstRun = await StorageService.isFirstRun();

    setState(() {
      if (isFirstRun && items.isEmpty) {
        _closetItems = _defaultSamples();
        StorageService.saveClosetItems(_closetItems);
        StorageService.markFirstRunDone();
      } else {
        _closetItems = items;
      }
      _allOutfits = outfits;
      _isLoading = false;
    });
  }

  void _addClothingItem(ClothingItem item) {
    setState(() => _closetItems.add(item));
    StorageService.saveClosetItems(_closetItems);
  }

  void _removeClothingItem(String id) {
    setState(() => _closetItems.removeWhere((i) => i.id == id));
    StorageService.saveClosetItems(_closetItems);
  }

  void _addOutfit(Outfit outfit) {
    setState(() => _allOutfits.add(outfit));
    StorageService.saveOutfits(_allOutfits);
  }

  void _toggleOutfitLove(String id) {
    setState(() {
      final index = _allOutfits.indexWhere((o) => o.id == id);
      if (index != -1) {
        _allOutfits[index] = _allOutfits[index].copyWith(
          isLoved: !_allOutfits[index].isLoved,
        );
      }
    });
    StorageService.saveOutfits(_allOutfits);
  }

  void _removeOutfit(String id) {
    setState(() => _allOutfits.removeWhere((o) => o.id == id));
    StorageService.saveOutfits(_allOutfits);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: AppTheme.primary),
              const SizedBox(height: 16),
              Text(
                'Loading your closet...',
                style: AppTheme.bodyMd.copyWith(
                  color: AppTheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          ClosetScreen(
            items: _closetItems,
            onAddItem: _addClothingItem,
            onRemoveItem: _removeClothingItem,
          ),
          MatchScreen(
            closetItems: _closetItems,
            onOutfitGenerated: _addOutfit,
            onToggleLove: _toggleOutfitLove,
          ),
          LovesScreen(
            lovedOutfits: _lovedOutfits,
            onToggleLove: _toggleOutfitLove,
            onRemoveOutfit: _removeOutfit,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        closetCount: _closetItems.length,
        lovesCount: _lovedOutfits.length,
      ),
    );
  }

  List<ClothingItem> _defaultSamples() {
    return [
      ClothingItem(
        id: 's1',
        name: 'Pink Silk Blouse',
        imageUrl:
        'https://images.unsplash.com/photo-1564257577-2d3ee8740514?w=500',
        category: ClothingCategory.top,
        isAIIdentified: true,
        color: 'Pink',
      ),
      ClothingItem(
        id: 's2',
        name: 'White Button-Down',
        imageUrl:
        'https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?w=500',
        category: ClothingCategory.top,
        isAIIdentified: true,
        color: 'White',
      ),
      ClothingItem(
        id: 's3',
        name: 'Plaid Mini Skirt',
        imageUrl:
        'https://images.unsplash.com/photo-1583496661160-fb5886a13d44?w=500',
        category: ClothingCategory.bottom,
        isAIIdentified: true,
        color: 'Yellow Plaid',
      ),
      ClothingItem(
        id: 's4',
        name: 'Black Jeans',
        imageUrl:
        'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?w=500',
        category: ClothingCategory.bottom,
        isAIIdentified: true,
        color: 'Black',
      ),
      ClothingItem(
        id: 's5',
        name: 'Black Heels',
        imageUrl:
        'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=500',
        category: ClothingCategory.shoes,
        color: 'Black',
      ),
      ClothingItem(
        id: 's6',
        name: 'White Sneakers',
        imageUrl:
        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=500',
        category: ClothingCategory.shoes,
        color: 'White',
      ),
      ClothingItem(
        id: 's7',
        name: 'Little Black Dress',
        imageUrl:
        'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=500',
        category: ClothingCategory.dress,
        isAIIdentified: true,
        color: 'Black',
      ),
      ClothingItem(
        id: 's8',
        name: 'Yellow Handbag',
        imageUrl:
        'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=500',
        category: ClothingCategory.accessories,
        color: 'Yellow',
      ),
      ClothingItem(
        id: 's9',
        name: 'Denim Jacket',
        imageUrl:
        'https://images.unsplash.com/photo-1516257984-b1b4d707412e?w=500',
        category: ClothingCategory.outerwear,
        color: 'Blue',
      ),
    ];
  }
}