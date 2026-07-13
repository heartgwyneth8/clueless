import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/clothing_item.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';
import '../../widgets/plaid_painter.dart';
import '../../widgets/smart_image.dart';
import 'upload_screen.dart';

class ClosetScreen extends StatefulWidget {
  final List<ClothingItem> items;
  final Function(ClothingItem) onAddItem;
  final Function(String) onRemoveItem;

  const ClosetScreen({
    super.key,
    required this.items,
    required this.onAddItem,
    required this.onRemoveItem,
  });

  @override
  State<ClosetScreen> createState() => _ClosetScreenState();
}

class _ClosetScreenState extends State<ClosetScreen> {
  ClothingCategory? _filter;

  List<ClothingItem> get _filtered {
    if (_filter == null) return widget.items;
    return widget.items.where((i) => i.category == _filter).toList();
  }

  IconData _catIcon(ClothingCategory c) {
    switch (c) {
      case ClothingCategory.top:
        return Icons.checkroom;
      case ClothingCategory.bottom:
        return Icons.vertical_align_bottom;
      case ClothingCategory.dress:
        return Icons.dry_cleaning;
      case ClothingCategory.shoes:
        return Icons.ice_skating;
      case ClothingCategory.accessories:
        return Icons.watch;
      case ClothingCategory.outerwear:
        return Icons.layers;
    }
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
              "My Closet",
              style: AppTheme.headlineLgMobile
                  .copyWith(color: AppTheme.primary),
            ),
            centerTitle: true,
          ),

          // Stats
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: PlaidBackground(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _stat('${widget.items.length}', 'Items'),
                      Container(width: 1, height: 40, color: Colors.black26),
                      _stat(
                        '${widget.items.where((i) => i.isAIIdentified).length}',
                        'AI Tagged',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Filter
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        CategoryChip(
                          icon: Icons.all_inclusive,
                          label: 'All',
                          isActive: _filter == null,
                          onTap: () => setState(() => _filter = null),
                        ),
                        const SizedBox(width: 8),
                        ...ClothingCategory.values.map(
                              (c) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: CategoryChip(
                              icon: _catIcon(c),
                              label: c.label,
                              isActive: _filter == c,
                              onTap: () => setState(() => _filter = c),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SectionHeader(
                    title: _filter?.pluralLabel ?? 'All Items',
                    actionLabel: '${_filtered.length} items',
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          // Grid
          if (_filtered.isEmpty)
            SliverFillRemaining(
              child: EmptyState(
                icon: Icons.checkroom,
                title: 'Empty',
                subtitle: 'Upload clothes to get started!',
                buttonLabel: 'Upload',
                onButtonTap: _upload,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.7,
                ),
                delegate: SliverChildBuilderDelegate(
                      (context, i) {
                    final item = _filtered[i];
                    return GestureDetector(
                      onTap: () => _showDetail(item),
                      onLongPress: () => _confirmDelete(item),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: SmartImage(
                                      imageUrl: item.imageUrl,
                                      isLocal: item.isLocalFile,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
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
                              const SizedBox(height: 4),
                              Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: _filtered.length,
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _upload,
        backgroundColor: AppTheme.primaryContainer,
        foregroundColor: AppTheme.onPrimaryContainer,
        icon: const Icon(Icons.add_a_photo),
        label: Text(
          'UPLOAD',
          style: GoogleFonts.spaceGrotesk(
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  Widget _stat(String val, String label) {
    return Column(
      children: [
        Text(
          val,
          style: GoogleFonts.bodoniModa(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppTheme.onPrimaryFixed,
          ),
        ),
        Text(
          label.toUpperCase(),
          style: GoogleFonts.spaceGrotesk(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: AppTheme.onPrimaryFixed.withOpacity(0.8),
          ),
        ),
      ],
    );
  }

  void _upload() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UploadScreen(
          onConfirm: (item) {
            widget.onAddItem(item);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  void _showDetail(ClothingItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (_, sc) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: ListView(
            controller: sc,
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: SmartImage(
                    imageUrl: item.imageUrl,
                    isLocal: item.isLocalFile,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                item.name,
                style: AppTheme.headlineLgMobile
                    .copyWith(color: AppTheme.onSurface),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryFixed,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.category.label.toUpperCase(),
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.onPrimaryFixed,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () {
                  widget.onRemoveItem(item.id);
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('REMOVE'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.error,
                  side: const BorderSide(color: AppTheme.error),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(ClothingItem item) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Remove?'),
        content: Text('Remove "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              widget.onRemoveItem(item.id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('REMOVE'),
          ),
        ],
      ),
    );
  }
}