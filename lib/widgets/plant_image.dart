import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

class PlantImage extends StatelessWidget {
  const PlantImage({
    super.key,
    required this.photoSource,
    required this.jenisTanaman,
    this.width,
    this.height,
    this.borderRadius = 14,
    this.fit = BoxFit.cover,
  });

  final String? photoSource;
  final String jenisTanaman;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;

  static String assetForJenis(String jenis) {
    switch (jenis) {
      case 'Outdoor':
        return 'assets/images/plants/plant_outdoor.jpg';
      case 'Hidroponik':
        return 'assets/images/plants/plant_hidroponik.jpg';
      default:
        return 'assets/images/plants/plant_indoor.jpg';
    }
  }

  static String assetForPresetKey(String key, String fallbackJenis) {
    switch (key.trim().toLowerCase()) {
      case 'preset:indoor':
        return 'assets/images/plants/plant_indoor.jpg';
      case 'preset:outdoor':
        return 'assets/images/plants/plant_outdoor.jpg';
      case 'preset:hidroponik':
        return 'assets/images/plants/plant_hidroponik.jpg';
      default:
        return assetForJenis(fallbackJenis);
    }
  }

  @override
  Widget build(BuildContext context) {
    final src = (photoSource ?? '').trim();

    Widget child;
    if (src.startsWith('data:image/') && src.contains(',')) {
      final bytes = _decodeDataUri(src);
      if (bytes != null) {
        child = Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) => _fallbackAsset(),
        );
      } else {
        child = _fallbackAsset();
      }
    } else if (src.startsWith('http://') || src.startsWith('https://')) {
      child = Image.network(
        src,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, imgChild, progress) {
          if (progress == null) return imgChild;
          return Container(
            width: width,
            height: height,
            color: const Color(0xFFE7F0EA),
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF2F6649),
                ),
              ),
            ),
          );
        },
        errorBuilder: (_, _, _) => _fallbackAsset(),
      );
    } else if (src.startsWith('preset:')) {
      child = Image.asset(
        assetForPresetKey(src, jenisTanaman),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _iconFallback(),
      );
    } else {
      child = _fallbackAsset();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: child,
    );
  }

  Widget _fallbackAsset() {
    return Image.asset(
      assetForJenis(jenisTanaman),
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => _iconFallback(),
    );
  }

  Widget _iconFallback() {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFE7F0EA),
      child: Icon(
        jenisTanaman == 'Hidroponik'
            ? Icons.water_drop_outlined
            : jenisTanaman == 'Outdoor'
                ? Icons.wb_sunny_outlined
                : Icons.local_florist_outlined,
        color: const Color(0xFF2F6649),
        size: 28,
      ),
    );
  }

  Uint8List? _decodeDataUri(String dataUri) {
    try {
      final commaIndex = dataUri.indexOf(',');
      if (commaIndex == -1) return null;
      return base64Decode(dataUri.substring(commaIndex + 1));
    } catch (_) {
      return null;
    }
  }
}
