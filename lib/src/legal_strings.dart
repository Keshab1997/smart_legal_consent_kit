enum LegalDomain { general, medical, financial, aiGenerated }

enum AiReportReason {
  inaccurate,
  offensive,
  harmfulAdvice,
  privacyConcern,
  other,
}

class LegalStrings {
  final String sectionTitle;
  final String privacyPolicyTitle;
  final String termsTitle;
  final String openExternalLabel;
  final String acceptButtonLabel;
  final String acceptedBadgeLabel;
  final String generalDisclaimer;
  final String medicalDisclaimer;
  final String financialDisclaimer;
  final String aiDisclaimer;
  final String reportAiTooltip;
  final String reportAiSheetTitle;
  final String reportAiSheetSubtitle;
  final String reportReasonInaccurate;
  final String reportReasonOffensive;
  final String reportReasonHarmful;
  final String reportReasonPrivacy;
  final String reportReasonOther;
  final String reportNoteHint;
  final String submitReportLabel;
  final String reportSubmittedToast;
  final String deleteDataTitle;
  final String deleteDataSubtitle;
  final String deleteDialogTitle;
  final String deleteDialogBody;
  final String deleteConfirmCheckLabel;
  final String deleteConfirmButton;
  final String cancelLabel;
  final String dataDeletedToast;

  const LegalStrings({
    this.sectionTitle = 'Privacy, Safety & Data',
    this.privacyPolicyTitle = 'Privacy Policy',
    this.termsTitle = 'Terms & Disclaimer',
    this.openExternalLabel = 'Open Web Version',
    this.acceptButtonLabel = 'I Understand & Agree',
    this.acceptedBadgeLabel = 'Accepted',
    this.generalDisclaimer =
        'Your data stays under your control on this device unless you choose to share or export it.',
    this.medicalDisclaimer =
        'For informational reference only. Always consult a qualified doctor or pharmacist before taking any medicine.',
    this.financialDisclaimer =
        'Calculations and records are for personal bookkeeping only and do not constitute tax, legal, or investment advice.',
    this.aiDisclaimer =
        'AI-generated responses can make mistakes. Verify important facts and use the Flag button to report unsafe output.',
    this.reportAiTooltip = 'Report AI response',
    this.reportAiSheetTitle = 'Report AI Output',
    this.reportAiSheetSubtitle =
        'Tell us what went wrong with this AI response so we can keep the app safe and accurate.',
    this.reportReasonInaccurate = 'Wrong or misleading information',
    this.reportReasonOffensive = 'Offensive or inappropriate language',
    this.reportReasonHarmful = 'Unsafe medical, legal, or financial advice',
    this.reportReasonPrivacy = 'Privacy or personal data concern',
    this.reportReasonOther = 'Other issue',
    this.reportNoteHint = 'Optional details (do not include passwords)...',
    this.submitReportLabel = 'Submit Report',
    this.reportSubmittedToast =
        'Thank you — this AI output has been flagged and hidden.',
    this.deleteDataTitle = 'Delete All My Data',
    this.deleteDataSubtitle =
        'Permanently erase saved records, preferences, and local cache from this device',
    this.deleteDialogTitle = 'Erase all local app data?',
    this.deleteDialogBody =
        'This permanently deletes your saved entries, settings, and cached data on this device. Export a backup first if you want to keep a copy.',
    this.deleteConfirmCheckLabel = 'I understand this action cannot be undone.',
    this.deleteConfirmButton = 'Delete Everything',
    this.cancelLabel = 'Cancel',
    this.dataDeletedToast = 'All local data has been erased from this device.',
  });

  const LegalStrings.bn({
    this.sectionTitle = 'প্রাইভেসি, সুরক্ষা ও ডেটা',
    this.privacyPolicyTitle = 'প্রাইভেসি পলিসি',
    this.termsTitle = 'শর্তাবলী ও সতর্কবার্তা',
    this.openExternalLabel = 'ওয়েব ভার্সন খুলুন',
    this.acceptButtonLabel = 'বুঝেছি ও সম্মত আছি',
    this.acceptedBadgeLabel = 'গৃহীত',
    this.generalDisclaimer =
        'আপনি নিজে শেয়ার বা এক্সপোর্ট না করলে আপনার সব তথ্য এই ফোনেই সুরক্ষিত থাকে।',
    this.medicalDisclaimer =
        'শুধুমাত্র তথ্যের জন্য। যেকোনো ওষুধ সেবনের আগে অবশ্যই রেজিস্টার্ড ডাক্তার বা ফার্মাসিস্টের পরামর্শ নিন।',
    this.financialDisclaimer =
        'এই হিসাব ব্যক্তিগত খাতার সুবিধার জন্য; এটি কোনো ট্যাক্স, আইনি বা বিনিয়োগ পরামর্শ নয়।',
    this.aiDisclaimer =
        'AI-এর উত্তরে ভুল থাকতে পারে। জরুরি তথ্য যাচাই করে নিন এবং আপত্তিকর কিছু দেখলে রিপোর্ট বাটনে জানান।',
    this.reportAiTooltip = 'AI উত্তর রিপোর্ট করুন',
    this.reportAiSheetTitle = 'AI উত্তর রিপোর্ট করুন',
    this.reportAiSheetSubtitle =
        'এই AI উত্তরে কী সমস্যা হয়েছে জানান—এতে অ্যাপটি আরও নিরাপদ ও নির্ভুল রাখা যাবে।',
    this.reportReasonInaccurate = 'ভুল বা বিভ্রান্তিকর তথ্য',
    this.reportReasonOffensive = 'আপত্তিকর বা অশোভন ভাষা',
    this.reportReasonHarmful = 'ঝুঁকিপূর্ণ চিকিৎসা, আইনি বা আর্থিক পরামর্শ',
    this.reportReasonPrivacy = 'প্রাইভেসি বা ব্যক্তিগত তথ্যের ঝুঁকি',
    this.reportReasonOther = 'অন্যান্য সমস্যা',
    this.reportNoteHint = 'অতিরিক্ত বিবরণ (ঐচ্ছিক, পাসওয়ার্ড লিখবেন না)...',
    this.submitReportLabel = 'রিপোর্ট জমা দিন',
    this.reportSubmittedToast = 'ধন্যবাদ — এই AI উত্তরটি রিপোর্ট করা হয়েছে।',
    this.deleteDataTitle = 'আমার সব ডেটা মুছে ফেলুন',
    this.deleteDataSubtitle =
        'এই ফোন থেকে সেভ করা সব হিসাব, সেটিংস ও লোকাল ক্যাশ চিরতরে মুছে দিন',
    this.deleteDialogTitle = 'সব লোকাল ডেটা মুছে ফেলবেন?',
    this.deleteDialogBody =
        'এতে ফোনে থাকা আপনার সব এন্ট্রি, সেটিংস ও ক্যাশ চিরতরে মুছে যাবে। রাখতে চাইলে আগে ব্যাকআপ নিয়ে নিন।',
    this.deleteConfirmCheckLabel = 'আমি বুঝতে পারছি এটি আর ফেরত আনা যাবে না।',
    this.deleteConfirmButton = 'সব মুছে দিন',
    this.cancelLabel = 'বাতিল',
    this.dataDeletedToast = 'এই ডিভাইস থেকে সব লোকাল ডেটা মুছে ফেলা হয়েছে।',
  });

  String disclaimerFor(LegalDomain domain) {
    switch (domain) {
      case LegalDomain.medical:
        return medicalDisclaimer;
      case LegalDomain.financial:
        return financialDisclaimer;
      case LegalDomain.aiGenerated:
        return aiDisclaimer;
      case LegalDomain.general:
        return generalDisclaimer;
    }
  }

  String labelForReason(AiReportReason reason) {
    switch (reason) {
      case AiReportReason.inaccurate:
        return reportReasonInaccurate;
      case AiReportReason.offensive:
        return reportReasonOffensive;
      case AiReportReason.harmfulAdvice:
        return reportReasonHarmful;
      case AiReportReason.privacyConcern:
        return reportReasonPrivacy;
      case AiReportReason.other:
        return reportReasonOther;
    }
  }
}
