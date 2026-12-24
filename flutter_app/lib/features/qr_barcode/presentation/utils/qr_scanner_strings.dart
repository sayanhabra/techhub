import 'package:flutter/widgets.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';

/// Localized UI copy for the QR Scanner and Smart Result Sheet (en, bn, hi).
class QrScannerStrings {
  const QrScannerStrings._(this.lang);

  final String lang;

  factory QrScannerStrings.of(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode.toLowerCase();
    return QrScannerStrings._((code == 'bn' || code == 'hi') ? code : 'en');
  }

  String _pick({required String en, required String bn, required String hi}) {
    return switch (lang) {
      'bn' => bn,
      'hi' => hi,
      _ => en,
    };
  }

  String get offlineBanner => _pick(
    en: 'Scanning and gallery decoding stay completely on-device. No images are uploaded.',
    bn: 'স্ক্যানিং ও গ্যালারি ডিকোডিং সম্পূর্ণ আপনার ডিভাইসেই থাকে। কোনো ছবি আপলোড করা হয় না।',
    hi: 'स्कैनिंग और गैलरी डिकोडिंग पूरी तरह आपके डिवाइस पर होती है। कोई छवि अपलोड नहीं की जाती।',
  );

  String get cameraUnavailableTitle => _pick(
    en: 'Live Camera Scanner Unavailable',
    bn: 'লাইভ ক্যামেরা স্ক্যানার অনুপলব্ধ',
    hi: 'लाइव कैमरा स्कैनर उपलब्ध नहीं है',
  );
  String get cameraUnavailableBody => _pick(
    en: 'A camera barcode decoder plugin (such as `mobile_scanner`) and permission plugin (`permission_handler`) are not yet installed in this build. No fake camera feed or placeholder scans are shown.',
    bn: 'এই বিল্ডে ক্যামেরা বারকোড ডিকোডার প্লাগইন (`mobile_scanner`) ও পারমিশন প্লাগইন (`permission_handler`) এখনো যুক্ত করা হয়নি। কোনো নকল ক্যামেরা বা ভুয়া স্ক্যান দেখানো হয় না।',
    hi: 'इस बिल्ड में कैमरा बारकोड डिकोडर प्लगइन (`mobile_scanner`) और अनुमति प्लगइन (`permission_handler`) अभी शामिल नहीं हैं। कोई नकली कैमरा या फ़र्ज़ी स्कैन नहीं दिखाया जाता।',
  );
  String get permissionDeniedTitle => _pick(
    en: 'Camera Permission Needed',
    bn: 'ক্যামেরা অনুমতি প্রয়োজন',
    hi: 'कैमरा अनुमति आवश्यक है',
  );
  String get permissionDeniedBody => _pick(
    en: 'Allow camera access to scan QR codes and barcodes directly from the viewfinder.',
    bn: 'সরাসরি QR কোড ও বারকোড স্ক্যান করতে ক্যামেরা ব্যবহারের অনুমতি দিন।',
    hi: 'सीधे QR कोड और बारकोड स्कैन करने के लिए कैमरे की अनुमति दें।',
  );
  String get openSettingsAction => _pick(
    en: 'Open App Settings',
    bn: 'অ্যাপ সেটিংস খুলুন',
    hi: 'ऐप सेटिंग्स खोलें',
  );
  String get retryAction =>
      _pick(en: 'Retry', bn: 'আবার চেষ্টা করুন', hi: 'पुनः प्रयास');
  String get pickFromGalleryAction => _pick(
    en: 'Scan from Gallery',
    bn: 'গ্যালারি থেকে স্ক্যান',
    hi: 'गैलरी से स्कैन करें',
  );
  String get flashTooltip =>
      _pick(en: 'Flashlight', bn: 'ফ্ল্যাশলাইট', hi: 'फ़्लैशलाइट');
  String get switchCameraTooltip =>
      _pick(en: 'Switch Camera', bn: 'ক্যামেরা বদলান', hi: 'कैमरा बदलें');
  String get pauseAction => _pick(en: 'Pause', bn: 'থামান', hi: 'रोकें');
  String get resumeAction =>
      _pick(en: 'Resume', bn: 'চালু করুন', hi: 'फिर शुरू करें');
  String get analyzingGallery => _pick(
    en: 'Checking selected image for QR codes…',
    bn: 'নির্বাচিত ছবিতে QR কোড খোঁজা হচ্ছে…',
    hi: 'चुनी गई छवि में QR कोड खोजा जा रहा है…',
  );
  String get noQrFoundTitle => _pick(
    en: 'No QR Code Detected',
    bn: 'কোনো QR কোড পাওয়া যায়নি',
    hi: 'कोई QR कोड नहीं मिला',
  );
  String get invalidImageError => _pick(
    en: 'The selected file is not a valid supported image.',
    bn: 'নির্বাচিত ফাইলটি বৈধ ও সমর্থিত ছবি নয়।',
    hi: 'चयनित फ़ाइल एक मान्य समर्थित छवि नहीं है।',
  );
  String get imageTooLargeError => _pick(
    en: 'Selected image is too large to decode safely. Choose a smaller image.',
    bn: 'নির্বাচিত ছবিটি নিরাপদে ডিকোড করার জন্য অনেক বড়। ছোট ছবি নির্বাচন করুন।',
    hi: 'चयनित छवि सुरक्षित रूप से डिकोड करने के लिए बहुत बड़ी है। छोटी छवि चुनें।',
  );
  String get scanHint => _pick(
    en: 'Align a QR code or barcode inside the frame.',
    bn: 'QR কোড বা বারকোড ফ্রেমের মধ্যে রাখুন।',
    hi: 'QR कोड या बारकोड को फ़्रेम के भीतर रखें।',
  );

  // Result Sheet
  String get scanResultTitle =>
      _pick(en: 'Scan Result', bn: 'স্ক্যান ফলাফল', hi: 'स्कैन परिणाम');
  String get multipleResultsLabel => _pick(
    en: 'Multiple codes detected — choose one:',
    bn: 'একাধিক কোড পাওয়া গেছে — একটি বেছে নিন:',
    hi: 'कई कोड मिले — एक चुनें:',
  );
  String get rawContentLabel => _pick(
    en: 'Raw Scanned Data',
    bn: 'মূল স্ক্যান ডেটা',
    hi: 'मूल स्कैन डेटा',
  );
  String get parsedDetailsLabel => _pick(
    en: 'Detected Details',
    bn: 'শনাক্ত করা তথ্য',
    hi: 'पहचाना गया विवरण',
  );
  String get linkWarning => _pick(
    en: 'Verify this link before opening. Do not visit unfamiliar or suspicious websites.',
    bn: 'খোলার আগে এই লিংকটি যাচাই করুন। অপরিচিত বা সন্দেহজনক ওয়েবসাইটে যাবেন না।',
    hi: 'खोलने से पहले इस लिंक की जाँच करें। अनजान या संदिग्ध वेबसाइट पर न जाएँ।',
  );
  String get upiWarning => _pick(
    en: 'Verify the recipient and amount carefully before proceeding. Scanning or opening a UPI QR does not confirm payment success.',
    bn: 'এগিয়ে যাওয়ার আগে প্রাপক ও পরিমাণ ভালোভাবে যাচাই করুন। UPI QR স্ক্যান বা খুললেই পেমেন্ট সম্পন্ন হয় না।',
    hi: 'आगे बढ़ने से पहले प्राप्तकर्ता और राशि ध्यान से जाँचें। UPI QR स्कैन करने या खोलने से भुगतान की पुष्टि नहीं होती।',
  );
  String get upiConfirmTitle => _pick(
    en: 'Open Payment App?',
    bn: 'পেমেন্ট অ্যাপ খুলবেন?',
    hi: 'पेमेंट ऐप खोलें?',
  );
  String get upiConfirmBody => _pick(
    en: 'This will hand off the scanned UPI link to an external payment app. TechHub+ does not process or confirm payments.',
    bn: 'এটি স্ক্যান করা UPI লিংকটি বাইরের পেমেন্ট অ্যাপে পাঠাবে। TechHub+ পেমেন্ট প্রক্রিয়া বা নিশ্চিত করে না।',
    hi: 'यह स्कैन किया गया UPI लिंक बाहरी पेमेंट ऐप में खोलेगा। TechHub+ भुगतान प्रोसेस या कन्फ़र्म नहीं करता।',
  );
  String get wifiPasswordNote => _pick(
    en: 'Password hidden by default. Wi-Fi credentials are never auto-saved.',
    bn: 'পাসওয়ার্ড ডিফল্টভাবে লুকানো থাকে। Wi-Fi তথ্য স্বয়ংক্রিয়ভাবে সংরক্ষণ হয় না।',
    hi: 'पासवर्ड डिफ़ॉल्ट रूप से छिपा है। Wi-Fi विवरण अपने-आप सहेजे नहीं जाते।',
  );
  String get copyAction => _pick(en: 'Copy', bn: 'কপি', hi: 'कॉपी');
  String get shareAction => _pick(en: 'Share', bn: 'শেয়ার', hi: 'शेयर');
  String get openUrlAction =>
      _pick(en: 'Open Link', bn: 'লিংক খুলুন', hi: 'लिंक खोलें');
  String get dialAction =>
      _pick(en: 'Dial Number', bn: 'কল করুন', hi: 'कॉल करें');
  String get emailAction =>
      _pick(en: 'Send Email', bn: 'ইমেইল পাঠান', hi: 'ईमेल भेजें');
  String get smsAction =>
      _pick(en: 'Send SMS', bn: 'SMS পাঠান', hi: 'SMS भेजें');
  String get openMapAction =>
      _pick(en: 'Open Map', bn: 'ম্যাপ খুলুন', hi: 'मैप खोलें');
  String get openUpiAction =>
      _pick(en: 'Open UPI App', bn: 'UPI অ্যাপ খুলুন', hi: 'UPI ऐप खोलें');
  String get contactCopyNote => _pick(
    en: 'Direct Contacts import requires a native contacts plugin. Use Copy or Share to save details.',
    bn: 'সরাসরি কন্টাক্টসে যুক্ত করতে নেটিভ প্লাগইন প্রয়োজন। তথ্য সংরক্ষণ করতে কপি বা শেয়ার ব্যবহার করুন।',
    hi: 'सीधे कॉन्टैक्ट्स में जोड़ने के लिए नेटिव प्लगइन आवश्यक है। सहेजने के लिए कॉपी या शेयर का उपयोग करें।',
  );
  String get continueAction =>
      _pick(en: 'Continue', bn: 'চালিয়ে যান', hi: 'आगे बढ़ें');
  String get cancelAction => _pick(en: 'Cancel', bn: 'বাতিল', hi: 'रद्द करें');
  String get actionUnavailable => _pick(
    en: 'No app on this device can handle this action.',
    bn: 'এই ডিভাইসে এই কাজের জন্য উপযুক্ত অ্যাপ পাওয়া যায়নি।',
    hi: 'इस डिवाइस पर इस क्रिया के लिए कोई ऐप उपलब्ध नहीं है।',
  );
  String get actionFailed => _pick(
    en: 'Unable to open external app.',
    bn: 'বাইরের অ্যাপ খোলা যায়নি।',
    hi: 'बाहरी ऐप नहीं खोला जा सका।',
  );
  String get copiedFeedback => _pick(
    en: 'Copied to clipboard.',
    bn: 'ক্লিপবোর্ডে কপি করা হয়েছে।',
    hi: 'क्लिपबोर्ड पर कॉपी किया गया।',
  );
  String get settingsUnavailable => _pick(
    en: 'Open app settings requires a permission plugin.',
    bn: 'অ্যাপ সেটিংস খুলতে পারমিশন প্লাগইন প্রয়োজন।',
    hi: 'ऐप सेटिंग्स खोलने के लिए अनुमति प्लगइन आवश्यक है।',
  );
  String get barcodeLabel => _pick(en: 'Barcode', bn: 'বারকোড', hi: 'बारकोड');
  String typeLabel(QrContentType type) => switch (type) {
    QrContentType.plainText => _pick(
      en: 'Plain Text',
      bn: 'টেক্সট',
      hi: 'टेक्स्ट',
    ),
    QrContentType.websiteUrl => _pick(
      en: 'Website URL',
      bn: 'ওয়েবসাইট',
      hi: 'वेबसाइट',
    ),
    QrContentType.wifi => _pick(en: 'Wi-Fi', bn: 'Wi-Fi', hi: 'Wi-Fi'),
    QrContentType.vCard => _pick(en: 'Contact', bn: 'কন্টাক্ট', hi: 'संपर्क'),
    QrContentType.phone => _pick(en: 'Phone', bn: 'ফোন', hi: 'फ़ोन'),
    QrContentType.email => _pick(en: 'Email', bn: 'ইমেইল', hi: 'ईमेल'),
    QrContentType.sms => _pick(en: 'SMS', bn: 'SMS', hi: 'SMS'),
    QrContentType.geoLocation => _pick(
      en: 'Location',
      bn: 'লোকেশন',
      hi: 'स्थान',
    ),
    QrContentType.calendarEvent => _pick(
      en: 'Calendar Event',
      bn: 'ইভেন্ট',
      hi: 'इवेंट',
    ),
    QrContentType.upiPayment => _pick(
      en: 'UPI Payment',
      bn: 'UPI পেমেন্ট',
      hi: 'UPI भुगतान',
    ),
    QrContentType.businessInfo => _pick(
      en: 'Business',
      bn: 'ব্যবসা',
      hi: 'व्यवसाय',
    ),
    QrContentType.socialProfile => _pick(
      en: 'Social Profile',
      bn: 'সোশ্যাল প্রোফাইল',
      hi: 'सोशल प्रोफ़ाइल',
    ),
  };
}
