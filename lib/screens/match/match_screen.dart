import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/clothing_item.dart';
import '../../models/outfit.dart';
import '../../services/outfit_generator.dart';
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

class _MatchScreenState extends State<MatchScreen> {
  int _vibe = 0;
  bool _isGenerating = false;
  Outfit? _generated;

  final _vibes = ['Casual', 'Date Night', 'Work', 'Party'];

  void _generate() async {
    // Need at least top + bottom OR a dress
    final hasDress = widget.closetItems
        .any((i) => i.category == ClothingCategory.dress);
    final hasTop =
    widget.closetItems.any((i) => i.category == ClothingCategory.top);
    final hasBottom = widget.closetItems
        .any((i) => i.category == ClothingCategory.bottom);

    if (!hasDress && !(hasTop && hasBottom)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Add at least a top + bottom, or a dress to generate outfits!',
          ),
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

    final outfit = OutfitGenerator.generate(
      closetItems: widget.closetItems,
      occasion: _vibes[_vibe],
    );

    setState(() {
      _generated = outfit;
      _isGenerating = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            backgroundColor: AppTheme.surface,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: Text(
              "Virtual Stylist",
              style: AppTheme.headlineLgMobile.copyWith(
                color: AppTheme.primary,
              ),
            ),
            centerTitle: true,
          ),

          // Vibe selector
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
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
                    children: List.generate(_vibes.length, (i) {
                      final active = _vibe == i;
                      return GestureDetector(
                        onTap: () => setState(() => _vibe = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? AppTheme.primaryContainer
                                : AppTheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: active
                                  ? AppTheme.onBackground
                                  : AppTheme.outlineVariant
                                  .withOpacity(0.5),
                              width: active ? 2 : 1,
                            ),
                          ),
                          child: Text(
                            _vibes[i],
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: active
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: active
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
            ),
          ),

          // Generate button
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: _isGenerating ? null : _generate,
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
            ),
          ),

          if (_generated != null)
            SliverToBoxAdapter(child: _buildGeneratedOutfit()),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildGeneratedOutfit() {
    final outfit = _generated!;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          SectionHeader(title: outfit.name),

          if (outfit.aiComment != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(16),
                border: const Border(
                  left: BorderSide(
                    color: AppTheme.primary,
                    width: 4,
                  ),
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
                  child: Text(
                    '${outfit.occasion.toUpperCase()} • ${outfit.itemCount} PIECES',
                    style: AppTheme.labelCaps.copyWith(
                      color: AppTheme.onPrimaryContainer,
                    ),
                  ),
                ),
                for (int i = 0; i < outfit.items.length; i++)
                  _buildOutfitItem(
                    outfit.items[i],
                    i,
                    outfit.items.length,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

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
                        content: Text('Saved "${outfit.name}"!'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: AppTheme.secondary,
                      ),
                    );
                    setState(() => _generated = null);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(14),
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
                  onTap: _generate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(14),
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

  Widget _buildOutfitItem(ClothingItem item, int index, int total) {
    final isLast = index == total - 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
          bottom: BorderSide(
            color: AppTheme.outlineVariant.withOpacity(0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 72,
              height: 72,
              child: SmartImage(
                imageUrl: item.imageUrl,
                isLocal: item.isLocalFile,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 16),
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
                    ),
                  ),
                ),
              ],
            ),
          ),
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
}