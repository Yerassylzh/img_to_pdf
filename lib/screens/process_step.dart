import 'dart:io';
import 'package:flutter/material.dart';
import '../providers/conversion_provider.dart';
import '../services/image_processing_service.dart';

class ProcessStep extends StatefulWidget {
  final ConversionProvider provider;
  const ProcessStep({super.key, required this.provider});

  @override
  State<ProcessStep> createState() => _ProcessStepState();
}

class _ProcessStepState extends State<ProcessStep> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.provider.activeProcessIndex);
  }

  @override
  void didUpdateWidget(covariant ProcessStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.provider.activeProcessIndex != oldWidget.provider.activeProcessIndex) {
      if (_pageController.hasClients && _pageController.page?.round() != widget.provider.activeProcessIndex) {
        _pageController.jumpToPage(widget.provider.activeProcessIndex);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String _getFilterBadgeName(FilterPreset filter) {
    switch (filter) {
      case FilterPreset.autoEnhance:
        return 'Auto-Enhanced';
      case FilterPreset.grayscale:
        return 'Grayscale';
      case FilterPreset.highContrast:
        return 'High Contrast';
      case FilterPreset.original:
        return 'Original';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.provider.images.isEmpty) {
      return const Center(child: Text('No images selected. Go back to upload.'));
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? Colors.blueAccent.shade200 : const Color(0xFF0B5FFF);

    final activeIndex = widget.provider.activeProcessIndex;
    final activeImg = widget.provider.images[activeIndex];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step Header Title
          Text(
            'Enhance Readability',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),

          // Image Preview Card Container
          Container(
            width: double.infinity,
            height: 320,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
              ),
            ),
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.provider.images.length,
              onPageChanged: (index) {
                widget.provider.activeProcessIndex = index;
              },
              itemBuilder: (context, index) {
                final img = widget.provider.images[index];
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Real processed preview
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: widget.provider.isProcessing && index == widget.provider.activeProcessIndex
                          ? const CircularProgressIndicator()
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                File(img.processedPath),
                                fit: BoxFit.contain,
                                errorBuilder: (c, o, s) => const Icon(
                                  Icons.broken_image,
                                  size: 64,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                    ),
                    
                    // Top-Right active filter status badge
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981), // Emerald green
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_outline, color: Colors.white, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              _getFilterBadgeName(img.filter),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Page Switcher selector (for multi-page cases)
          if (widget.provider.images.length > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                  onPressed: activeIndex > 0
                      ? () {
                          _pageController.animateToPage(
                            activeIndex - 1,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      : null,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white10 : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Page ${activeIndex + 1} of ${widget.provider.images.length}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white.withValues(alpha: 0.9) : const Color(0xFF334155),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios, size: 18),
                  onPressed: activeIndex < widget.provider.images.length - 1
                      ? () {
                          _pageController.animateToPage(
                            activeIndex + 1,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      : null,
                ),
              ],
            ),
          const SizedBox(height: 16),

          // Optimization Presets Header Label
          Text(
            'Optimization Presets',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : const Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 10),

          // Presets Grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              _buildPresetCard(
                context: context,
                preset: FilterPreset.original,
                title: 'Original',
                icon: Icons.image_outlined,
                activeImg: activeImg,
                index: activeIndex,
              ),
              _buildPresetCard(
                context: context,
                preset: FilterPreset.autoEnhance,
                title: 'Auto-Enhance',
                icon: Icons.auto_awesome_outlined,
                activeImg: activeImg,
                index: activeIndex,
              ),
              _buildPresetCard(
                context: context,
                preset: FilterPreset.grayscale,
                title: 'Grayscale',
                icon: Icons.filter_b_and_w_outlined,
                activeImg: activeImg,
                index: activeIndex,
              ),
              _buildPresetCard(
                context: context,
                preset: FilterPreset.highContrast,
                title: 'High Contrast',
                icon: Icons.contrast_outlined,
                activeImg: activeImg,
                index: activeIndex,
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Auto Crop Margin Toggle Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B).withValues(alpha: 0.5) : const Color(0xFFF8FAFC).withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Auto-Crop Margins',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Automatically remove unused white space',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white54 : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: activeImg.autoCrop,
                  activeThumbColor: primaryColor,
                  onChanged: widget.provider.isProcessing
                      ? null
                      : (val) => widget.provider.toggleAutoCrop(activeIndex),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Next Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: widget.provider.isProcessing
                  ? null
                  : () {
                      widget.provider.setStep(2); // Proceed to Review step
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Next',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetCard({
    required BuildContext context,
    required FilterPreset preset,
    required String title,
    required IconData icon,
    required ConversionImage activeImg,
    required int index,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = activeImg.filter == preset;
    final primaryColor = isDark ? Colors.blueAccent.shade200 : const Color(0xFF0B5FFF);

    return InkWell(
      onTap: widget.provider.isProcessing ? null : () => widget.provider.updateFilter(index, preset),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withValues(alpha: 0.08)
              : (isDark ? const Color(0xFF1E293B).withValues(alpha: 0.4) : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? primaryColor
                : (isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isSelected ? primaryColor.withValues(alpha: 0.15) : (isDark ? Colors.white10 : const Color(0xFFF1F5F9)),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected ? primaryColor : (isDark ? Colors.white54 : const Color(0xFF64748B)),
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? primaryColor
                      : (isDark ? Colors.white.withValues(alpha: 0.9) : const Color(0xFF334155)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
