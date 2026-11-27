import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_legal_consent_kit/smart_legal_consent_kit.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test(
    'accepts policy version, stores AI flag reports, and wipes data',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'app.language': 'bn',
        'user.secret_entry': '1200',
      });
      final controller = await LegalConsentController.create(
        requiredPolicyVersion: '2.0',
      );
      expect(controller.hasAcceptedCurrentPolicy, isFalse);

      await controller.acceptCurrentPolicy();
      expect(controller.hasAcceptedCurrentPolicy, isTrue);

      await controller.submitAiFlagReport(
        reason: AiReportReason.harmfulAdvice,
        responseSnippet: 'Take random antibiotic twice daily',
        promptSnippet: 'Fever medicine?',
        note: 'Unsafe advice',
      );
      expect(controller.flaggedReports, hasLength(1));
      expect(
        controller.flaggedReports.first.reason,
        AiReportReason.harmfulAdvice,
      );

      var extraWipeCalled = false;
      await controller.wipeAllLocalData(
        preserveKeys: const {'app.language'},
        extraWipe: () async {
          extraWipeCalled = true;
        },
      );
      expect(extraWipeCalled, isTrue);
      expect(controller.hasAcceptedCurrentPolicy, isFalse);
      expect(controller.flaggedReports, isEmpty);
      expect(controller.wipeCount, 1);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app.language'), 'bn');
      expect(prefs.getString('user.secret_entry'), isNull);
    },
  );

  testWidgets('Bangla LegalSettingsSection and AI report sheet work cleanly', (
    tester,
  ) async {
    final controller = await LegalConsentController.create();
    const strings = LegalStrings.bn();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                LegalSettingsSection(
                  controller: controller,
                  strings: strings,
                  domain: LegalDomain.aiGenerated,
                  privacyPolicySummary: 'ডেটা আপনার ফোনেই সুরক্ষিত থাকে।',
                ),
                AiReportFlagButton(
                  controller: controller,
                  responseText: 'নমুনা উত্তর',
                  strings: strings,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('AI-এর উত্তরে ভুল থাকতে পারে'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.flag_outlined));
    await tester.pumpAndSettle();
    expect(find.text(strings.reportAiSheetTitle), findsOneWidget);

    await tester.tap(find.text(strings.submitReportLabel));
    await tester.pumpAndSettle();
    expect(controller.flaggedReports, hasLength(1));

    await tester.tap(find.text(strings.deleteDataTitle));
    await tester.pumpAndSettle();
    expect(find.text(strings.deleteDialogTitle), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.text(strings.deleteConfirmButton));
    await tester.pumpAndSettle();
    expect(controller.wipeCount, 1);
  });
}
