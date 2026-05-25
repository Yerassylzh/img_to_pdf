import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfGeneratorService {
  /// Compiles list of image file paths into a single PDF document
  static Future<File> generatePdf({
    required List<String> imagePaths,
    required String outputPath,
    required String orientation, // 'auto', 'portrait', 'landscape'
    required String margins, // 'none', 'small', 'normal'
    required bool optimizeForPortals,
  }) async {
    // We will run the PDF creation inside a compute isolate if there are many pages,
    // but a standard Future is extremely fast for standard counts.
    final pdf = pw.Document();

    double marginValue = 0;
    if (margins == 'small') {
      marginValue = 12.0; // 12 points
    } else if (margins == 'normal') {
      marginValue = 28.0; // 28 points
    }

    for (final imagePath in imagePaths) {
      final file = File(imagePath);
      if (!file.existsSync()) continue;

      Uint8List imageBytes = file.readAsBytesSync();

      // If portal optimization is on, we do a quick resize and compression check
      if (optimizeForPortals) {
        final decoded = img.decodeImage(imageBytes);
        if (decoded != null) {
          // Downscale to max 1000px for portal optimization
          img.Image resized = decoded;
          if (decoded.width > 1000 || decoded.height > 1000) {
            if (decoded.width > decoded.height) {
              resized = img.copyResize(decoded, width: 1000, interpolation: img.Interpolation.linear);
            } else {
              resized = img.copyResize(decoded, height: 1000, interpolation: img.Interpolation.linear);
            }
          }
          // Compress heavily (quality: 50) to make it safe for portal uploads
          imageBytes = Uint8List.fromList(img.encodeJpg(resized, quality: 50));
        }
      }

      // Read image dimensions for orientation auto-detection
      int imgWidth = 800;
      int imgHeight = 600;
      try {
        final info = img.decodeImage(imageBytes);
        if (info != null) {
          imgWidth = info.width;
          imgHeight = info.height;
        }
      } catch (_) {}

      // Resolve page format
      final bool isLandscape = (orientation == 'landscape') ||
          (orientation == 'auto' && imgWidth > imgHeight);
      
      // Target A4 dimensions as reference base
      final baseFormat = isLandscape ? PdfPageFormat.a4.landscape : PdfPageFormat.a4;

      // Create a page matching the format and margins
      pdf.addPage(
        pw.Page(
          pageFormat: baseFormat.copyWith(
            marginLeft: marginValue,
            marginRight: marginValue,
            marginTop: marginValue,
            marginBottom: marginValue,
          ),
          build: (pw.Context context) {
            final pdfImage = pw.MemoryImage(imageBytes);
            return pw.Center(
              child: pw.Image(
                pdfImage,
                fit: pw.BoxFit.contain,
              ),
            );
          },
        ),
      );
    }

    final pdfFile = File(outputPath);
    await pdfFile.writeAsBytes(await pdf.save());
    return pdfFile;
  }
}
