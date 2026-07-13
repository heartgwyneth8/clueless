import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/clothing_item.dart';
import '../../models/outfit.dart';
import '../../widgets/smart_image.dart';
import '../../widgets/section_header.dart';
import '../../widgets/smart_image.dart';

class MatchScreen extends StatefulWidget {
  final List<ClothingItem> closetItems;
  final Function(Outfit) onOutfitGenerated;
  final Function(String) onToggleLove;

  const MatchScreen({
    super.key,
    required this.closetItems,
    required this.onOutfitGenerated,
    required this.onToggleLove,
  });

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen>
    with SingleTickerProviderStateMixin {
  int _selectedVibe = 0;
  bool _isGenerating = false;
  Outfit? _generatedOutfit;
  late AnimationController _sparkleController;

  final List<String> _vibes = ['Casual', 'Date Night', 'Work', 'Party'];
  final List<String> _outfitNames = [
    'Beverly Hills Brunch',
    'Totally Clueless Chic',
    'Mall Crawler Moment',
    'As If! Evening',
    'Rodeo Drive Ready',
  ];
  final List<String> _aiComments = [
    '"Ugh, as if anyone could look better!"',
    '"It\'s a total Monet — gorgeous from every angle."',
    '"You\'re a full-on Betty in this."',
    '"Way existential. Way cool."',
  ];

  @override
  void initState() {
    super.initState();
    _sparkleController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _sparkleController.dispose();
    super.dispose();
  }

  void _generateOutfit() async {
    if (widget.closetItems.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Add at least 2 items to generate outfits!'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.error,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    setState(() => _isGenerating = true);
    await Future.delayed(const Duration(seconds: 2));

    final random = Random();
    final shuffled = List<ClothingItem>.from(widget.closetItems)..shuffle();
    final count = min(shuffled.length, random.nextInt(3) + 2);

    final outfit = Outfit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _outfitNames[random.nextInt(_outfitNames.length)],
      items: shuffled.take(count).toList(),
      occasion: _vibes[_selectedVibe],
      aiComment: _aiComments[random.nextInt(_aiComments.length)],
    );

    setState(() {
      _generatedOutfit = outfit;
      _isGenerating = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            floating: true,
            backgroundColor: AppTheme.surface.withOpacity(0.95),
            elevation: 0,
            toolbarHeight: 64,
            automaticallyImplyLeading: false,
            title: Text(
              "My Closet",
              style: AppTheme.headlineLgMobile.copyWith(
                color: AppTheme.primary,
              ),
            ),
            centerTitle: true,
          ),
          SliverToBoxAdapter(child: _buildVibeSelector()),
          SliverToBoxAdapter(child: _buildGeneratorCard()),
          if (_generatedOutfit != null)
            SliverToBoxAdapter(child: _buildGeneratedOutfitVertical()),
          SliverToBoxAdapter(child: _buildWardrobePreview()),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildVibeSelector() {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.gutter),
      child: Column(
        children: [
          Text(
            'SELECT YOUR VIBE',
            style: AppTheme.labelCaps.copyWith(
              color: AppTheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: List.generate(_vibes.length, (index) {
              final isActive = _selectedVibe == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedVibe = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppTheme.primaryContainer
                        : AppTheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: isActive
                          ? AppTheme.onBackground
                          : AppTheme.outlineVariant.withOpacity(0.5),
                      width: isActive ? 2 : 1,
                    ),
                  ),
                  child: Text(
                    _vibes[index],
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight:
                      isActive ? FontWeight.w700 : FontWeight.w400,
                      color: isActive
                          ? AppTheme.onPrimaryFixed
                          : AppTheme.onSecondaryContainer,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildGeneratorCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.gutter),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            // Generate Button
            GestureDetector(
              onTap: _isGenerating ? null : _generateOutfit,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: _isGenerating
                    ? const Center(
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Colors.white,
                    ),
                  ),
                )
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Generate Outfit',
                      style: AppTheme.headlineLgMobile.copyWith(
                        color: Colors.white,
                        fontSize: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Text(
              '"It\'s more like a style upgrade."',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: AppTheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── VERTICAL OUTFIT DISPLAY ──
  Widget _buildGeneratedOutfitVertical() {
    final outfit = _generatedOutfit!;
    return Padding(
      padding: const EdgeInsets.all(AppTheme.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          SectionHeader(title: outfit.name),

          // AI Comment
          if (outfit.aiComment != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(16),
                border: const Border(
                  left: BorderSide(color: AppTheme.primary, width: 4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    size: 18,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      outfit.aiComment!,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: AppTheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),

          // ── VERTICAL OUTFIT ITEMS ──
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                // Outfit label
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    color: AppTheme.primaryContainer,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome,
                        size: 16,
                        color: AppTheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'YOUR ${outfit.occasion.toUpperCase()} OUTFIT',
                        style: AppTheme.labelCaps.copyWith(
                          color: AppTheme.onPrimaryContainer,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${outfit.itemCount} PIECES',
                        style: AppTheme.labelCaps.copyWith(
                          color: AppTheme.onPrimaryContainer,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),

                // Vertical item list
                for (int i = 0; i < outfit.items.length; i++)
                  _buildVerticalOutfitItem(outfit.items[i], i,
                      isLast: i == outfit.items.length - 1),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    widget.onOutfitGenerated(
                      outfit.copyWith(isLoved: true),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(
                              Icons.favorite,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text('Saved "${outfit.name}" to Loves!'),
                          ],
                        ),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: AppTheme.secondary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                    setState(() => _generatedOutfit = null);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.secondary.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.favorite,
                          color: AppTheme.secondary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'LOVE IT',
                          style: AppTheme.buttonText.copyWith(
                            color: AppTheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: _generateOutfit,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.outlineVariant.withOpacity(0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.refresh,
                          color: AppTheme.onSurfaceVariant,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'TRY AGAIN',
                          style: AppTheme.buttonText.copyWith(
                            color: AppTheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalOutfitItem(
      ClothingItem item,
      int index, {
        bool isLast = false,
      }) {
    final categoryLabels = ['👆', '👇', '👗', '👟', '💎', '🧥'];
    final emoji = index < categoryLabels.length
        ? categoryLabels[item.category.index]
        : '👕';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
          bottom: BorderSide(
            color: AppTheme.outlineVariant.withOpacity(0.2),
            width: 1,
          ),
        ),
        borderRadius: isLast
            ? const BorderRadius.vertical(bottom: Radius.circular(20))
            : null,
      ),
      child: Row(
        children: [
          // Number indicator
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 72,
              height: 72,
              child: SmartImage(
                imageUrl: o.items[i].imageUrl,
                isLocal: o.items[i].isLocalFile,
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryFixed,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.category.label.toUpperCase(),
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.onPrimaryFixed,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                if (item.color != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.color!,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppTheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Connector line visual
          if (!isLast)
            Icon(
              Icons.arrow_downward,
              size: 16,
              color: AppTheme.outlineVariant.withOpacity(0.5),
            ),
        ],
      ),
    );
  }

  Widget _buildWardrobePreview() {
    if (widget.closetItems.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(AppTheme.gutter),
      child: Column(
        children: [
          SectionHeader(
            title: 'Your Wardrobe',
            actionLabel: '${widget.closetItems.length} items',
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: widget.closetItems.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                return SizedBox(
                  width: 140,
                  child: _buildMiniCard(widget.closetItems[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniCard(ClothingItem item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(14),
              ),
              child: SizedBox(
                width: double.infinity,
                child: SmartImage(
                  imageUrl: item.imageUrl,
                  isLocal: item.isLocalImage,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.category.label,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 10,
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}