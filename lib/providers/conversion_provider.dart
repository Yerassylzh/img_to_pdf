import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import '../services/image_processing_service.dart';
import '../services/pdf_generator_service.dart';
import '../services/settings_service.dart';

class ConversionImage {
  final String originalPath;
  String processedPath;
  FilterPreset filter;
  bool autoCrop;

  ConversionImage({
    required this.originalPath,
    required this.processedPath,
    this.filter =
        FilterPreset.autoEnhance, // default to Auto-Enhance as shown in mockups
    this.autoCrop = true, // default Auto-Crop to active
  });
}

class ConversionProvider extends ChangeNotifier {
  final SettingsService _settings = SettingsService();
  final ImagePicker _picker = ImagePicker();

  final List<ConversionImage> _images = [];
  List<ConversionImage> get images => _images;

  int _currentStep = 0; // 0: Upload, 1: Process, 2: Review, 3: Export
  int get currentStep => _currentStep;

  int _activeProcessIndex = 0;
  int get activeProcessIndex => _activeProcessIndex;
  set activeProcessIndex(int index) {
    _activeProcessIndex = index.clamp(
      0,
      _images.isEmpty ? 0 : _images.length - 1,
    );
    notifyListeners();
  }

  bool _isProcessing = false;
  bool get isProcessing => _isProcessing;

  bool _portalOptimization = true;
  bool get portalOptimization => _portalOptimization;

  String? _outputPdfPath;
  String? get outputPdfPath => _outputPdfPath;

  String _pdfName = '';
  String get pdfName => _pdfName;
  set pdfName(String value) {
    _pdfName = value;
    notifyListeners();
  }

  String get saveDirectory => _settings.saveDirectory;
  bool get alwaysAskFolder => _settings.alwaysAskFolder;

  Future<void> setSaveDirectory(String path) async {
    await _settings.setSaveDirectory(path);
    notifyListeners();
  }

  Future<void> setAlwaysAskFolder(bool val) async {
    await _settings.setAlwaysAskFolder(val);
    notifyListeners();
  }

  // Track settings locally for immediate UI updates
  ThemeMode get themeMode => _settings.themeMode;
  String get themeModeStr => _settings.themeModeStr;
  String get imageQuality => _settings.imageQuality;
  String get pageOrientation => _settings.pageOrientation;
  String get pageMargins => _settings.pageMargins;

  // Initialize service settings
  Future<void> init() async {
    await _settings.init();
    _portalOptimization = _settings.portalOptimization;
    notifyListeners();
  }

  // --- Wizard Navigation ---
  void setStep(int step) {
    if (step >= 0 && step <= 3) {
      _currentStep = step;
      notifyListeners();
    }
  }

  void nextStep() {
    if (_currentStep < 3) {
      _currentStep++;
      notifyListeners();
    }
  }

  void prevStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  // --- Image Pick & Manage ---
  Future<void> pickImages() async {
    _isProcessing = true;
    notifyListeners();

    try {
      final List<XFile> pickedFiles = await _picker.pickMultiImage();
      if (pickedFiles.isNotEmpty) {
        final tempDir = await getTemporaryDirectory();

        for (final pickedFile in pickedFiles) {
          final originalPath = pickedFile.path;
          final filename = p.basenameWithoutExtension(originalPath);
          final extension = p.extension(originalPath);

          // Copy original picked file locally for reliable access
          final localOriginal = p.join(
            tempDir.path,
            'orig_${filename}_${DateTime.now().millisecondsSinceEpoch}$extension',
          );
          await File(originalPath).copy(localOriginal);

          final newImage = ConversionImage(
            originalPath: localOriginal,
            processedPath:
                localOriginal, // initially points to original before processing completes
          );

          _images.add(newImage);
          notifyListeners(); // notify to display standard thumbnail fast

          // Run background auto-enhance & auto-crop as defaults
          await _processSingleImage(newImage);
        }
      }
    } catch (e) {
      debugPrint('Error picking images: $e');
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<void> removeImage(int index) async {
    if (index >= 0 && index < _images.length) {
      final img = _images.removeAt(index);
      // Clean up temporary files
      try {
        if (File(img.originalPath).existsSync()) {
          File(img.originalPath).deleteSync();
        }
        if (File(img.processedPath).existsSync() &&
            img.processedPath != img.originalPath) {
          File(img.processedPath).deleteSync();
        }
      } catch (_) {}

      // Adjust active process index
      if (_activeProcessIndex >= _images.length) {
        _activeProcessIndex = _images.isEmpty ? 0 : _images.length - 1;
      }
      notifyListeners();
    }
  }

  void reorderImages(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final item = _images.removeAt(oldIndex);
    _images.insert(newIndex, item);
    notifyListeners();
  }

  // --- Image Filters & Crops ---
  Future<void> updateFilter(int index, FilterPreset filter) async {
    if (index >= 0 && index < _images.length) {
      _images[index].filter = filter;
      _isProcessing = true;
      notifyListeners();

      await _processSingleImage(_images[index]);

      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<void> toggleAutoCrop(int index) async {
    if (index >= 0 && index < _images.length) {
      _images[index].autoCrop = !_images[index].autoCrop;
      _isProcessing = true;
      notifyListeners();

      await _processSingleImage(_images[index]);

      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<void> _processSingleImage(ConversionImage conversionImage) async {
    final tempDir = await getTemporaryDirectory();
    final filename = p.basenameWithoutExtension(conversionImage.originalPath);
    final extension = p.extension(conversionImage.originalPath);

    final newProcessedPath = p.join(
      tempDir.path,
      'proc_${filename}_${DateTime.now().millisecondsSinceEpoch}_f${conversionImage.filter.index}$extension',
    );

    try {
      await ImageProcessingService.processImage(
        inputPath: conversionImage.originalPath,
        outputPath: newProcessedPath,
        filter: conversionImage.filter,
        autoCrop: conversionImage.autoCrop,
        quality: imageQuality,
      );

      // Delete old processed image if different
      if (conversionImage.processedPath != conversionImage.originalPath) {
        final oldFile = File(conversionImage.processedPath);
        if (oldFile.existsSync()) oldFile.deleteSync();
      }

      conversionImage.processedPath = newProcessedPath;
    } catch (e) {
      debugPrint('Error processing image: $e');
      // Fallback to original path if processing fails
      conversionImage.processedPath = conversionImage.originalPath;
    }
  }

  // --- PDF Optimization Settings ---
  void setPortalOptimization(bool val) {
    _portalOptimization = val;
    _settings.setPortalOptimization(val);
    notifyListeners();
  }

  double get estimatedSizeInMb {
    if (_images.isEmpty) return 0.0;

    // Low Quality: ~150KB per page standard, ~80KB optimized
    // Medium Quality: ~350KB per page standard, ~120KB optimized
    // High Quality: ~1.2MB per page standard, ~300KB optimized
    double factor = 0.35; // medium
    if (imageQuality == 'low') {
      factor = 0.15;
    } else if (imageQuality == 'high') {
      factor = 1.2;
    }

    if (_portalOptimization) {
      // Portal optimization enforces custom resize (max 1000px) and lower JPG quality (50),
      // which results in files around 100KB to 250KB per page.
      factor = 0.12;
    }

    return double.parse((_images.length * factor).toStringAsFixed(1));
  }

  // --- Compile & Export PDF ---
  Future<void> generatePdf() async {
    if (_images.isEmpty) return;

    _isProcessing = true;
    notifyListeners();

    try {
      final docDir = await getApplicationDocumentsDirectory();
      String outputFilename;
      if (_pdfName.trim().isNotEmpty) {
        final sanitized = _pdfName
            .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
            .trim();
        outputFilename = '$sanitized.pdf';
      } else {
        outputFilename =
            'IMG_TO_PDF_${DateTime.now().millisecondsSinceEpoch}.pdf';
      }
      final outputPath = p.join(docDir.path, outputFilename);

      final imagePaths = _images.map((img) => img.processedPath).toList();

      final pdfFile = await PdfGeneratorService.generatePdf(
        imagePaths: imagePaths,
        outputPath: outputPath,
        orientation: pageOrientation,
        margins: pageMargins,
        optimizeForPortals: _portalOptimization,
      );

      _outputPdfPath = pdfFile.path;
      _currentStep = 3; // Jump to Export Screen
    } catch (e) {
      debugPrint('Failed to generate PDF: $e');
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<void> sharePdf() async {
    if (_outputPdfPath != null) {
      final file = XFile(_outputPdfPath!);
      await Share.shareXFiles([file]);
    }
  }

  Future<String?> savePdfToDownloads() async {
    if (_outputPdfPath == null) return null;

    try {
      final sourceFile = File(_outputPdfPath!);
      final filename = p.basename(_outputPdfPath!);

      String targetDir = saveDirectory;
      final bool ask = alwaysAskFolder || targetDir.isEmpty;

      if (ask) {
        final selectedPath = await FilePicker.platform.getDirectoryPath();
        if (selectedPath == null) {
          return 'cancelled';
        }
        targetDir = selectedPath;
        await setSaveDirectory(targetDir);
        await setAlwaysAskFolder(false);
      }

      final targetPath = p.join(targetDir, filename);
      await sourceFile.copy(targetPath);
      debugPrint('Saved PDF to: $targetPath');
      return targetPath;
    } catch (e) {
      debugPrint('Failed to save PDF: $e');
      return null;
    }
  }

  void reset() {
    // Clear temp files
    for (final img in _images) {
      try {
        if (File(img.originalPath).existsSync()) {
          File(img.originalPath).deleteSync();
        }
        if (File(img.processedPath).existsSync() &&
            img.processedPath != img.originalPath) {
          File(img.processedPath).deleteSync();
        }
      } catch (_) {}
    }

    _images.clear();
    _currentStep = 0;
    _activeProcessIndex = 0;
    _outputPdfPath = null;
    _pdfName = '';
    notifyListeners();
  }

  // --- Appearance Settings ---
  Future<void> changeTheme(String theme) async {
    await _settings.setThemeMode(theme);
    notifyListeners();
  }

  Future<void> changeQuality(String quality) async {
    await _settings.setImageQuality(quality);
    notifyListeners();
  }

  Future<void> changeOrientation(String orientation) async {
    await _settings.setPageOrientation(orientation);
    notifyListeners();
  }

  Future<void> changeMargins(String margins) async {
    await _settings.setPageMargins(margins);
    notifyListeners();
  }

  Future<void> resetAllSettings() async {
    await _settings.resetPreferences();
    _portalOptimization = true;
    notifyListeners();
  }
}
