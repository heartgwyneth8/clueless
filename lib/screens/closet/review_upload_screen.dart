import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/clothing_item.dart';
import '../../widgets/plaid_painter.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/glossy_button.dart';
import '../../widgets/smart_image.dart';
import '../../services/image_service.dart';

class ReviewUploadScreen extends StatefulWidget {
  final Function(ClothingItem) onConfirm;
  final String imageUrl;
  final bool isLocalFile;

  const ReviewUploadScreen({
    super.key,
    required this.onConfirm,
    required this.imageUrl,
    this.isLocalFile = false,
  });

  @override
  State<ReviewUploadScreen> createState() => _ReviewUploadScreenState();
}

class _ReviewUploadScreenState extends State<ReviewUploadScreen> {
  int _selectedCat = 0;
  late TextEditingController _nameCtrl;

  final _cats = [
    _Cat(Icons.checkroom, 'Top', ClothingCategory.top),
    _Cat(Icons.vertical_align_bottom, 'Bottom', ClothingCategory.bottom),
    _Cat(Icons.dry_cleaning, 'Dress', ClothingCategory.dress),
    _Cat(Icons.ice_skating, 'Shoes', ClothingCategory.shoes),
    _Cat(Icons.watch, 'Accessories', ClothingCategory.accessories),
    _Cat(Icons.layers, 'Outerwear', ClothingCategory.outerwear),
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: 'New Item');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close, color: AppTheme.primary),
        ),
        title: Text(
          'Review Upload',
          style: AppTheme.headlineLgMobile.copyWith(color: AppTheme.primary),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.gutter),
        child: Column(
          children: [
            // Card
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: PlaidBackground(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // AI badge
                      Align(
                        alignment: Alignment.topRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryContainer,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.auto_awesome,
                                size: 14,
                                color: AppTheme.onPrimaryContainer,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'AI IDENTIFIED',
                                style: AppTheme.labelCaps.copyWith(
                                  color: AppTheme.onPrimaryContainer,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Image preview
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: SmartImage(
                            imageUrl: widget.imageUrl,
                            isLocal: widget.isLocalFile,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Name input
                      TextField(
                        controller: _nameCtrl,
                        style: AppTheme.headlineLgMobile.copyWith(
                          color: AppTheme.onSurface,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Item Name',
                          hintStyle: AppTheme.headlineLgMobile.copyWith(
                            color: AppTheme.onSurfaceVariant
                                .withOpacity(0.5),
                          ),
                        ),
                      ),

                      // Timestamp + delete
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule,
                            size: 14,
                            color: AppTheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Just uploaded',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              color: AppTheme.onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.delete,
                              color: AppTheme.error,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Category
                      Text(
                        'EDIT CATEGORY',
                        style: AppTheme.labelCaps.copyWith(
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(
                          _cats.length,
                              (i) => CategoryChip(
                            icon: _cats[i].icon,
                            label: _cats[i].label,
                            isActive: _selectedCat == i,
                            onTap: () =>
                                setState(() => _selectedCat = i),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            GlossyButton(
              label: 'CONFIRM TO CLOSET',
              icon: Icons.check_circle,
              onPressed: () async {
                String finalImagePath = widget.imageUrl;

                // Copy camera/gallery photos to permanent storage
                if (widget.isLocalFile) {
                  finalImagePath = await ImageService.saveImagePermanently(widget.imageUrl);
                }

                widget.onConfirm(
                  ClothingItem(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: _nameCtrl.text.trim().isEmpty
                        ? 'New Item'
                        : _nameCtrl.text.trim(),
                    imageUrl: finalImagePath,
                    category: _cats[_selectedCat].category,
                    isAIIdentified: true,
                    isLocalFile: widget.isLocalFile,
                  ),
                );
              },
            ),

            // Cancel button
            GlossyButton(
              label: 'CANCEL',
              onPressed: () => Navigator.pop(context),
              isOutlined: true,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _Cat {
  final IconData icon;
  final String label;
  final ClothingCategory category;
  _Cat(this.icon, this.label, this.category);
}