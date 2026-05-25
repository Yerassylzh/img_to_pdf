import 'package:flutter/material.dart';
import '../providers/conversion_provider.dart';
import '../widgets/sponsor_banner.dart';
import 'upload_step.dart';
import 'process_step.dart';
import 'review_step.dart';
import 'export_step.dart';
import 'settings_screen.dart';

class MainWizardScreen extends StatelessWidget {
  final ConversionProvider provider;
  const MainWizardScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? Colors.blueAccent.shade200 : const Color(0xFF0B5FFF);

    // Resolve Step fallback sponsorship text
    String sponsorText = 'Check out our new PDF Editor tool!';
    if (provider.currentStep == 1) {
      sponsorText = 'Cloud Storage Optimization';
    } else if (provider.currentStep == 2) {
      sponsorText = 'Secure Cloud Storage for Professionals';
    } else if (provider.currentStep == 3) {
      sponsorText = 'High-speed PDF conversion tools';
    }

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Icon(
            Icons.description_outlined,
            color: primaryColor,
            size: 24,
          ),
        ),
        title: Text(
          'IMG TO PDF',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SettingsScreen(provider: provider),
                ),
              );
            },
          ),
        ],
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Sponsored Ad Banner at top
            SponsorBanner(fallbackText: sponsorText),

            // 2. Custom Step progress indicators matching mocks
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _buildProgressHeader(context),
            ),

            // 3. Active Step view content
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _buildActiveStepView(),
              ),
            ),

            // 4. Custom bottom navigation bar
            _buildBottomBar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveStepView() {
    switch (provider.currentStep) {
      case 1:
        return ProcessStep(key: const ValueKey('process'), provider: provider);
      case 2:
        return ReviewStep(key: const ValueKey('review'), provider: provider);
      case 3:
        return ExportStep(key: const ValueKey('export'), provider: provider);
      case 0:
      default:
        return UploadStep(key: const ValueKey('upload'), provider: provider);
    }
  }

  // --- Step-specific progress headers ---
  Widget _buildProgressHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? Colors.blueAccent.shade200 : const Color(0xFF0B5FFF);
    final int step = provider.currentStep;

    if (step == 0) {
      // Step 1: Upload progress bar
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'STEP 1 OF 4: UPLOAD',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: primaryColor,
                ),
              ),
              const Text(
                '25%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: 0.25,
              backgroundColor: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
              valueColor: AlwaysStoppedAnimation(primaryColor),
              minHeight: 6,
            ),
          ),
        ],
      );
    } else if (step == 1) {
      // Step 2: Process horizontal segments
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'STEP 2 OF 4: PROCESS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: primaryColor,
                ),
              ),
              Row(
                children: List.generate(4, (index) {
                  final active = index <= 1;
                  return Container(
                    width: 18,
                    height: 5,
                    margin: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      color: active
                          ? primaryColor
                          : (isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                }),
              ),
            ],
          ),
        ],
      );
    } else if (step == 2) {
      // Step 3: Review circle indicator
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'STEP 3 OF 4',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white30 : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Review',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          // Circular 75% indicator
          SizedBox(
            height: 48,
            width: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: 0.75,
                  strokeWidth: 4.5,
                  backgroundColor: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
                  valueColor: AlwaysStoppedAnimation(primaryColor),
                ),
                Text(
                  '75%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else {
      // Step 4: Export details indicator
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CURRENT STEP',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white30 : const Color(0xFF64748B),
                    ),
                  ),
                  Text(
                    'Step 4 of 4: Export',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
              Row(
                children: List.generate(4, (index) {
                  final active = index == 3;
                  return Container(
                    width: index == 3 ? 18 : 6,
                    height: 6,
                    margin: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      color: index <= 3
                          ? (active ? primaryColor : const Color(0xFF10B981)) // Green checks for completed
                          : (isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(
            height: 1,
            color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
          ),
        ],
      );
    }
  }

  // --- Bottom bar layout ---
  Widget _buildBottomBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildBottomTab(context, index: 0, label: 'Upload', icon: Icons.cloud_upload_outlined),
          _buildBottomTab(context, index: 1, label: 'Process', icon: Icons.tune),
          _buildBottomTab(context, index: 2, label: 'Review', icon: Icons.visibility_outlined),
          _buildBottomTab(context, index: 3, label: 'Export', icon: Icons.share_outlined),
        ],
      ),
    );
  }

  Widget _buildBottomTab(
    BuildContext context, {
    required int index,
    required String label,
    required IconData icon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = provider.currentStep == index;
    final primaryColor = isDark ? Colors.blueAccent.shade200 : const Color(0xFF0B5FFF);

    // Dynamic click rules
    bool isClickable = false;
    if (index == 0) {
      isClickable = true;
    } else if (index == 1 || index == 2) {
      isClickable = provider.images.isNotEmpty;
    } else if (index == 3) {
      isClickable = provider.outputPdfPath != null;
    }

    return InkWell(
      onTap: isClickable
          ? () {
              provider.setStep(index);
            }
          : null,
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: isSelected
                ? BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(20),
                  )
                : null,
            child: Icon(
              icon,
              color: isSelected
                  ? Colors.white
                  : (isClickable
                      ? (isDark ? Colors.white54 : const Color(0xFF64748B))
                      : (isDark ? Colors.white12 : const Color(0xFFCBD5E1))),
              size: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected
                  ? primaryColor
                  : (isClickable
                      ? (isDark ? Colors.white54 : const Color(0xFF64748B))
                      : (isDark ? Colors.white12 : const Color(0xFFCBD5E1))),
            ),
          ),
        ],
      ),
    );
  }
}
