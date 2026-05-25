import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:img_to_pdf/main.dart';
import 'package:img_to_pdf/providers/conversion_provider.dart';

void main() {
  group('ConversionProvider Unit Tests', () {
    late ConversionProvider provider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      provider = ConversionProvider();
      await provider.init();
    });

    test('Initial values are correct', () {
      expect(provider.currentStep, 0);
      expect(provider.images.isEmpty, true);
      expect(provider.activeProcessIndex, 0);
      expect(provider.isProcessing, false);
      expect(provider.portalOptimization, true);
      expect(provider.outputPdfPath, null);
    });

    test('Navigation stepping works', () {
      expect(provider.currentStep, 0);
      
      provider.setStep(2);
      expect(provider.currentStep, 2);

      provider.prevStep();
      expect(provider.currentStep, 1);

      provider.nextStep();
      expect(provider.currentStep, 2);
    });

    test('Portal optimization and size estimates', () {
      expect(provider.portalOptimization, true);
      expect(provider.estimatedSizeInMb, 0.0);
      
      provider.setPortalOptimization(false);
      expect(provider.portalOptimization, false);
    });
  });

  testWidgets('App Wizard builds successfully and renders title', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final provider = ConversionProvider();
    await provider.init();
    
    await tester.pumpWidget(MyApp(provider: provider));

    // Verify Title is rendered
    expect(find.text('IMG TO PDF'), findsOneWidget);
    
    // Verify Step progress title is rendered
    expect(find.text('STEP 1 OF 4: UPLOAD'), findsOneWidget);
    
    // Verify select images button exists
    expect(find.text('Select Images'), findsOneWidget);
  });
}
