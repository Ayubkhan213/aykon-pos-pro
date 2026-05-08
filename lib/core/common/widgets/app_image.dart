import 'dart:io';
import 'package:flutter/material.dart';

class AppImage extends StatelessWidget {
  final String? imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;

  const AppImage({
    super.key,
    this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    if (imagePath == null || imagePath!.isEmpty) {
      return placeholder ?? _buildDefaultPlaceholder();
    }

    if (imagePath!.startsWith('http') || imagePath!.startsWith('https')) {
      // Explicitly skip invalid placeholder URLs that cause codec exceptions
      if (imagePath!.contains('placeholder.com')) {
        return placeholder ?? _buildDefaultPlaceholder();
      }
      
      return Image.network(
        imagePath!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => placeholder ?? _buildDefaultPlaceholder(),
      );
    }

    final file = File(imagePath!);
    if (file.existsSync()) {
      return Image.file(
        file,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => placeholder ?? _buildDefaultPlaceholder(),
      );
    }

    return placeholder ?? _buildDefaultPlaceholder();
  }

  Widget _buildDefaultPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.withOpacity(0.1),
      child: const Icon(Icons.image_outlined, color: Colors.grey),
    );
  }
}
