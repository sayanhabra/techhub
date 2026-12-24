import 'package:flutter/widgets.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/barcode_format.dart';

/// Localized UI copy for the Barcode Generator & Barcode Scanner mode (en, bn, hi).
class BarcodeGeneratorStrings {
  const BarcodeGeneratorStrings._(this.lang);

  final String lang;

  factory BarcodeGeneratorStrings.of(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode.toLowerCase();
    return BarcodeGeneratorStrings._(
      (code == 'bn' || code == 'hi') ? code : 'en',
    );
  }

  String _pick({required String en, required String bn, required String hi}) {
    return switch (lang) {
      'bn' => bn,
      'hi' => hi,
      _ => en,
    };
  }

  String get offlineBanner => _pick(
    en: 'Barcodes are validated and generated completely offline. No product lookup APIs are called.',
    bn: 'বারকোড সম্পূর্ণ অফলাইনে যাচাই ও তৈরি করা হয়। কোনো প্রোডাক্ট লুকআপ API ব্যবহার করা হয় না।',
    hi: 'बारकोड पूरी तरह ऑफ़लाइन जाँचे और बनाए जाते हैं। कोई प्रोडक्ट लुकअप API उपयोग नहीं होता।',
  );

  String get selectFormatLabel =>
      _pick(en: 'Barcode Format', bn: 'বারকোড ফরম্যাট', hi: 'बारकोड फ़ॉर्मेट');

  String get valueLabel =>
      _pick(en: 'Barcode Value', bn: 'বারকোড মান', hi: 'बारकोड मान');
  String get valueHint => _pick(
    en: 'Enter value for selected format',
    bn: 'নির্বাচিত ফরম্যাটের মান লিখুন',
    hi: 'चुने गए फ़ॉर्मेट का मान दर्ज करें',
  );

  String get generateAction =>
      _pick(en: 'Generate Barcode', bn: 'বারকোড তৈরি করুন', hi: 'बारकोड बनाएँ');
  String get resetAction => _pick(en: 'Reset', bn: 'রিসেট', hi: 'रीसेट');
  String get copyValueAction =>
      _pick(en: 'Copy Value', bn: 'মান কপি', hi: 'मान कॉपी करें');
  String get saveImageAction =>
      _pick(en: 'Save PNG', bn: 'PNG সংরক্ষণ', hi: 'PNG सहेजें');
  String get shareImageAction =>
      _pick(en: 'Share PNG', bn: 'PNG শেয়ার', hi: 'PNG शेयर करें');
  String get previewLabel =>
      _pick(en: 'Barcode Preview', bn: 'বারকোড প্রিভিউ', hi: 'बारकोड प्रीव्यू');
  String get emptyPreviewHint => _pick(
    en: 'Enter a valid value above to preview and export your barcode.',
    bn: 'বারকোড প্রিভিউ ও সংরক্ষণ করতে উপরে বৈধ মান লিখুন।',
    hi: 'बारकोड प्रीव्यू और सेव करने के लिए ऊपर मान्य मान दर्ज करें।',
  );

  String get appearanceTitle =>
      _pick(en: 'Size & Style', bn: 'আকার ও স্টাইল', hi: 'आकार और स्टाइल');
  String get widthLabel => _pick(en: 'Width', bn: 'প্রস্থ', hi: 'चौड़ाई');
  String get heightLabel => _pick(en: 'Height', bn: 'উচ্চতা', hi: 'ऊँचाई');
  String get showTextLabel => _pick(
    en: 'Show Human-Readable Text',
    bn: 'বারকোডের নিচে টেক্সট দেখান',
    hi: 'बारकोड के नीचे टेक्स्ट दिखाएँ',
  );
  String get fgColorLabel =>
      _pick(en: 'Bar Color', bn: 'বার রং', hi: 'बार रंग');
  String get bgColorLabel =>
      _pick(en: 'Background', bn: 'ব্যাকগ্রাউন্ড', hi: 'बैकग्राउंड');
  String get lowContrastWarning => _pick(
    en: 'Low contrast between bars and background may prevent scanners from reading this barcode.',
    bn: 'বার ও ব্যাকগ্রাউন্ডের কনট্রাস্ট কম হলে স্ক্যানার বারকোড পড়তে নাও পারে।',
    hi: 'बार और बैकग्राउंड में कम कंट्रास्ट होने पर स्कैनर बारकोड नहीं पढ़ पाएगा।',
  );

  String checkDigitNotice(String digit, String finalValue) => _pick(
    en: 'Auto-computed check digit: $digit → Final value: $finalValue',
    bn: 'স্বয়ংক্রিয় চেক ডিজিট: $digit → চূড়ান্ত মান: $finalValue',
    hi: 'ऑटो चेक डिजिट: $digit → अंतिम मान: $finalValue',
  );
  String get resolvedValueLabel => _pick(
    en: 'Encoded Value',
    bn: 'এনকোড করা মান',
    hi: 'एन्कोड किया गया मान',
  );

  String get copiedFeedback => _pick(
    en: 'Barcode value copied.',
    bn: 'বারকোড মান কপি হয়েছে।',
    hi: 'बारकोड मान कॉपी किया गया।',
  );
  String get savedFeedback => _pick(
    en: 'Barcode saved to gallery.',
    bn: 'বারকোড গ্যালারিতে সংরক্ষিত হয়েছে।',
    hi: 'बारकोड गैलरी में सहेजा गया।',
  );
  String get saveFailedFeedback => _pick(
    en: 'Failed to save barcode image.',
    bn: 'বারকোড ছবি সংরক্ষণ করা যায়নি।',
    hi: 'बारकोड छवि सहेजी नहीं जा सकी।',
  );
  String get shareFailedFeedback => _pick(
    en: 'Failed to share barcode image.',
    bn: 'বারকোড ছবি শেয়ার করা যায়নি।',
    hi: 'बारकोड छवि शेयर नहीं की जा सकी।',
  );

  String get supportedSymbologiesLabel => _pick(
    en: 'Supported formats:',
    bn: 'সমর্থিত ফরম্যাট:',
    hi: 'समर्थित फ़ॉर्मेट:',
  );

  String formatHelper(BarcodeFormatType format) => switch (format) {
    BarcodeFormatType.code128 => _pick(
      en: '1–80 ASCII characters (letters, digits, symbols)',
      bn: '১–৮০টি ASCII অক্ষর (বর্ণ, সংখ্যা, চিহ্ন)',
      hi: '1–80 ASCII अक्षर (अक्षर, अंक, चिह्न)',
    ),
    BarcodeFormatType.code39 => _pick(
      en: '1–43 uppercase A–Z, 0–9, space, - . \$ / + %',
      bn: '১–৪৩টি বড় হাতের A–Z, 0–9, স্পেস, - . \$ / + %',
      hi: '1–43 बड़े अक्षर A–Z, 0–9, स्पेस, - . \$ / + %',
    ),
    BarcodeFormatType.ean13 => _pick(
      en: '12 digits (check digit added) or 13 valid digits',
      bn: '১২ সংখ্যা (চেক ডিজিট যুক্ত হবে) অথবা ১৩টি বৈধ সংখ্যা',
      hi: '12 अंक (चेक डिजिट जुड़ेगा) या 13 मान्य अंक',
    ),
    BarcodeFormatType.ean8 => _pick(
      en: '7 digits (check digit added) or 8 valid digits',
      bn: '৭ সংখ্যা (চেক ডিজিট যুক্ত হবে) অথবা ৮টি বৈধ সংখ্যা',
      hi: '7 अंक (चेक डिजिट जुड़ेगा) या 8 मान्य अंक',
    ),
    BarcodeFormatType.upcA => _pick(
      en: '11 digits (check digit added) or 12 valid digits',
      bn: '১১ সংখ্যা (চেক ডিজিট যুক্ত হবে) অথবা ১২টি বৈধ সংখ্যা',
      hi: '11 अंक (चेक डिजिट जुड़ेगा) या 12 मान्य अंक',
    ),
    BarcodeFormatType.upcE => _pick(
      en: '6, 7, or 8 digits (8-digit starts with 0 or 1)',
      bn: '৬, ৭ বা ৮ সংখ্যা (৮-সংখ্যার কোড ০ বা ১ দিয়ে শুরু)',
      hi: '6, 7 या 8 अंक (8 अंक वाला कोड 0 या 1 से शुरू)',
    ),
    BarcodeFormatType.itf => _pick(
      en: 'Even number of digits (2–64 digits)',
      bn: 'জোড় সংখ্যক সংখ্যা (২–৬৪টি)',
      hi: 'सम संख्या में अंक (2–64 अंक)',
    ),
    BarcodeFormatType.codabar => _pick(
      en: 'Digits & - \$ : / . + (optional A–D start/stop)',
      bn: 'সংখ্যা ও - \$ : / . + (ঐচ্ছিক A–D শুরু/শেষ)',
      hi: 'अंक व - \$ : / . + (वैकल्पिक A–D शुरू/अंत)',
    ),
  };
}
