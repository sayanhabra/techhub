import 'package:flutter/widgets.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';

/// Localized UI copy for the Unified QR Generator in English, Bengali, and Hindi.
class QrGeneratorStrings {
  const QrGeneratorStrings._(this.lang);

  final String lang;

  factory QrGeneratorStrings.of(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode.toLowerCase();
    return QrGeneratorStrings._((code == 'bn' || code == 'hi') ? code : 'en');
  }

  String _pick({required String en, required String bn, required String hi}) {
    return switch (lang) {
      'bn' => bn,
      'hi' => hi,
      _ => en,
    };
  }

  String get offlineBanner => _pick(
    en: 'Generated completely offline on your device. No data is uploaded.',
    bn: 'সম্পূর্ণ অফলাইনে আপনার ডিভাইসে তৈরি করা হয়। কোনো ডেটা আপলোড করা হয় না।',
    hi: 'पूरी तरह ऑफ़लाइन आपके डिवाइस पर बनाया जाता है। कोई डेटा अपलोड नहीं होता।',
  );

  String get selectTypeLabel => _pick(
    en: 'QR Content Type',
    bn: 'QR কন্টেন্টের ধরন',
    hi: 'QR सामग्री का प्रकार',
  );

  String typeLabel(QrContentType type) => switch (type) {
    QrContentType.plainText => _pick(en: 'Text', bn: 'টেক্সট', hi: 'टेक्स्ट'),
    QrContentType.websiteUrl => _pick(
      en: 'URL',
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
      en: 'Event',
      bn: 'ইভেন্ট',
      hi: 'इवेंट',
    ),
    QrContentType.upiPayment => _pick(en: 'UPI', bn: 'UPI', hi: 'UPI'),
    QrContentType.businessInfo => _pick(
      en: 'Business',
      bn: 'ব্যবসা',
      hi: 'व्यवसाय',
    ),
    QrContentType.socialProfile => _pick(
      en: 'Social',
      bn: 'সোশ্যাল',
      hi: 'सोशल',
    ),
  };

  // Basic types
  String get textLabel =>
      _pick(en: 'Plain Text', bn: 'সাধারণ টেক্সট', hi: 'साधारण टेक्स्ट');
  String get textHint => _pick(
    en: 'Enter text content',
    bn: 'টেক্সট লিখুন',
    hi: 'टेक्स्ट दर्ज करें',
  );

  String get urlLabel =>
      _pick(en: 'Website URL', bn: 'ওয়েবসাইট লিংক', hi: 'वेबसाइट लिंक');
  String get urlHint => _pick(
    en: 'Enter web address',
    bn: 'ওয়েব ঠিকানা লিখুন',
    hi: 'वेब पता दर्ज करें',
  );

  String get socialPlatformLabel => _pick(
    en: 'Platform Label (Optional)',
    bn: 'প্ল্যাটফর্মের নাম (ঐচ্ছিক)',
    hi: 'प्लेटफ़ॉर्म लेबल (वैकल्पिक)',
  );
  String get socialCustomPlatform =>
      _pick(en: 'Custom URL', bn: 'কাস্টম লিংক', hi: 'कस्टम लिंक');
  String get socialUrlLabel =>
      _pick(en: 'Profile URL', bn: 'প্রোফাইল লিংক', hi: 'प्रोफ़ाइल लिंक');
  String get socialUrlHint => _pick(
    en: 'Enter complete profile URL',
    bn: 'সম্পূর্ণ প্রোফাইল লিংক লিখুন',
    hi: 'पूरा प्रोफ़ाइल लिंक दर्ज करें',
  );
  String get socialUrlHelper => _pick(
    en: 'No platform URL format is assumed; enter the exact profile link you want encoded.',
    bn: 'কোনো প্ল্যাটফর্মের লিংক অনুমান করা হয় না; আপনি যে সঠিক লিংকটি এনকোড করতে চান তা লিখুন।',
    hi: 'किसी प्लेटफ़ॉर्म लिंक का अनुमान नहीं लगाया जाता; सटीक प्रोफ़ाइल लिंक दर्ज करें।',
  );

  String get phoneLabel =>
      _pick(en: 'Phone Number', bn: 'ফোন নম্বর', hi: 'फ़ोन नंबर');
  String get phoneHint => _pick(
    en: 'Include country code if needed',
    bn: 'প্রয়োজনে কান্ট্রি কোডসহ লিখুন',
    hi: 'आवश्यकतानुसार कंट्री कोड लिखें',
  );

  String get emailLabel =>
      _pick(en: 'Email Address', bn: 'ইমেইল ঠিকানা', hi: 'ईमेल पता');
  String get emailHint => _pick(
    en: 'Enter email address',
    bn: 'ইমেইল ঠিকানা লিখুন',
    hi: 'ईमेल पता दर्ज करें',
  );

  String get subjectLabel => _pick(
    en: 'Subject (Optional)',
    bn: 'বিষয় (ঐচ্ছিক)',
    hi: 'विषय (वैकल्पिक)',
  );
  String get messageLabel => _pick(
    en: 'Message (Optional)',
    bn: 'বার্তা (ঐচ্ছিক)',
    hi: 'संदेश (वैकल्पिक)',
  );

  String get latLabel =>
      _pick(en: 'Latitude', bn: 'অক্ষাংশ (Latitude)', hi: 'अक्षांश (Latitude)');
  String get latHint =>
      _pick(en: '-90 to 90', bn: '-90 থেকে 90', hi: '-90 से 90');

  String get lngLabel => _pick(
    en: 'Longitude',
    bn: 'দ্রাঘিমাংশ (Longitude)',
    hi: 'देशांतर (Longitude)',
  );
  String get lngHint =>
      _pick(en: '-180 to 180', bn: '-180 থেকে 180', hi: '-180 से 180');

  String get locationNameLabel => _pick(
    en: 'Place Label (Optional)',
    bn: 'স্থানের নাম (ঐচ্ছিক)',
    hi: 'स्थान का नाम (वैकल्पिक)',
  );

  // Wi-Fi
  String get wifiSsidLabel => _pick(
    en: 'Network Name (SSID)',
    bn: 'নেটওয়ার্কের নাম (SSID)',
    hi: 'नेटवर्क नाम (SSID)',
  );
  String get wifiSsidHint => _pick(
    en: 'Enter Wi-Fi name',
    bn: 'Wi-Fi নাম লিখুন',
    hi: 'Wi-Fi नाम दर्ज करें',
  );
  String get wifiPasswordLabel =>
      _pick(en: 'Password', bn: 'পাসওয়ার্ড', hi: 'पासवर्ड');
  String get wifiPasswordHint => _pick(
    en: 'Enter network password',
    bn: 'নেটওয়ার্ক পাসওয়ার্ড লিখুন',
    hi: 'नेटवर्क पासवर्ड दर्ज करें',
  );
  String get wifiSecurityLabel =>
      _pick(en: 'Security Type', bn: 'নিরাপত্তার ধরন', hi: 'सुरक्षा प्रकार');
  String get wifiWpaLabel =>
      _pick(en: 'WPA / WPA2', bn: 'WPA / WPA2', hi: 'WPA / WPA2');
  String get wifiWepLabel => _pick(en: 'WEP', bn: 'WEP', hi: 'WEP');
  String get wifiOpenLabel => _pick(en: 'Open', bn: 'ওপেন', hi: 'ओपन');
  String get wifiHiddenLabel => _pick(
    en: 'Hidden Network',
    bn: 'লুকানো নেটওয়ার্ক (Hidden)',
    hi: 'छिपा हुआ नेटवर्क (Hidden)',
  );
  String get wifiHiddenSubtitle => _pick(
    en: 'Enable if this SSID does not broadcast publicly',
    bn: 'SSID প্রকাশ্যে ব্রডকাস্ট না করলে এটি চালু করুন',
    hi: 'यदि यह SSID सार्वजनिक रूप से दिखाई नहीं देता तो इसे चालू करें',
  );
  String get wifiWepWarning => _pick(
    en: 'WEP is legacy encryption and less secure. Prefer WPA/WPA2 when supported.',
    bn: 'WEP পুরোনো এনক্রিপশন ও কম নিরাপদ। সম্ভব হলে WPA/WPA2 ব্যবহার করুন।',
    hi: 'WEP पुरानी सुरक्षा है और कम सुरक्षित है। संभव हो तो WPA/WPA2 चुनें।',
  );
  String get wifiPrivacyNotice => _pick(
    en: 'Wi-Fi credentials are never saved automatically to history or storage.',
    bn: 'Wi-Fi তথ্য কখনোই স্বয়ংক্রিয়ভাবে হিস্ট্রি বা স্টোরেজে সংরক্ষিত হয় না।',
    hi: 'Wi-Fi विवरण कभी भी अपने-आप इतिहास या स्टोरेज में सहेजे नहीं जाते।',
  );

  // Contact / vCard
  String get firstNameLabel =>
      _pick(en: 'First Name', bn: 'প্রথম নাম', hi: 'पहला नाम');
  String get lastNameLabel =>
      _pick(en: 'Last Name', bn: 'পদবি / শেষ নাম', hi: 'अंतिम नाम');
  String get organizationLabel => _pick(
    en: 'Organization (Optional)',
    bn: 'প্রতিষ্ঠান (ঐচ্ছিক)',
    hi: 'संस्था (वैकल्पिक)',
  );
  String get jobTitleLabel => _pick(
    en: 'Job Title (Optional)',
    bn: 'পদবি (ঐচ্ছিক)',
    hi: 'पदनाम (वैकल्पिक)',
  );
  String get websiteOptionalLabel => _pick(
    en: 'Website (Optional)',
    bn: 'ওয়েবসাইট (ঐচ্ছিক)',
    hi: 'वेबसाइट (वैकल्पिक)',
  );
  String get addressOptionalLabel => _pick(
    en: 'Address (Optional)',
    bn: 'ঠিকানা (ঐচ্ছিক)',
    hi: 'पता (वैकल्पिक)',
  );

  // Business
  String get businessNameLabel =>
      _pick(en: 'Business Name', bn: 'ব্যবসার নাম', hi: 'व्यवसाय का नाम');
  String get businessPhoneLabel => _pick(
    en: 'Contact Number (Optional)',
    bn: 'যোগাযোগ নম্বর (ঐচ্ছিক)',
    hi: 'संपर्क नंबर (वैकल्पिक)',
  );
  String get businessEmailLabel => _pick(
    en: 'Email (Optional)',
    bn: 'ইমেইল (ঐচ্ছিক)',
    hi: 'ईमेल (वैकल्पिक)',
  );
  String get businessDescriptionLabel => _pick(
    en: 'Description (Optional)',
    bn: 'বিবরণ (ঐচ্ছিক)',
    hi: 'विवरण (वैकल्पिक)',
  );

  // UPI Payment
  String get upiIdLabel => _pick(en: 'UPI ID', bn: 'UPI ID', hi: 'UPI ID');
  String get upiIdHint => _pick(
    en: 'Enter recipient UPI ID',
    bn: 'প্রাপকের UPI ID লিখুন',
    hi: 'प्राप्तकर्ता की UPI ID दर्ज करें',
  );
  String get upiPayeeNameLabel =>
      _pick(en: 'Payee Name', bn: 'প্রাপকের নাম', hi: 'प्राप्तकर्ता का नाम');
  String get upiPayeeNameHint => _pick(
    en: 'Name shown in payment app',
    bn: 'পেমেন্ট অ্যাপে দেখানো নাম',
    hi: 'पेमेंट ऐप में दिखने वाला नाम',
  );
  String get upiAmountLabel => _pick(
    en: 'Amount (Optional)',
    bn: 'পরিমাণ (ঐচ্ছিক)',
    hi: 'राशि (वैकल्पिक)',
  );
  String get upiAmountHint => _pick(
    en: 'Leave empty for any amount',
    bn: 'যেকোনো পরিমাণের জন্য ফাঁকা রাখুন',
    hi: 'किसी भी राशि के लिए खाली छोड़ें',
  );
  String get upiNoteLabel => _pick(
    en: 'Transaction Note (Optional)',
    bn: 'লেনদেনের নোট (ঐচ্ছিক)',
    hi: 'लेन-देन नोट (वैकल्पिक)',
  );
  String get upiCurrencyLabel =>
      _pick(en: 'Currency', bn: 'মুদ্রা', hi: 'मुद्रा');
  String get upiDisclaimer => _pick(
    en: 'Generating a UPI QR code does not confirm or process payment. No payment gateway is connected, and payment details are never saved automatically.',
    bn: 'UPI QR কোড তৈরি করলেই পেমেন্ট সম্পন্ন বা নিশ্চিত হয় না। কোনো পেমেন্ট গেটওয়ে যুক্ত নয় এবং পেমেন্ট তথ্য স্বয়ংক্রিয়ভাবে সংরক্ষিত হয় না।',
    hi: 'UPI QR कोड बनाने से भुगतान की पुष्टि नहीं होती। कोई पेमेंट गेटवे जुड़ा नहीं है और भुगतान जानकारी अपने-आप सहेजी नहीं जाती।',
  );

  // Calendar Event
  String get eventTitleLabel =>
      _pick(en: 'Event Title', bn: 'ইভেন্টের নাম', hi: 'इवेंट का शीर्षक');
  String get eventLocationLabel => _pick(
    en: 'Event Location (Optional)',
    bn: 'ইভেন্টের স্থান (ঐচ্ছিক)',
    hi: 'इवेंट का स्थान (वैकल्पिक)',
  );
  String get eventDescriptionLabel => _pick(
    en: 'Description (Optional)',
    bn: 'বিবরণ (ঐচ্ছিক)',
    hi: 'विवरण (वैकल्पिक)',
  );
  String get startTimeLabel => _pick(
    en: 'Start Date & Time',
    bn: 'শুরুর তারিখ ও সময়',
    hi: 'प्रारंभ तिथि और समय',
  );
  String get endTimeLabel => _pick(
    en: 'End Date & Time',
    bn: 'শেষের তারিখ ও সময়',
    hi: 'समाप्ति तिथि और समय',
  );

  // Preview & Actions
  String get livePreviewLabel =>
      _pick(en: 'Live Preview', bn: 'লাইভ প্রিভিউ', hi: 'लाइव प्रीव्यू');
  String get encodedPayloadLabel => _pick(
    en: 'Encoded Data',
    bn: 'এনকোড করা ডেটা',
    hi: 'एन्कोड किया गया डेटा',
  );
  String get clearAction => _pick(en: 'Clear', bn: 'মুছুন', hi: 'साफ़ करें');
  String get showPasswordTooltip =>
      _pick(en: 'Show password', bn: 'পাসওয়ার্ড দেখান', hi: 'पासवर्ड दिखाएँ');
  String get hidePasswordTooltip =>
      _pick(en: 'Hide password', bn: 'পাসওয়ার্ড লুকান', hi: 'पासवर्ड छिपाएँ');
  String get emptyPreviewHint => _pick(
    en: 'Fill the fields above to preview and generate your QR code.',
    bn: 'QR কোড প্রিভিউ ও তৈরি করতে উপরের তথ্য পূরণ করুন।',
    hi: 'QR कोड प्रीव्यू और बनाने के लिए ऊपर जानकारी भरें।',
  );
  String capacityLabel(int used, int max) => _pick(
    en: 'Capacity: $used / $max bytes',
    bn: 'ধারণক্ষমতা: $used / $max বাইট',
    hi: 'क्षमता: $used / $max बाइट्स',
  );

  // Field-level validation messages
  String get errRequired => _pick(
    en: 'This field is required.',
    bn: 'এই ঘরটি পূরণ করা আবশ্যক।',
    hi: 'यह फ़ील्ड आवश्यक है।',
  );
  String get errInvalidUrl => _pick(
    en: 'Enter a valid web address.',
    bn: 'সঠিক ওয়েব ঠিকানা লিখুন।',
    hi: 'सही वेब पता दर्ज करें।',
  );
  String get errInvalidPhone => _pick(
    en: 'Enter a valid phone number (5–15 digits).',
    bn: 'সঠিক ফোন নম্বর লিখুন (৫–১৫ সংখ্যা)।',
    hi: 'सही फ़ोन नंबर दर्ज करें (5–15 अंक)।',
  );
  String get errInvalidEmail => _pick(
    en: 'Enter a valid email address.',
    bn: 'সঠিক ইমেইল ঠিকানা লিখুন।',
    hi: 'सही ईमेल पता दर्ज करें।',
  );
  String get errInvalidLat => _pick(
    en: 'Must be between -90 and 90.',
    bn: '-90 থেকে 90-এর মধ্যে হতে হবে।',
    hi: '-90 से 90 के बीच होना चाहिए।',
  );
  String get errInvalidLng => _pick(
    en: 'Must be between -180 and 180.',
    bn: '-180 থেকে 180-এর মধ্যে হতে হবে।',
    hi: '-180 से 180 के बीच होना चाहिए।',
  );
  String get errInvalidSsid => _pick(
    en: 'Enter 1–32 UTF-8 bytes.',
    bn: '১–৩২ বাইটের মধ্যে SSID লিখুন।',
    hi: '1–32 UTF-8 बाइट के बीच नाम दर्ज करें।',
  );
  String get errWpaPassword => _pick(
    en: 'WPA/WPA2 password must be 8–63 characters.',
    bn: 'WPA/WPA2 পাসওয়ার্ড ৮–৬৩ অক্ষরের হতে হবে।',
    hi: 'WPA/WPA2 पासवर्ड 8–63 अक्षरों का होना चाहिए।',
  );
  String get errWepPassword => _pick(
    en: 'WEP password must be 5–26 characters.',
    bn: 'WEP পাসওয়ার্ড ৫–২৬ অক্ষরের হতে হবে।',
    hi: 'WEP पासवर्ड 5–26 अक्षरों का होना चाहिए।',
  );
  String get errInvalidUpiId => _pick(
    en: 'Enter a valid UPI ID (name@handle).',
    bn: 'সঠিক UPI ID লিখুন (name@handle)।',
    hi: 'सही UPI ID दर्ज करें (name@handle)।',
  );
  String get errInvalidPayeeName => _pick(
    en: 'Enter 1–100 characters.',
    bn: '১–১০০ অক্ষরের মধ্যে নাম লিখুন।',
    hi: '1–100 अक्षरों के बीच नाम दर्ज करें।',
  );
  String get errInvalidAmount => _pick(
    en: 'Enter an amount > 0 up to 1,000,000.',
    bn: '০-এর বেশি ও ১০,০০,০০০ পর্যন্ত পরিমাণ লিখুন।',
    hi: '0 से अधिक और 1,000,000 तक राशि दर्ज करें।',
  );
  String get errInvalidUpiNote => _pick(
    en: 'Note must be 80 characters or fewer.',
    bn: 'নোট সর্বোচ্চ ৮০ অক্ষরের হতে পারে।',
    hi: 'नोट अधिकतम 80 अक्षरों का हो सकता है।',
  );
  String get errContactIdentity => _pick(
    en: 'Enter a first name, last name, or organization.',
    bn: 'প্রথম নাম, শেষ নাম বা প্রতিষ্ঠানের নাম লিখুন।',
    hi: 'पहला नाम, अंतिम नाम या संस्था का नाम दर्ज करें।',
  );
  String get errInvalidDateRange => _pick(
    en: 'End date & time must be after the start.',
    bn: 'শেষের তারিখ ও সময় শুরুর পরে হতে হবে।',
    hi: 'समाप्ति तिथि और समय प्रारंभ के बाद होना चाहिए।',
  );

  // Phase 12.4 — Customization & Design Studio
  String get studioTitle =>
      _pick(en: 'Design Studio', bn: 'ডিজাইন স্টুডিও', hi: 'डिज़ाइन स्टूडियो');
  String get resetDesignAction =>
      _pick(en: 'Reset Design', bn: 'ডিজাইন রিসেট', hi: 'डिज़ाइन रीसेट');
  String get colorsSectionTitle =>
      _pick(en: 'Colors & Presets', bn: 'রং ও প্রিসেট', hi: 'रंग और प्रीसेट');
  String get presetsLabel =>
      _pick(en: 'Color Presets', bn: 'রঙের প্রিসেট', hi: 'रंग प्रीसेट');
  String get foregroundColorLabel =>
      _pick(en: 'Foreground', bn: 'ফোরগ্রাউন্ড', hi: 'फ़ोरग्राउंड');
  String get backgroundColorLabel =>
      _pick(en: 'Background', bn: 'ব্যাকগ্রাউন্ড', hi: 'बैकग्राउंड');
  String get eyeColorLabel =>
      _pick(en: 'Eye Color', bn: 'আই কালার', hi: 'आई कलर');
  String get matchForegroundLabel => _pick(
    en: 'Match Foreground',
    bn: 'ফোরগ্রাউন্ডের মতো',
    hi: 'फ़ोरग्राउंड जैसा',
  );
  String get pickColorTitle =>
      _pick(en: 'Pick Color', bn: 'রং নির্বাচন করুন', hi: 'रंग चुनें');
  String get applyColorAction =>
      _pick(en: 'Apply', bn: 'প্রয়োগ করুন', hi: 'लागू करें');
  String get cancelAction => _pick(en: 'Cancel', bn: 'বাতিল', hi: 'रद्द करें');
  String get transparentBgLabel => _pick(
    en: 'Transparent Background (PNG)',
    bn: 'স্বচ্ছ ব্যাকগ্রাউন্ড (PNG)',
    hi: 'पारदर्शी बैकग्राउंड (PNG)',
  );
  String get transparentBgJpegHint => _pick(
    en: 'JPEG does not support transparency; your selected background color will be applied.',
    bn: 'JPEG স্বচ্ছতা সমর্থন করে না; নির্বাচিত ব্যাকগ্রাউন্ড রং প্রয়োগ হবে।',
    hi: 'JPEG पारदर्शिता समर्थित नहीं करता; चुना गया बैकग्राउंड रंग लागू होगा।',
  );
  String contrastRatioLabel(String ratio) => _pick(
    en: 'Contrast: $ratio:1',
    bn: 'কনট্রাস্ট: $ratio:1',
    hi: 'कंट्रास्ट: $ratio:1',
  );
  String get lowContrastWarning => _pick(
    en: 'Low foreground/background contrast. Some scanners may fail to read this QR code.',
    bn: 'ফোরগ্রাউন্ড ও ব্যাকগ্রাউন্ডের কনট্রাস্ট কম। কিছু স্ক্যানার এই QR কোড পড়তে নাও পারে।',
    hi: 'फ़ोरग्राउंड और बैकग्राउंड में कंट्रास्ट कम है। कुछ स्कैनर इस QR को नहीं पढ़ पाएँगे।',
  );
  String get moderateContrastWarning => _pick(
    en: 'Moderate contrast. Stronger contrast improves scanning reliability.',
    bn: 'মাঝারি কনট্রাস্ট। বেশি কনট্রাস্ট স্ক্যানিং আরও নির্ভরযোগ্য করে।',
    hi: 'मध्यम कंट्रास्ट। अधिक कंट्रास्ट स्कैनिंग को बेहतर बनाता है।',
  );
  String get invertedContrastNote => _pick(
    en: 'Light-on-dark QR codes may not scan on older camera apps.',
    bn: 'গাঢ় ব্যাকগ্রাউন্ডে হালকা QR কোড কিছু পুরোনো ক্যামেরা অ্যাপে স্ক্যান নাও হতে পারে।',
    hi: 'गहरे बैकग्राउंड पर हल्के QR कोड कुछ पुराने कैमरा ऐप में स्कैन नहीं हो सकते।',
  );

  String get patternEyesSectionTitle =>
      _pick(en: 'Pattern & Eyes', bn: 'প্যাটার্ন ও আই', hi: 'पैटर्न और आई');
  String get modulePatternLabel =>
      _pick(en: 'Module Pattern', bn: 'মডিউল প্যাটার্ন', hi: 'मॉड्यूल पैटर्न');
  String get eyeShapeLabel =>
      _pick(en: 'Eye Shape', bn: 'আই আকার', hi: 'आई आकार');
  String get squareLabel => _pick(en: 'Square', bn: 'বর্গাকার', hi: 'वर्ग');
  String get circleLabel => _pick(en: 'Circle', bn: 'বৃত্তাকার', hi: 'गोल');
  String get separateEyeColorLabel =>
      _pick(en: 'Separate Eye Color', bn: 'আলাদা আই কালার', hi: 'अलग आई कलर');

  String get logoSectionTitle =>
      _pick(en: 'Center Logo', bn: 'কেন্দ্রীয় লোগো', hi: 'सेंटर लोगो');
  String get pickLogoAction =>
      _pick(en: 'Pick Logo', bn: 'লোগো নির্বাচন', hi: 'लोगो चुनें');
  String get removeLogoAction =>
      _pick(en: 'Remove', bn: 'সরিয়ে ফেলুন', hi: 'हटाएँ');
  String get logoSizeLabel =>
      _pick(en: 'Logo Size', bn: 'লোগোর আকার', hi: 'लोगो का आकार');
  String get logoPaddingLabel => _pick(
    en: 'Logo Background Padding',
    bn: 'লোগোর পেছনে প্যাডিং',
    hi: 'लोगो बैकग्राउंड पैडिंग',
  );
  String get logoEcAutoRaisedNote => _pick(
    en: 'Error correction is automatically raised to H (30%) when a logo is added. Always test-scan before printing or sharing.',
    bn: 'লোগো যুক্ত করলে এরর কারেকশন স্বয়ংক্রিয়ভাবে H (30%) করা হয়। প্রিন্ট বা শেয়ার করার আগে স্ক্যান করে পরীক্ষা করুন।',
    hi: 'लोगो जोड़ने पर एरर करेक्शन अपने-आप H (30%) हो जाता है। प्रिंट या शेयर करने से पहले स्कैन कर जाँच लें।',
  );
  String get customScanDisclaimer => _pick(
    en: 'Customized designs (colors, circles, logos) are not guaranteed to scan on every device.',
    bn: 'কাস্টমাইজড ডিজাইন (রং, বৃত্ত, লোগো) সব ডিভাইসে স্ক্যান হবে এমন নিশ্চয়তা নেই।',
    hi: 'कस्टमाइज़्ड डिज़ाइन (रंग, गोले, लोगो) हर डिवाइस पर स्कैन हों, इसकी गारंटी नहीं है।',
  );

  String get outputSectionTitle => _pick(
    en: 'Output & Export',
    bn: 'আউটপুট ও এক্সপোর্ট',
    hi: 'आउटपुट और एक्सपोर्ट',
  );
  String get errorCorrectionLabel =>
      _pick(en: 'Error Correction', bn: 'এরর কারেকশন', hi: 'एरर करेक्शन');
  String get outputDimensionLabel =>
      _pick(en: 'Output Size', bn: 'আউটপুট সাইজ', hi: 'आउटपुट आकार');
  String get marginLabel => _pick(
    en: 'Margin / Quiet Zone',
    bn: 'মার্জিন / কুয়াইট জোন',
    hi: 'मार्जिन / क्वाइट ज़ोन',
  );
  String get exportFormatLabel => _pick(
    en: 'Export Format',
    bn: 'এক্সপোর্ট ফরম্যাট',
    hi: 'एक्सपोर्ट फ़ॉर्मेट',
  );
  String saveFormatAction(String fmt) =>
      _pick(en: 'Save $fmt', bn: '$fmt সংরক্ষণ', hi: '$fmt सहेजें');
  String shareFormatAction(String fmt) =>
      _pick(en: 'Share $fmt', bn: '$fmt শেয়ার', hi: '$fmt शेयर करें');
}
