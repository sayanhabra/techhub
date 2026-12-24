import 'package:flutter/widgets.dart';

/// Localized UI copy for unified QR & Barcode History and Favorites (en, bn, hi).
class QrHistoryStrings {
  const QrHistoryStrings._(this.lang);

  final String lang;

  factory QrHistoryStrings.of(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode.toLowerCase();
    return QrHistoryStrings._((code == 'bn' || code == 'hi') ? code : 'en');
  }

  String _pick({required String en, required String bn, required String hi}) {
    return switch (lang) {
      'bn' => bn,
      'hi' => hi,
      _ => en,
    };
  }

  String get screenTitle => _pick(
    en: 'QR & Barcode History',
    bn: 'QR ও বারকোড হিস্ট্রি',
    hi: 'QR और बारकोड इतिहास',
  );
  String get privacyNotice => _pick(
    en: 'Only lightweight metadata is stored locally on your device. Wi-Fi passwords and UPI payment details are never auto-saved.',
    bn: 'আপনার ডিভাইসে কেবল হালকা মেটাডেটা সংরক্ষিত হয়। Wi-Fi পাসওয়ার্ড ও UPI পেমেন্ট তথ্য কখনোই স্বয়ংক্রিয়ভাবে সংরক্ষিত হয় না।',
    hi: 'डिवाइस पर केवल हल्का मेटाडेटा स्थानीय रूप से सहेजा जाता है। Wi-Fi पासवर्ड और UPI भुगतान विवरण कभी अपने-आप सहेजे नहीं जाते।',
  );
  String get searchHint => _pick(
    en: 'Search title, content, or format…',
    bn: 'শিরোনাম, তথ্য বা ফরম্যাট খুঁজুন…',
    hi: 'शीर्षक, सामग्री या फ़ॉर्मेट खोजें…',
  );
  String get filterAll => _pick(en: 'All', bn: 'সব', hi: 'सभी');
  String get filterGenerated => _pick(en: 'Generated', bn: 'তৈরি করা', hi: 'बनाया गया');
  String get filterScanned => _pick(en: 'Scanned', bn: 'স্ক্যান করা', hi: 'स्कैन किया गया');
  String get filterQr => _pick(en: 'QR', bn: 'QR', hi: 'QR');
  String get filterBarcode => _pick(en: 'Barcode', bn: 'বারকোড', hi: 'बारकोड');
  String get filterFavorites => _pick(en: 'Favorites', bn: 'পছন্দ', hi: 'पसंदीदा');
  String get newestFirst => _pick(en: 'Newest', bn: 'নতুন আগে', hi: 'नवीनतम');
  String get oldestFirst => _pick(en: 'Oldest', bn: 'পুরোনো আগে', hi: 'सबसे पुराना');

  String get emptyTitle => _pick(
    en: 'No History Items Yet',
    bn: 'এখনো কোনো হিস্ট্রি নেই',
    hi: 'अभी कोई इतिहास नहीं है',
  );
  String get emptySubtitle => _pick(
    en: 'Generated and scanned QR codes or barcodes will appear here when saved.',
    bn: 'সংরক্ষিত QR কোড ও বারকোডগুলো এখানে দেখা যাবে।',
    hi: 'सहेजे गए QR कोड और बारकोड यहाँ दिखाई देंगे।',
  );

  String get clearAllAction => _pick(en: 'Clear All', bn: 'সব মুছুন', hi: 'सब साफ़ करें');
  String get clearConfirmTitle => _pick(
    en: 'Clear All History?',
    bn: 'সব হিস্ট্রি মুছবেন?',
    hi: 'सारा इतिहास साफ़ करें?',
  );
  String get clearConfirmBody => _pick(
    en: 'This will permanently delete all saved QR and barcode history items, including favorites.',
    bn: 'এটি পছন্দসহ সব সংরক্ষিত QR ও বারকোড হিস্ট্রি স্থায়ীভাবে মুছে ফেলবে।',
    hi: 'इससे पसंदीदा सहित सभी सहेजे गए QR और बारकोड इतिहास आइटम स्थायी रूप से हट जाएँगे।',
  );
  String get deleteConfirmTitle => _pick(
    en: 'Delete Item?',
    bn: 'আইটেম মুছবেন?',
    hi: 'आइटम हटाएँ?',
  );
  String get deleteConfirmBody => _pick(
    en: 'Remove this item from your local QR & barcode history?',
    bn: 'আপনার স্থানীয় QR ও বারকোড হিস্ট্রি থেকে এই আইটেমটি সরাতে চান?',
    hi: 'क्या आप इसे अपने स्थानीय QR और बारकोड इतिहास से हटाना चाहते हैं?',
  );
  String get deleteAction => _pick(en: 'Delete', bn: 'মুছুন', hi: 'हटाएँ');
  String get cancelAction => _pick(en: 'Cancel', bn: 'বাতিল', hi: 'रद्द करें');
  String get copyAction => _pick(en: 'Copy', bn: 'কপি', hi: 'कॉपी');
  String get shareAction => _pick(en: 'Share', bn: 'শেয়ার', hi: 'शेयर');
  String get regenerateAction => _pick(
    en: 'Open Generator',
    bn: 'জেনারেটর খুলুন',
    hi: 'जनरेटर खोलें',
  );
  String get saveToHistoryAction => _pick(
    en: 'Save to History',
    bn: 'হিস্ট্রিতে সংরক্ষণ',
    hi: 'इतिहास में सहेजें',
  );
  String get saveSensitiveTitle => _pick(
    en: 'Save Sensitive Content?',
    bn: 'সংবেদনশীল তথ্য সংরক্ষণ করবেন?',
    hi: 'संवेदनशील सामग्री सहेजें?',
  );
  String get saveSensitiveBody => _pick(
    en: 'This item may contain Wi-Fi credentials or UPI payment details. Save it locally to your history on this device?',
    bn: 'এতে Wi-Fi তথ্য বা UPI পেমেন্ট বিবরণ থাকতে পারে। এটি কি আপনার ডিভাইসের স্থানীয় হিস্ট্রিতে সংরক্ষণ করতে চান?',
    hi: 'इसमें Wi-Fi विवरण या UPI भुगतान जानकारी हो सकती है। क्या आप इसे इस डिवाइस के इतिहास में सहेजना चाहते हैं?',
  );
  String get savedToHistoryFeedback => _pick(
    en: 'Saved to local QR & barcode history.',
    bn: 'স্থানীয় হিস্ট্রিতে সংরক্ষিত হয়েছে।',
    hi: 'स्थानीय इतिहास में सहेजा गया।',
  );
  String get copiedFeedback => _pick(
    en: 'Copied to clipboard.',
    bn: 'ক্লিপবোর্ডে কপি হয়েছে।',
    hi: 'क्लिपबोर्ड पर कॉपी किया गया।',
  );
  String get historyTooltip => _pick(
    en: 'History',
    bn: 'হিস্ট্রি',
    hi: 'इतिहास',
  );
  String get detailsTitle => _pick(
    en: 'Item Details',
    bn: 'বিস্তারিত তথ্য',
    hi: 'आइटम विवरण',
  );
}
