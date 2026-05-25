import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'providers/conversion_provider.dart';
import 'screens/main_wizard_screen.dart';
import 'services/ad_service.dart';
import 'services/env_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientations (Portrait only since it's a mobile utility)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Set system navigation overlay styling for premium borderless looks
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // Load environment config (ad IDs, URLs)
  await EnvConfig().load();

  // Initialize Core Services
  final adService = AdService();
  await adService.init();

  final provider = ConversionProvider();
  await provider.init();

  runApp(MyApp(provider: provider));
}

class MyApp extends StatelessWidget {
  final ConversionProvider provider;
  const MyApp({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        return MaterialApp(
          title: 'IMG TO PDF',
          debugShowCheckedModeBanner: false,
          
          // Appearance themes
          themeMode: provider.themeMode,
          
          // Light Mode System
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            primaryColor: const Color(0xFF0B5FFF),
            scaffoldBackgroundColor: const Color(0xFFF8FAFC),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0B5FFF),
              brightness: Brightness.light,
              primary: const Color(0xFF0B5FFF),
              surface: const Color(0xFFF8FAFC),
            ),
            cardColor: Colors.white,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: false,
              iconTheme: IconThemeData(color: Color(0xFF0F172A)),
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
          ),

          // Dark Mode System
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            primaryColor: Colors.blueAccent.shade200,
            scaffoldBackgroundColor: const Color(0xFF0F172A),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0B5FFF),
              brightness: Brightness.dark,
              primary: Colors.blueAccent.shade200,
              surface: const Color(0xFF0F172A),
            ),
            cardColor: const Color(0xFF1E293B),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: false,
              iconTheme: IconThemeData(color: Colors.white),
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: Color(0xFF1E293B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
          ),
          
          home: MainWizardScreen(provider: provider),
        );
      },
    );
  }
}
