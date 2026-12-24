import 'package:flutter/widgets.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';

/// Localized UI copy for DailyVibe in English (`en`), Bengali (`bn`), and Hindi (`hi`).
class DailyVibeStrings {
  const DailyVibeStrings._(this.lang);

  final String lang;

  factory DailyVibeStrings.of(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode.toLowerCase();
    return DailyVibeStrings._((code == 'bn' || code == 'hi') ? code : 'en');
  }

  factory DailyVibeStrings.forLanguage(QuoteLanguage language) =>
      DailyVibeStrings._(language.code);

  String _pick({required String en, required String bn, required String hi}) {
    return switch (lang) {
      'bn' => bn,
      'hi' => hi,
      _ => en,
    };
  }

  String get title => _pick(en: 'DailyVibe', bn: 'DailyVibe', hi: 'DailyVibe');
  String get subtitle => _pick(
    en: 'Daily quotes, status ideas & calm inspiration',
    bn: 'দৈনিক উক্তি, স্ট্যাটাস ও অনুপ্রেরণা',
    hi: 'दैनिक विचार, स्टेटस और प्रेरणा',
  );
  String get todaysQuoteLabel =>
      _pick(en: "Today's Quote", bn: 'আজকের উক্তি', hi: 'आज का विचार');
  String get recentQuotesLabel =>
      _pick(en: 'Recent Quotes', bn: 'সাম্প্রতিক উক্তি', hi: 'हाल के विचार');
  String get allCategoriesLabel => _pick(en: 'All', bn: 'সব', hi: 'सभी');
  String get languageLabel => _pick(en: 'Language', bn: 'ভাষা', hi: 'भाषा');
  String get searchHint =>
      _pick(en: 'Search quotes…', bn: 'উক্তি খুঁজুন…', hi: 'विचार खोजें…');
  String get searchSavedHint => _pick(
    en: 'Search saved quotes…',
    bn: 'সংরক্ষিত উক্তি খুঁজুন…',
    hi: 'सहेजे गए विचार खोजें…',
  );

  // Actions
  String get randomQuoteAction =>
      _pick(en: 'Random Quote', bn: 'র‍্যান্ডম উক্তি', hi: 'रैंडम विचार');
  String get createQuoteAction =>
      _pick(en: 'Create Quote', bn: 'উক্তি তৈরি', hi: 'विचार बनाएँ');
  String get favoritesAction =>
      _pick(en: 'Favorites', bn: 'পছন্দ', hi: 'पसंदीदा');
  String get historyTabLabel => _pick(
    en: 'Recently Viewed',
    bn: 'সম্প্রতি দেখা',
    hi: 'हाल ही में देखे गए',
  );
  String get aiQuoteAction =>
      _pick(en: 'AI Quote', bn: 'AI উক্তি', hi: 'AI विचार');
  String get templatesAction =>
      _pick(en: 'Templates', bn: 'টেমপ্লেট', hi: 'टेम्पलेट');
  String get copyAction => _pick(en: 'Copy', bn: 'কপি', hi: 'कॉपी');
  String get shareAction => _pick(en: 'Share', bn: 'শেয়ার', hi: 'शेयर');
  String get designerAction =>
      _pick(en: 'Open Designer', bn: 'ডিজাইনার খুলুন', hi: 'डिज़ाइनर खोलें');
  String get reportAction => _pick(en: 'Report', bn: 'রিপোর্ট', hi: 'रिपोर्ट');
  String get loadMoreAction =>
      _pick(en: 'Load More', bn: 'আরও দেখুন', hi: 'और देखें');
  String get retryAction =>
      _pick(en: 'Retry', bn: 'আবার চেষ্টা করুন', hi: 'पुनः प्रयास');
  String get clearHistoryAction =>
      _pick(en: 'Clear', bn: 'মুছুন', hi: 'साफ़ करें');
  String get savePreferencesAction => _pick(
    en: 'Save & Continue',
    bn: 'সংরক্ষণ করুন',
    hi: 'सहेजें और आगे बढ़ें',
  );
  String get cancelAction => _pick(en: 'Cancel', bn: 'বাতিল', hi: 'रद्द करें');
  String get submitAction =>
      _pick(en: 'Submit', bn: 'জমা দিন', hi: 'सबमिट करें');
  String get okAction => _pick(en: 'OK', bn: 'ঠিক আছে', hi: 'ठीक है');

  // States & Feedback
  String get offlineBanner => _pick(
    en: 'Showing locally cached quotes while offline.',
    bn: 'অফলাইনে থাকায় সংরক্ষিত উক্তি দেখানো হচ্ছে।',
    hi: 'ऑफ़लाइन होने के कारण सहेजे गए विचार दिखाए जा रहे हैं।',
  );
  String get emptyFeedTitle => _pick(
    en: 'No Quotes Found',
    bn: 'কোনো উক্তি পাওয়া যায়নি',
    hi: 'कोई विचार नहीं मिला',
  );
  String get emptyFeedSubtitle => _pick(
    en: 'Try another category, language, or search term.',
    bn: 'অন্য বিভাগ, ভাষা বা শব্দ দিয়ে চেষ্টা করুন।',
    hi: 'कोई अन्य श्रेणी, भाषा या शब्द आज़माएँ।',
  );
  String get emptyFavoritesTitle => _pick(
    en: 'No Favorites Yet',
    bn: 'এখনো কোনো পছন্দ নেই',
    hi: 'अभी कोई पसंदीदा नहीं है',
  );
  String get emptyFavoritesSubtitle => _pick(
    en: 'Tap the heart on any quote to save it offline.',
    bn: 'অফলাইনে সংরক্ষণ করতে যেকোনো উক্তিতে হার্ট ট্যাপ করুন।',
    hi: 'ऑफ़लाइन सहेजने के लिए किसी भी विचार पर हार्ट टैप करें।',
  );
  String get emptyHistoryTitle => _pick(
    en: 'No Recently Viewed Quotes',
    bn: 'সম্প্রতি দেখা কোনো উক্তি নেই',
    hi: 'हाल में देखा गया कोई विचार नहीं',
  );
  String get errorLoadFeed => _pick(
    en: 'Unable to load quotes right now. Pull down to retry.',
    bn: 'এই মুহূর্তে উক্তি লোড করা যায়নি। পুনরায় চেষ্টা করতে নিচে টানুন।',
    hi: 'अभी विचार लोड नहीं हो सके। पुनः प्रयास के लिए नीचे खींचें।',
  );
  String get copiedFeedback => _pick(
    en: 'Quote copied to clipboard.',
    bn: 'উক্তি ক্লিপবোর্ডে কপি হয়েছে।',
    hi: 'विचार क्लिपबोर्ड पर कॉपी किया गया।',
  );
  String get reportSubmitted => _pick(
    en: 'Report submitted for review. Thank you.',
    bn: 'রিপোর্ট পর্যালোচনার জন্য জমা দেওয়া হয়েছে। ধন্যবাদ।',
    hi: 'रिपोर्ट समीक्षा के लिए सबमिट कर दी गई है। धन्यवाद।',
  );
  String get reportFailed => _pick(
    en: 'Unable to submit report right now.',
    bn: 'এই মুহূর্তে রিপোর্ট পাঠানো যায়নি।',
    hi: 'अभी रिपोर्ट नहीं भेजी जा सकी।',
  );
  String get reportTitle => _pick(
    en: 'Report Quote',
    bn: 'উক্তি রিপোর্ট করুন',
    hi: 'विचार रिपोर्ट करें',
  );
  String get reportDetailsHint => _pick(
    en: 'Optional details…',
    bn: 'ঐচ্ছিক বিবরণ…',
    hi: 'वैकल्पिक विवरण…',
  );
  String get preferencesTitle => _pick(
    en: 'Personalize DailyVibe',
    bn: 'DailyVibe সাজিয়ে নিন',
    hi: 'DailyVibe अपनी पसंद से सेट करें',
  );
  String get preferencesSubtitle => _pick(
    en: 'Choose your preferred language and favorite categories. Saved locally — no account required.',
    bn: 'আপনার পছন্দের ভাষা ও বিভাগ বেছে নিন। স্থানীয়ভাবে সংরক্ষিত হয় — অ্যাকাউন্ট প্রয়োজন নেই।',
    hi: 'अपनी पसंदीदा भाषा और श्रेणियाँ चुनें। स्थानीय रूप से सहेजा जाता है — खाते की आवश्यकता नहीं।',
  );
  String get favoriteCategoriesLabel => _pick(
    en: 'Favorite Categories',
    bn: 'পছন্দের বিভাগ',
    hi: 'पसंदीदा श्रेणियाँ',
  );
  String get designerComingSoonTitle => _pick(
    en: 'Quote Designer Coming Next',
    bn: 'উক্তি ডিজাইনার আসছে পরবর্তী ধাপে',
    hi: 'कोट्स डिज़ाइनर अगले चरण में आ रहा है',
  );
  String get designerComingSoonBody => _pick(
    en: 'This quote has been saved as a local draft. The full status image designer will be enabled in the next DailyVibe phase.',
    bn: 'এই উক্তিটি স্থানীয় ড্রাফট হিসেবে সংরক্ষিত হয়েছে। পূর্ণ স্ট্যাটাস ইমেজ ডিজাইনার পরবর্তী ধাপে চালু হবে।',
    hi: 'यह विचार स्थानीय ड्राफ़्ट के रूप में सहेजा गया है। पूरा स्टेटस इमेज डिज़ाइनर अगले चरण में उपलब्ध होगा।',
  );
  String get aiComingSoonTitle => _pick(
    en: 'AI Quote Generator Coming Next',
    bn: 'AI উক্তি জেনারেটর আসছে পরবর্তী ধাপে',
    hi: 'AI विचार जनरेटर अगले चरण में आ रहा है',
  );
  String get aiComingSoonBody => _pick(
    en: 'Ordinary quote browsing never uses AI credits. Custom AI quote generation is not enabled yet and no credits will be charged.',
    bn: 'সাধারণ উক্তি ব্রাউজ করতে কখনোই AI ক্রেডিট খরচ হয় না। কাস্টম AI উক্তি তৈরি এখনো চালু হয়নি।',
    hi: 'सामान्य विचार ब्राउज़ करने में AI क्रेडिट खर्च नहीं होते। कस्टम AI जनरेशन अभी चालू नहीं है।',
  );
  String get preferencesTooltip =>
      _pick(en: 'Preferences', bn: 'পছন্দসমূহ', hi: 'प्राथमिकताएँ');
  String get unattributedLabel => _pick(
    en: 'DailyVibe Collection',
    bn: 'DailyVibe সংগ্রহ',
    hi: 'DailyVibe संग्रह',
  );

  String reportReasonLabel(QuoteReportReason reason) => switch (reason) {
    QuoteReportReason.inappropriate => _pick(
      en: 'Inappropriate',
      bn: 'অনুপযুক্ত',
      hi: 'अनुचित',
    ),
    QuoteReportReason.misattributed => _pick(
      en: 'Misattributed',
      bn: 'ভুল উৎস',
      hi: 'गलत श्रेय',
    ),
    QuoteReportReason.spam => _pick(en: 'Spam', bn: 'স্প্যাম', hi: 'स्पैम'),
    QuoteReportReason.offensive => _pick(
      en: 'Offensive',
      bn: 'আপত্তিকর',
      hi: 'आपत्तिजनक',
    ),
    QuoteReportReason.copyright => _pick(
      en: 'Copyright',
      bn: 'কপিরাইট',
      hi: 'कॉपीराइट',
    ),
    QuoteReportReason.other => _pick(en: 'Other', bn: 'অন্যান্য', hi: 'अन्य'),
  };
}
