import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

enum FilterPreset {
  original,
  autoEnhance,
  grayscale,
  highContrast,
}

class ImageProcessInput {
  final String inputPath;
  final String outputPath;
  final FilterPreset filter;
  final bool autoCrop;
  final String quality; // 'low', 'medium', 'high'

  ImageProcessInput({
    required this.inputPath,
    required this.outputPath,
    required this.filter,
    required this.autoCrop,
    required this.quality,
  });
}

class ImageProcessingService {
  /// Entry point to process image in background isolate
  static Future<String> processImage({
    required String inputPath,
    required String outputPath,
    required FilterPreset filter,
    required bool autoCrop,
    required String quality,
  }) async {
    final input = ImageProcessInput(
      inputPath: inputPath,
      outputPath: outputPath,
      filter: filter,
      autoCrop: autoCrop,
      quality: quality,
    );
    return await compute(_processImageIsolate, input);
  }
}

/// Isolate worker function
String _processImageIsolate(ImageProcessInput input) {
  final file = File(input.inputPath);
  if (!file.existsSync()) {
    throw Exception('Input file does not exist: ${input.inputPath}');
  }

  final bytes = file.readAsBytesSync();
  img.Image? image = img.decodeImage(bytes);
  if (image == null) {
    throw Exception('Failed to decode image from path: ${input.inputPath}');
  }

  // 1. Auto Crop Margins if enabled
  if (input.autoCrop) {
    image = _autoCropMargins(image);
  }

  // 2. Apply Filters
  switch (input.filter) {
    case FilterPreset.autoEnhance:
      image = _enhanceImage(image);
      break;
    case FilterPreset.grayscale:
      image = img.grayscale(image);
      break;
    case FilterPreset.highContrast:
      image = _highContrastImage(image);
      break;
    case FilterPreset.original:
      // Do nothing
      break;
  }

  // 3. Resize based on quality
  image = _resizeImage(image, input.quality);

  // 4. Save processed image as JPEG
  final outBytes = img.encodeJpg(image, quality: 80);
  final outFile = File(input.outputPath);
  outFile.writeAsBytesSync(outBytes);

  return input.outputPath;
}

/// Helper to scale images according to selected quality setting
img.Image _resizeImage(img.Image src, String quality) {
  int maxDim = 1200;
  if (quality == 'low') {
    maxDim = 800;
  } else if (quality == 'high') {
    maxDim = 2048;
  }

  if (src.width > maxDim || src.height > maxDim) {
    if (src.width > src.height) {
      return img.copyResize(src, width: maxDim, interpolation: img.Interpolation.linear);
    } else {
      return img.copyResize(src, height: maxDim, interpolation: img.Interpolation.linear);
    }
  }
  return src;
}

/// Enhances readability by brightening the page background and darkening text/elements
img.Image _enhanceImage(img.Image src) {
  final dst = img.Image.from(src);
  for (final frame in dst.frames) {
    for (final pixel in frame) {
      // Increase contrast and brightness slightly
      // Formula: (pixel - 128) * contrast_multiplier + 128 + brightness_addition
      double r = (pixel.r - 128) * 1.45 + 128 + 25;
      double g = (pixel.g - 128) * 1.45 + 128 + 25;
      double b = (pixel.b - 128) * 1.45 + 128 + 25;

      pixel.r = r.clamp(0, 255);
      pixel.g = g.clamp(0, 255);
      pixel.b = b.clamp(0, 255);
    }
  }
  return dst;
}

/// Converts to grayscale first, then stretches contrast aggressively for document text
img.Image _highContrastImage(img.Image src) {
  final gray = img.grayscale(src);
  for (final frame in gray.frames) {
    for (final pixel in frame) {
      double r = (pixel.r - 128) * 2.2 + 128 - 10;
      pixel.r = r.clamp(0, 255);
      pixel.g = r.clamp(0, 255);
      pixel.b = r.clamp(0, 255);
    }
  }
  return gray;
}

/// Scans downsampled bounding box to crop empty white spaces or dark outer borders
img.Image _autoCropMargins(img.Image src) {
  // Downscale to 200px width for fast scanning (takes < 2ms)
  final small = img.copyResize(src, width: 200, interpolation: img.Interpolation.nearest);
  final int w = small.width;
  final int h = small.height;

  // Calculate average border luminance to detect background type
  double borderLuminance = 0.0;
  int borderPixelsCount = 0;
  for (int x = 0; x < w; x++) {
    borderLuminance += _pixelLuminance(small.getPixel(x, 0));
    borderLuminance += _pixelLuminance(small.getPixel(x, h - 1));
    borderPixelsCount += 2;
  }
  for (int y = 1; y < h - 1; y++) {
    borderLuminance += _pixelLuminance(small.getPixel(0, y));
    borderLuminance += _pixelLuminance(small.getPixel(w - 1, y));
    borderPixelsCount += 2;
  }
  borderLuminance /= borderPixelsCount;

  // If average border is dark, we assume table/background is dark and the document is bright paper.
  // If border is bright, we assume the page itself occupies the full image, and we crop text areas.
  final bool darkBackground = borderLuminance < 0.45;

  int minX = 0;
  int maxX = w - 1;
  int minY = 0;
  int maxY = h - 1;

  // Scan Top
  for (int y = 0; y < h; y++) {
    bool contentFound = false;
    for (int x = 0; x < w; x++) {
      final double lum = _pixelLuminance(small.getPixel(x, y));
      if (darkBackground ? lum > 0.55 : lum < 0.88) {
        contentFound = true;
        break;
      }
    }
    if (contentFound) {
      minY = y;
      break;
    }
  }

  // Scan Bottom
  for (int y = h - 1; y >= 0; y--) {
    bool contentFound = false;
    for (int x = 0; x < w; x++) {
      final double lum = _pixelLuminance(small.getPixel(x, y));
      if (darkBackground ? lum > 0.55 : lum < 0.88) {
        contentFound = true;
        break;
      }
    }
    if (contentFound) {
      maxY = y;
      break;
    }
  }

  // Scan Left
  for (int x = 0; x < w; x++) {
    bool contentFound = false;
    for (int y = 0; y < h; y++) {
      final double lum = _pixelLuminance(small.getPixel(x, y));
      if (darkBackground ? lum > 0.55 : lum < 0.88) {
        contentFound = true;
        break;
      }
    }
    if (contentFound) {
      minX = x;
      break;
    }
  }

  // Scan Right
  for (int x = w - 1; x >= 0; x--) {
    bool contentFound = false;
    for (int y = 0; y < h; y++) {
      final double lum = _pixelLuminance(small.getPixel(x, y));
      if (darkBackground ? lum > 0.55 : lum < 0.88) {
        contentFound = true;
        break;
      }
    }
    if (contentFound) {
      maxX = x;
      break;
    }
  }

  // Apply crop if bounding box is valid and shrinks the image at least 5% (to avoid over-sensitive crops)
  if (maxX <= minX || maxY <= minY || (maxX - minX < w * 0.2) || (maxY - minY < h * 0.2)) {
    return src;
  }

  final double scaleX = src.width / w;
  final double scaleY = src.height / h;

  int cropX = (minX * scaleX).round();
  int cropY = (minY * scaleY).round();
  int cropW = ((maxX - minX + 1) * scaleX).round();
  int cropH = ((maxY - minY + 1) * scaleY).round();

  // Guard clamps
  cropX = cropX.clamp(0, src.width - 1);
  cropY = cropY.clamp(0, src.height - 1);
  cropW = cropW.clamp(1, src.width - cropX);
  cropH = cropH.clamp(1, src.height - cropY);

  return img.copyCrop(src, x: cropX, y: cropY, width: cropW, height: cropH);
}

double _pixelLuminance(img.Pixel pixel) {
  final double r = pixel.r / 255.0;
  final double g = pixel.g / 255.0;
  final double b = pixel.b / 255.0;
  return 0.299 * r + 0.587 * g + 0.114 * b;
}
