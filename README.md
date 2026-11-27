# smart_legal_consent_kit

Play Store compliance, domain disclaimers (`general`, `medical`, `financial`, `aiGenerated`), mandatory Generative AI output flag/report flow, offline Privacy Policy sheet, and 2-step **Delete All My Data** local wipe kit for Flutter (English + বাংলা, Material 3 Light/Dark).

## Usage

```dart
final legalController = await LegalConsentController.create();

LegalSettingsSection(
  controller: legalController,
  strings: isBangla ? const LegalStrings.bn() : const LegalStrings(),
  domain: LegalDomain.aiGenerated,
  privacyPolicySummary: 'Your data stays on your device...',
);
```
