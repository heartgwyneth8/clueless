import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme/app_theme.dart';
import '../../models/clothing_item.dart';
import 'review_upload_screen.dart';

class UploadScreen extends StatefulWidget {
  final Function(ClothingItem) onConfirm;

  const UploadScreen({super.key, required this.onConfirm});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  String? _errorMessage;

  // Sample images fallback when camera/gallery not available
  static const List<String> _fallbackImages = [
    'https://lh3.googleusercontent.com/aida-public/AB6AXuBxD4zZeGLNvv4R_i0SeWIrrNTtETs6hRfFma-IcEKGsdNxsIP6DJO9KBkYBm4xu8hlj-1K9WrPGY7OE_bN7RhWm5oqjfGAz9D8hZNqGrYqy63EagIS1dYXPhwUSH19l0Q7v9mYMBfc_zbVtZNXtt87jryBzuYYdft9ial8JKr_kU7lDkv1xa1FXqLDVFcCx1fa792O2lGTtB8UEmCOc3Tn9NYYqOXuHDcDXbOCkCwSzgcGCiTVkoxy',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuAKdxzAmBmGoP5P9jv1omeQTCdHshUHmZ1vvnZ3CINyURsKkwKn1GnS-YOHTfOyToB3T1f2jIjllZNEnkcJrRFiElCOLP2LM9aYEipN5jjHbPpDoQI5p7afLCWXT9ruWcM0sUOjUJJLddetu8FrS-oAgh_0g5V2zLxaPLxESwMGJWg7aSGk2oBUNYV4ZsAtQswFSUxwsIbvucFuahDn2zqYJtjTkYKQWdfoNtc4ek9hvuPB7SZmG5z-',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuBXbtonMk93Y3XVGspFIsimrQ-vUu7FLb0zgfRv94L6W2YZs6ESC9MW60f1SrSk5oS2JtSWFEDR39AbZZz1tOns4lacSD372D3NzmoMw_D5mMJ98GhYNrRRCypQ6tcxlAuzT4TUJUzzFKDu7NwI4f2obZJAQOr9oFjrjjA3eW6PEqT3IcL9QQW5Do-61V499HLIFc3L_r3YblpM__JkjGy0Cqvp26U1zvBARpHjxKeuf3RkEqVACnd5',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuD8QxJoVA5y-tJ_SRxpDgGoSVgHUfRJyK8VP89AkoDRxUS177ZZOr1fntxnDljfcaML5zxNgJ9jCUQ7ffrkrLJmhb8AkZkLWJHgbFU4AA6R_VLVIHB-4XVjdSZTkZ87JrOK8ldxCqFdOuU2uvGn-14FBrE_axbJI3Pp5UejmO31PxALk8FnbqaDr82XFZKn84VzBPmV5d-6rxFdhy9LuV7vX835a6bKtBZjY9X2RpXr2yBU5kGjIzLD',
    'https://lh3.googleusercontent.com/aida-public/AB6AXuBhJW83ORTLS5blnzCZt8aBAc3vLqP3FOxwOSCRP_trYmhWnwoUEtLSyiaxMu41W4w6HmZ1_GFhowbYHHpIS0fzq5ixDPF-WODLdyB0F6ryAAh8zAfSX-PqQndko0EkOnAAdPDg2gsS36YNzXVNUHO-RbRL1Cmamp-wu7EGChBrWxDHVX4sQ-k_xI5rm7w5zTpmB8JrPdUUXIyi1ofPivvuCj6PFiJBwtUTLRMZV2NzGsa6vrAcUO8p',
  ];

  Future<void> _takePhoto() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (!mounted) return;

      if (photo != null) {
        _goToReview(photo.path, true);
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      debugPrint('Camera error: $e');

      // Show dialog asking if they want to use gallery or sample instead
      _showCameraErrorDialog(e.toString());
    }
  }

  Future<void> _pickFromGallery() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (!mounted) return;

      if (image != null) {
        _goToReview(image.path, true);
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      debugPrint('Gallery error: $e');

      // Show fallback picker
      _showGalleryErrorDialog(e.toString());
    }
  }

  void _showCameraErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(
              Icons.camera_alt,
              color: AppTheme.primary.withOpacity(0.7),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Camera Unavailable',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'The camera could not be opened. This can happen on emulators or if camera permission was denied.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: AppTheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Would you like to try another option?',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: AppTheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'CANCEL',
              style: AppTheme.buttonText.copyWith(
                color: AppTheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _pickFromGallery();
            },
            child: Text(
              'USE GALLERY',
              style: AppTheme.buttonText.copyWith(
                color: AppTheme.primary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _showSamplePicker();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryContainer,
              foregroundColor: AppTheme.onPrimaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('USE SAMPLE'),
          ),
        ],
      ),
    );
  }

  void _showGalleryErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Gallery Unavailable'),
        content: Text(
          'Could not open the gallery. You can use a sample image instead.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: AppTheme.onSurfaceVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _showSamplePicker();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryContainer,
              foregroundColor: AppTheme.onPrimaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('USE SAMPLE'),
          ),
        ],
      ),
    );
  }

  void _showSamplePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.55,
        decoration: const BoxDecoration(
          color: AppTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(28),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  const Icon(
                    Icons.photo_library,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Sample Images',
                    style: AppTheme.headlineLgMobile.copyWith(
                      color: AppTheme.onSurface,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Select a sample clothing image to try the app',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppTheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _fallbackImages.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      _goToReview(_fallbackImages[index], false);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                          AppTheme.outlineVariant.withOpacity(0.3),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Image.network(
                          _fallbackImages[index],
                          fit: BoxFit.cover,
                          loadingBuilder:
                              (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              color: AppTheme.surfaceContainer,
                              child: const Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ),
                            );
                          },
                          errorBuilder: (_, __, ___) => Container(
                            color: AppTheme.surfaceContainer,
                            child: const Icon(
                              Icons.broken_image,
                              color: AppTheme.outline,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _goToReview(String path, bool isLocal) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ReviewUploadScreen(
          onConfirm: widget.onConfirm,
          imageUrl: path,
          isLocalFile: isLocal,  // ← MUST PASS THIS
        ),
      ),
    );
  }

  void _showSnackError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.error,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        action: SnackBarAction(
          label: 'USE SAMPLE',
          textColor: Colors.white,
          onPressed: _showSamplePicker,
        ),
      ),
    );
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
          'Upload Item',
          style: AppTheme.headlineLgMobile.copyWith(
            color: AppTheme.primary,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              color: AppTheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Opening...',
              style: AppTheme.bodyMd.copyWith(
                color: AppTheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.gutter),
        child: Column(
          children: [
            const SizedBox(height: 16),
            _buildHeader(),
            const SizedBox(height: 32),
            _buildCameraButton(),
            const SizedBox(height: 24),
            _buildOptionsList(),
            const SizedBox(height: 32),
            _buildPhotoTips(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          'Add to Your Closet',
          style: AppTheme.headlineLg.copyWith(color: AppTheme.primary),
        ),
        const SizedBox(height: 8),
        Text(
          '"Snap it, tag it, slay it."',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontStyle: FontStyle.italic,
            color: AppTheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildCameraButton() {
    return GestureDetector(
      onTap: _takePhoto,
      child: Container(
        height: 280,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppTheme.primary.withOpacity(0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppTheme.primaryContainer.withOpacity(0.5),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.primaryContainer,
                  width: 3,
                ),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 40,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Take a Photo',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Use your camera to snap your clothing item',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: AppTheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: AppTheme.primaryContainer,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.camera_alt,
                    size: 16,
                    color: AppTheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'OPEN CAMERA',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: AppTheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'OTHER OPTIONS',
          style: AppTheme.labelCaps.copyWith(
            color: AppTheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),

        // Gallery
        _UploadOption(
          icon: Icons.photo_library_rounded,
          title: 'Choose from Gallery',
          subtitle: 'Select a photo from your phone',
          onTap: _pickFromGallery,
        ),
        const SizedBox(height: 10),

        // Sample images
        _UploadOption(
          icon: Icons.collections_rounded,
          title: 'Use Sample Images',
          subtitle: 'Try the app with pre-loaded clothing photos',
          onTap: _showSamplePicker,
        ),
      ],
    );
  }

  Widget _buildPhotoTips() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.outlineVariant.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryContainer.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.tips_and_updates_outlined,
                  color: AppTheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'PHOTO TIPS',
                style: AppTheme.labelCaps.copyWith(
                  color: AppTheme.primary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTip(
            Icons.wb_sunny_outlined,
            'Use good lighting — natural light works best',
          ),
          const SizedBox(height: 10),
          _buildTip(
            Icons.crop_free,
            'Lay flat or hang the item for a clear shot',
          ),
          const SizedBox(height: 10),
          _buildTip(
            Icons.palette_outlined,
            'Use a plain background for better AI detection',
          ),
          const SizedBox(height: 10),
          _buildTip(
            Icons.center_focus_strong_outlined,
            'Make sure the whole garment is in frame',
          ),
          const SizedBox(height: 10),
          _buildTip(
            Icons.straighten,
            'One item per photo for best results',
          ),
        ],
      ),
    );
  }

  Widget _buildTip(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: AppTheme.primary.withOpacity(0.7),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppTheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _UploadOption extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _UploadOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  State<_UploadOption> createState() => _UploadOptionState();
}

class _UploadOptionState extends State<_UploadOption> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.outlineVariant.withOpacity(0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  widget.icon,
                  color: AppTheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: AppTheme.onSurfaceVariant.withOpacity(0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}