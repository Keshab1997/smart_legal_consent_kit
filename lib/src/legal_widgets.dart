import 'package:flutter/material.dart';

import 'legal_consent_controller.dart';
import 'legal_strings.dart';

class DomainDisclaimerBanner extends StatelessWidget {
  final LegalDomain domain;
  final LegalStrings strings;
  final String? customText;
  final EdgeInsetsGeometry padding;

  const DomainDisclaimerBanner({
    super.key,
    this.domain = LegalDomain.general,
    this.strings = const LegalStrings(),
    this.customText,
    this.padding = const EdgeInsets.all(12),
  });

  IconData _iconForDomain() {
    switch (domain) {
      case LegalDomain.medical:
        return Icons.medical_information_outlined;
      case LegalDomain.financial:
        return Icons.account_balance_wallet_outlined;
      case LegalDomain.aiGenerated:
        return Icons.auto_awesome_outlined;
      case LegalDomain.general:
        return Icons.verified_user_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = customText ?? strings.disclaimerFor(domain);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_iconForDomain(), size: 20, color: scheme.onSecondaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onSecondaryContainer, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class AiReportFlagButton extends StatelessWidget {
  final LegalConsentController controller;
  final String responseText;
  final String? promptText;
  final LegalStrings strings;
  final VoidCallback? onFlagged;

  const AiReportFlagButton({
    super.key,
    required this.controller,
    required this.responseText,
    this.promptText,
    this.strings = const LegalStrings(),
    this.onFlagged,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: strings.reportAiTooltip,
      icon: const Icon(Icons.flag_outlined, size: 18),
      visualDensity: VisualDensity.compact,
      onPressed: () async {
        final submitted = await AiOutputReportSheet.show(
          context,
          controller: controller,
          responseText: responseText,
          promptText: promptText,
          strings: strings,
        );
        if (submitted && context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(strings.reportSubmittedToast)));
          onFlagged?.call();
        }
      },
    );
  }
}

class AiOutputReportSheet extends StatefulWidget {
  final LegalConsentController controller;
  final String responseText;
  final String? promptText;
  final LegalStrings strings;

  const AiOutputReportSheet({
    super.key,
    required this.controller,
    required this.responseText,
    this.promptText,
    this.strings = const LegalStrings(),
  });

  static Future<bool> show(
    BuildContext context, {
    required LegalConsentController controller,
    required String responseText,
    String? promptText,
    LegalStrings strings = const LegalStrings(),
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => AiOutputReportSheet(
        controller: controller,
        responseText: responseText,
        promptText: promptText,
        strings: strings,
      ),
    );
    return result ?? false;
  }

  @override
  State<AiOutputReportSheet> createState() => _AiOutputReportSheetState();
}

class _AiOutputReportSheetState extends State<AiOutputReportSheet> {
  AiReportReason _selected = AiReportReason.inaccurate;
  final TextEditingController _noteController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.reportAiSheetTitle,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              s.reportAiSheetSubtitle,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            for (final reason in AiReportReason.values)
              RadioListTile<AiReportReason>(
                value: reason,
                groupValue: _selected,
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(s.labelForReason(reason)),
                onChanged: _submitting
                    ? null
                    : (val) {
                        if (val != null) setState(() => _selected = val);
                      },
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: s.reportNoteHint,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              icon: const Icon(Icons.flag_rounded),
              label: Text(s.submitReportLabel),
              onPressed: _submitting
                  ? null
                  : () async {
                      setState(() => _submitting = true);
                      await widget.controller.submitAiFlagReport(
                        reason: _selected,
                        responseSnippet: widget.responseText,
                        promptSnippet: widget.promptText,
                        note: _noteController.text,
                      );
                      if (context.mounted) {
                        Navigator.of(context).pop(true);
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }
}

class PolicyDocumentSheet extends StatelessWidget {
  final String title;
  final String bodyText;
  final LegalStrings strings;
  final LegalConsentController? controller;
  final VoidCallback? onOpenExternalUrl;

  const PolicyDocumentSheet({
    super.key,
    required this.title,
    required this.bodyText,
    this.strings = const LegalStrings(),
    this.controller,
    this.onOpenExternalUrl,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String bodyText,
    LegalStrings strings = const LegalStrings(),
    LegalConsentController? controller,
    VoidCallback? onOpenExternalUrl,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => PolicyDocumentSheet(
        title: title,
        bodyText: bodyText,
        strings: strings,
        controller: controller,
        onOpenExternalUrl: onOpenExternalUrl,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: SelectableText(
                    bodyText,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(height: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.end,
                children: [
                  if (onOpenExternalUrl != null)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: Text(strings.openExternalLabel),
                      onPressed: onOpenExternalUrl,
                    ),
                  FilledButton.icon(
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: Text(strings.acceptButtonLabel),
                    onPressed: () async {
                      await controller?.acceptCurrentPolicy();
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class LegalSettingsSection extends StatelessWidget {
  final LegalConsentController controller;
  final LegalStrings strings;
  final LegalDomain domain;
  final String privacyPolicySummary;
  final VoidCallback? onOpenExternalPrivacyUrl;
  final Future<void> Function()? onExtraDataWipe;
  final Set<String> preservePrefsKeys;
  final VoidCallback? onAfterDataWiped;

  const LegalSettingsSection({
    super.key,
    required this.controller,
    this.strings = const LegalStrings(),
    this.domain = LegalDomain.general,
    required this.privacyPolicySummary,
    this.onOpenExternalPrivacyUrl,
    this.onExtraDataWipe,
    this.preservePrefsKeys = const <String>{},
    this.onAfterDataWiped,
  });

  Future<void> _confirmAndWipe(BuildContext context) async {
    var confirmed = false;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final scheme = Theme.of(ctx).colorScheme;
            return AlertDialog(
              title: Text(strings.deleteDialogTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.deleteDialogBody),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    value: confirmed,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      strings.deleteConfirmCheckLabel,
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                    onChanged: (v) =>
                        setDialogState(() => confirmed = v ?? false),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(false),
                  child: Text(strings.cancelLabel),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  ),
                  onPressed: confirmed
                      ? () => Navigator.of(dialogCtx).pop(true)
                      : null,
                  child: Text(strings.deleteConfirmButton),
                ),
              ],
            );
          },
        );
      },
    );

    if (shouldDelete == true) {
      await controller.wipeAllLocalData(
        preserveKeys: preservePrefsKeys,
        extraWipe: onExtraDataWipe,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.dataDeletedToast)));
      }
      onAfterDataWiped?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DomainDisclaimerBanner(domain: domain, strings: strings),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: Text(strings.privacyPolicyTitle),
                    trailing: controller.hasAcceptedCurrentPolicy
                        ? Chip(
                            label: Text(strings.acceptedBadgeLabel),
                            visualDensity: VisualDensity.compact,
                          )
                        : const Icon(Icons.chevron_right_rounded),
                    onTap: () => PolicyDocumentSheet.show(
                      context,
                      title: strings.privacyPolicyTitle,
                      bodyText: privacyPolicySummary,
                      strings: strings,
                      controller: controller,
                      onOpenExternalUrl: onOpenExternalPrivacyUrl,
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.delete_forever_outlined,
                      color: scheme.error,
                    ),
                    title: Text(
                      strings.deleteDataTitle,
                      style: TextStyle(
                        color: scheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(strings.deleteDataSubtitle),
                    onTap: () => _confirmAndWipe(context),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
