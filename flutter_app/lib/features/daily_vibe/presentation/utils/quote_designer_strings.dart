import 'package:flutter/widgets.dart';

/// Localized UI copy for the DailyVibe Quote Designer (en, bn, hi).
class QuoteDesignerStrings {
  const QuoteDesignerStrings._(this.lang);

  final String lang;

  factory QuoteDesignerStrings.of(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode.toLowerCase();
    return QuoteDesignerStrings._((code == 'bn' || code == 'hi') ? code : 'en');
  }

  String _pick({required String en, required String bn, required String hi}) {
    return switch (lang) {
      'bn' => bn,
      'hi' => hi,
      _ => en,
    };
  }

  String get title =>
      _pick(en: 'Quote Designer', bn: 'উক্তি ডিজাইনার', hi: 'विचार डिज़ाइनर');
  String get saveDraftTooltip =>
      _pick(en: 'Save Draft', bn: 'ড্রাফট সংরক্ষণ', hi: 'ड्राफ़्ट सहेजें');
  String get undoTooltip =>
      _pick(en: 'Undo', bn: 'আগের অবস্থা', hi: 'पूर्ववत करें');
  String get redoTooltip =>
      _pick(en: 'Redo', bn: 'পুনরায় করুন', hi: 'फिर से करें');
  String get resetAction => _pick(en: 'Reset', bn: 'রিসেট', hi: 'रीसेट');
  String get canvasTab => _pick(en: 'Format', bn: 'ফরম্যাট', hi: 'फ़ॉर्मेट');
  String get backgroundTab =>
      _pick(en: 'Background', bn: 'ব্যাকগ্রাউন্ড', hi: 'बैकग्राउंड');
  String get typographyTab => _pick(en: 'Text', bn: 'টেক্সট', hi: 'टेक्स्ट');
  String get decorTab => _pick(en: 'Decor', bn: 'সজ্জা', hi: 'सजावट');

  String get quoteTextLabel =>
      _pick(en: 'Quote Text', bn: 'উক্তির লেখা', hi: 'विचार का टेक्स्ट');
  String get pickGalleryPhoto => _pick(
    en: 'Pick Gallery Photo',
    bn: 'গ্যালারি থেকে ছবি',
    hi: 'गैलरी फ़ोटो चुनें',
  );
  String get removePhoto =>
      _pick(en: 'Remove Photo', bn: 'ছবি সরান', hi: 'फ़ोटो हटाएँ');
  String get zoomLabel => _pick(en: 'Zoom', bn: 'জুম', hi: 'ज़ूम');
  String get overlayDarknessLabel => _pick(
    en: 'Image Overlay Dim',
    bn: 'ছবির ডার্ক ওভারলে',
    hi: 'इमेज ओवरले गहराई',
  );
  String get solidColorLabel =>
      _pick(en: 'Solid Color', bn: 'একক রং', hi: 'ठोस रंग');
  String get fontLabel => _pick(en: 'Font', bn: 'ফন্ট', hi: 'फ़ॉन्ट');
  String get fontSizeLabel =>
      _pick(en: 'Font Size', bn: 'ফন্টের আকার', hi: 'फ़ॉन्ट आकार');
  String get lineSpacingLabel =>
      _pick(en: 'Line Spacing', bn: 'লাইনের ফাঁক', hi: 'लाइन अंतराल');
  String get textColorLabel =>
      _pick(en: 'Text Color', bn: 'লেখার রং', hi: 'टेक्स्ट रंग');
  String get shadowLabel =>
      _pick(en: 'Text Shadow', bn: 'লেখার ছায়া', hi: 'टेक्स्ट छाया');
  String get dragHint => _pick(
    en: 'Drag text on canvas to reposition.',
    bn: 'স্থান পরিবর্তন করতে ক্যানভাসে লেখাটি টেনে নিন।',
    hi: 'स्थिति बदलने के लिए कैनवास पर टेक्स्ट खींचें।',
  );

  String get borderLabel => _pick(en: 'Border', bn: 'বর্ডার', hi: 'बॉर्डर');
  String get shapesLabel =>
      _pick(en: 'Decorative Shapes', bn: 'ডেকোরেশন', hi: 'सजावटी आकृति');
  String get showDateLabel =>
      _pick(en: 'Show Date', bn: 'তারিখ দেখান', hi: 'तिथि दिखाएँ');
  String get showAuthorLabel => _pick(
    en: 'Show Verified Attribution',
    bn: 'যাচাইকৃত উৎস দেখান',
    hi: 'सत्यापित श्रेय दिखाएँ',
  );
  String get watermarkLabel => _pick(
    en: 'TechHub+ Watermark',
    bn: 'TechHub+ ওয়াটারমার্ক',
    hi: 'TechHub+ वॉटरमार्क',
  );
  String get watermarkPremiumNote => _pick(
    en: 'Removing the TechHub+ watermark requires a Premium entitlement.',
    bn: 'TechHub+ ওয়াটারমার্ক সরাতে প্রিমিয়াম অ্যাক্সেস প্রয়োজন।',
    hi: 'TechHub+ वॉटरमार्क हटाने के लिए प्रीमियम एक्सेस आवश्यक है।',
  );

  String get exportFormatLabel => _pick(
    en: 'Export Format',
    bn: 'এক্সপোর্ট ফরম্যাট',
    hi: 'एक्सपोर्ट फ़ॉर्मेट',
  );
  String get saveGalleryAction =>
      _pick(en: 'Save Image', bn: 'ছবি সংরক্ষণ', hi: 'छवि सहेजें');
  String get shareImageAction =>
      _pick(en: 'Share Image', bn: 'ছবি শেয়ার', hi: 'छवि शेयर करें');
  String get copyTextAction =>
      _pick(en: 'Copy Text', bn: 'লেখা কপি', hi: 'टेक्स्ट कॉपी');
  String get shareTextAction =>
      _pick(en: 'Share Text', bn: 'লেখা শেয়ার', hi: 'टेक्स्ट शेयर');
  String get draftSavedFeedback => _pick(
    en: 'Draft saved locally.',
    bn: 'ড্রাফট স্থানীয়ভাবে সংরক্ষিত হয়েছে।',
    hi: 'ड्राफ़्ट स्थानीय रूप से सहेजा गया।',
  );
  String get imageSavedFeedback => _pick(
    en: 'Status image saved to gallery.',
    bn: 'ছবি গ্যালারিতে সংরক্ষিত হয়েছে।',
    hi: 'छवि गैलरी में सहेजी गई।',
  );
  String get imageSaveFailed => _pick(
    en: 'Unable to save image to gallery.',
    bn: 'গ্যালারিতে ছবি সংরক্ষণ করা যায়নি।',
    hi: 'गैलरी में छवि नहीं सहेजी जा सकी।',
  );
  String get shareFailed => _pick(
    en: 'Unable to share image.',
    bn: 'ছবি শেয়ার করা যায়নি।',
    hi: 'छवि शेयर नहीं की जा सकी।',
  );
  String get copiedFeedback => _pick(
    en: 'Quote text copied.',
    bn: 'উক্তি কপি হয়েছে।',
    hi: 'विचार कॉपी किया गया।',
  );
  String get privacyHint => _pick(
    en: 'Gallery photos stay strictly on your device and are never uploaded.',
    bn: 'গ্যালারির ছবি কেবল আপনার ডিভাইসেই থাকে এবং কখনোই আপলোড করা হয় না।',
    hi: 'गैलरी फ़ोटो केवल आपके डिवाइस पर रहती हैं और कभी अपलोड नहीं होतीं।',
  );
  String get discardTitle => _pick(
    en: 'Discard Unsaved Changes?',
    bn: 'অসংরক্ষিত পরিবর্তন বাতিল করবেন?',
    hi: 'बिना सहेजे बदलाव हटाएँ?',
  );
  String get discardBody => _pick(
    en: 'Save your draft before leaving or discard your recent edits.',
    bn: 'বের হওয়ার আগে ড্রাফট সংরক্ষণ করুন অথবা সাম্প্রতিক পরিবর্তন বাতিল করুন।',
    hi: 'बाहर जाने से पहले ड्राफ़्ट सहेजें या हाल के बदलाव हटा दें।',
  );
  String get discardAction =>
      _pick(en: 'Discard', bn: 'বাতিল করুন', hi: 'हटा दें');
  String get keepEditingAction => _pick(
    en: 'Keep Editing',
    bn: 'সম্পাদনা চালিয়ে যান',
    hi: 'संपादन जारी रखें',
  );
  String get shareSheetNote => _pick(
    en: 'Images share through the Android system share sheet.',
    bn: 'ছবি Android সিস্টেম শেয়ার শিটের মাধ্যমে শেয়ার করা হয়।',
    hi: 'छवि Android सिस्टम शेयर शीट के माध्यम से शेयर होती है।',
  );
}
