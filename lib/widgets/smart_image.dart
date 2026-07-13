import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SmartImage extends StatelessWidget {
  final String imageUrl;
  final bool isLocal;
  final double? width;
  final double? height;
  final BoxFit fit;

  const SmartImage({
    super.key,
    required this.imageUrl,
    this.isLocal = false,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    // Empty URL
    if (imageUrl.isEmpty) {
      return _errorWidget();
    }

    // Network image (starts with http)
    if (!isLocal && imageUrl.startsWith('http')) {
      return Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _loadingWidget();
        },
        errorBuilder: (_, __, ___) => _errorWidget(),
      );
    }

    // Local file
    try {
      final file = File(imageUrl);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => _errorWidget(),
        );
      }
    } catch (e) {
      // fall through
    }
    return _errorWidget();
  }

  Widget _loadingWidget() {
    return Container(
      width: width,
      height: height,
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
  }

  Widget _errorWidget() {
    return Container(
      width: width,
      height: height,
      color: AppTheme.surfaceContainer,
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: AppTheme.outline,
          size: 32,
        ),
      ),
    );
  }
}