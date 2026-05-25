import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/conversion_provider.dart';
import '../services/env_config.dart';

class SettingsScreen extends StatelessWidget {
  final ConversionProvider provider;
  const SettingsScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? Colors.blueAccent.shade200 : const Color(0xFF0B5FFF);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          children: [
            // App Identity Logo
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  Container(
                    height: 72,
                    width: 72,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.picture_as_pdf,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'IMG To PDF',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Precision document conversion',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white30 : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // APPEARANCE SECTION
            _buildSectionHeader(context, 'APPEARANCE'),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildThemeTab(
                      context: context,
                      themeStr: 'light',
                      label: 'Light',
                      icon: Icons.light_mode_outlined,
                    ),
                  ),
                  Expanded(
                    child: _buildThemeTab(
                      context: context,
                      themeStr: 'dark',
                      label: 'Dark',
                      icon: Icons.dark_mode_outlined,
                    ),
                  ),
                  Expanded(
                    child: _buildThemeTab(
                      context: context,
                      themeStr: 'system',
                      label: 'System',
                      icon: Icons.settings_brightness_outlined,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // CONVERSION SETTINGS SECTION
            _buildSectionHeader(context, 'CONVERSION SETTINGS'),
            _buildSettingsGroup(
              context,
              children: [
                _buildSettingsTile(
                  context: context,
                  icon: Icons.tune,
                  title: 'Image Quality',
                  subtitle: _formatQuality(provider.imageQuality),
                  onTap: () => _showQualityDialog(context),
                ),
                _buildSettingsTile(
                  context: context,
                  icon: Icons.screen_rotation,
                  title: 'Page Orientation',
                  subtitle: _formatOrientation(provider.pageOrientation),
                  onTap: () => _showOrientationDialog(context),
                ),
                _buildSettingsTile(
                  context: context,
                  icon: Icons.grid_view,
                  title: 'Page Margins',
                  subtitle: _formatMargins(provider.pageMargins),
                  onTap: () => _showMarginsDialog(context),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // FILE SAVE SETTINGS SECTION
            _buildSectionHeader(context, 'FILE SAVE SETTINGS'),
            _buildSettingsGroup(
              context,
              children: [
                _buildSettingsTile(
                  context: context,
                  icon: Icons.folder_open_outlined,
                  title: 'Default Save Directory',
                  subtitle: provider.saveDirectory.isEmpty 
                      ? 'Not configured (will ask upon download)'
                      : provider.saveDirectory,
                  onTap: () async {
                    final selectedPath = await FilePicker.platform.getDirectoryPath();
                    if (selectedPath != null) {
                      await provider.setSaveDirectory(selectedPath);
                    }
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.help_outline, color: primaryColor, size: 20),
                  ),
                  title: Text(
                    'Always Ask Folder on Save',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  subtitle: Text(
                    'Prompt for folder on each download',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white54 : const Color(0xFF64748B),
                    ),
                  ),
                  trailing: Switch(
                    value: provider.alwaysAskFolder,
                    activeTrackColor: primaryColor,
                    onChanged: (val) async {
                      await provider.setAlwaysAskFolder(val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ABOUT & LEGAL SECTION
            _buildSectionHeader(context, 'ABOUT & LEGAL'),
            _buildSettingsGroup(
              context,
              children: [
                _buildSettingsTile(
                  context: context,
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  trailing: const Icon(Icons.open_in_new, size: 16, color: Colors.grey),
                  onTap: () async {
                    final url = Uri.parse(EnvConfig().privacyPolicyUrl);
                    if (await canLaunchUrl(url)) await launchUrl(url, mode: LaunchMode.externalApplication);
                  },
                ),
                _buildSettingsTile(
                  context: context,
                  icon: Icons.description_outlined,
                  title: 'Terms of Service',
                  trailing: const Icon(Icons.open_in_new, size: 16, color: Colors.grey),
                  onTap: () async {
                    final url = Uri.parse(EnvConfig().termsOfServiceUrl);
                    if (await canLaunchUrl(url)) await launchUrl(url, mode: LaunchMode.externalApplication);
                  },
                ),
                _buildSettingsTile(
                  context: context,
                  icon: Icons.info_outline,
                  title: 'App Version',
                  subtitle: '1.0.0+1',
                  showChevron: false,
                  onTap: null,
                ),
              ],
            ),
            const SizedBox(height: 32),

            // RESET PREFERENCES BUTTON
            TextButton(
              onPressed: () {
                provider.resetAllSettings();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Preferences reset to default values.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text(
                'Reset App Preferences',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
          color: isDark ? Colors.white30 : const Color(0xFF64748B),
        ),
      ),
    );
  }

  Widget _buildThemeTab({
    required BuildContext context,
    required String themeStr,
    required String label,
    required IconData icon,
  }) {
    final isSelected = provider.themeModeStr == themeStr;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? Colors.blueAccent.shade200 : const Color(0xFF0B5FFF);

    return InkWell(
      onTap: () => provider.changeTheme(themeStr),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? const Color(0xFF0F172A) : Colors.white)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected && !isDark
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected
                  ? primaryColor
                  : (isDark ? Colors.white30 : const Color(0xFF64748B)),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? (isDark ? Colors.white : const Color(0xFF0F172A))
                    : (isDark ? Colors.white30 : const Color(0xFF64748B)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(BuildContext context, {required List<Widget> children}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: List.generate(children.length, (index) {
          if (index == children.length - 1) return children[index];
          return Column(
            children: [
              children[index],
              Divider(
                height: 1,
                indent: 52,
                endIndent: 16,
                color: isDark ? Colors.white10 : const Color(0xFFF1F5F9),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildSettingsTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    bool showChevron = true,
    required VoidCallback? onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? Colors.blueAccent.shade200 : const Color(0xFF0B5FFF);

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: primaryColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: primaryColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white : const Color(0xFF0F172A),
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white54 : const Color(0xFF64748B),
              ),
            )
          : null,
      trailing: trailing ??
          (showChevron
              ? const Icon(Icons.chevron_right, size: 20, color: Colors.grey)
              : null),
      onTap: onTap,
    );
  }

  // --- Helpers formatting strings ---
  String _formatQuality(String q) {
    switch (q) {
      case 'low': return 'Low (Smallest size)';
      case 'high': return 'High (Maximum definition)';
      case 'medium':
      default:
        return 'Medium (Recommended)';
    }
  }

  String _formatOrientation(String o) {
    switch (o) {
      case 'portrait': return 'Portrait (Vertical)';
      case 'landscape': return 'Landscape (Horizontal)';
      case 'auto':
      default:
        return 'Auto-detect';
    }
  }

  String _formatMargins(String m) {
    switch (m) {
      case 'small': return 'Small (12pt borders)';
      case 'normal': return 'Normal (28pt borders)';
      case 'none':
      default:
        return 'None';
    }
  }

  // --- Selection Dialogs ---
  void _showQualityDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Select Image Quality', style: TextStyle(fontWeight: FontWeight.bold)),
          children: [
            _buildDialogOption(context, 'low', 'Low (Smallest file size)'),
            _buildDialogOption(context, 'medium', 'Medium (Recommended)'),
            _buildDialogOption(context, 'high', 'High (Max definition)'),
          ],
        );
      },
    );
  }

  void _showOrientationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Page Orientation', style: TextStyle(fontWeight: FontWeight.bold)),
          children: [
            _buildDialogOption(context, 'auto', 'Auto-detect (Recommended)'),
            _buildDialogOption(context, 'portrait', 'Portrait'),
            _buildDialogOption(context, 'landscape', 'Landscape'),
          ],
        );
      },
    );
  }

  void _showMarginsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Page Margins', style: TextStyle(fontWeight: FontWeight.bold)),
          children: [
            _buildDialogOption(context, 'none', 'None (Standard document style)'),
            _buildDialogOption(context, 'small', 'Small border margins'),
            _buildDialogOption(context, 'normal', 'Normal border margins'),
          ],
        );
      },
    );
  }

  Widget _buildDialogOption(BuildContext context, String key, String label) {
    return SimpleDialogOption(
      onPressed: () {
        Navigator.pop(context);
        if (key == 'low' || key == 'medium' || key == 'high') {
          provider.changeQuality(key);
        } else if (key == 'auto' || key == 'portrait' || key == 'landscape') {
          provider.changeOrientation(key);
        } else if (key == 'none' || key == 'small' || key == 'normal') {
          provider.changeMargins(key);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Text(label, style: const TextStyle(fontSize: 14)),
      ),
    );
  }
}
