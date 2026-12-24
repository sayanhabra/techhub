/// Supported DailyVibe content languages.
enum QuoteLanguage {
  en('en', 'English'),
  bn('bn', 'বাংলা'),
  hi('hi', 'हिन्दी');

  const QuoteLanguage(this.code, this.nativeLabel);

  final String code;
  final String nativeLabel;

  static QuoteLanguage fromCode(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final lang in values) {
      if (lang.code == normalized) return lang;
    }
    return QuoteLanguage.en;
  }
}

/// Supported editorial tones for DailyVibe quotes.
enum QuoteTone {
  warm('warm', 'Warm'),
  inspiring('inspiring', 'Inspiring'),
  reflective('reflective', 'Reflective'),
  bold('bold', 'Bold'),
  calm('calm', 'Calm'),
  emotional('emotional', 'Emotional'),
  humorous('humorous', 'Humorous');

  const QuoteTone(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static QuoteTone fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final tone in values) {
      if (tone.apiValue == normalized) return tone;
    }
    return QuoteTone.inspiring;
  }
}

/// Source attribution type distinguishing seed, editorial, and AI content.
enum QuoteSourceType {
  seed('seed'),
  editorial('editorial'),
  aiGenerated('ai_generated'),
  community('community');

  const QuoteSourceType(this.apiValue);

  final String apiValue;

  static QuoteSourceType fromApi(String? raw) {
    for (final v in values) {
      if (v.apiValue == raw) return v;
    }
    return QuoteSourceType.seed;
  }
}

enum QuotePublicationStatus {
  draft('draft'),
  published('published'),
  archived('archived'),
  flagged('flagged');

  const QuotePublicationStatus(this.apiValue);

  final String apiValue;

  static QuotePublicationStatus fromApi(String? raw) {
    for (final v in values) {
      if (v.apiValue == raw) return v;
    }
    return QuotePublicationStatus.published;
  }
}

enum QuoteReportReason {
  inappropriate('inappropriate', 'Inappropriate'),
  misattributed('misattributed', 'Misattributed'),
  spam('spam', 'Spam'),
  offensive('offensive', 'Offensive'),
  copyright('copyright', 'Copyright'),
  other('other', 'Other');

  const QuoteReportReason(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

/// Canonical 10 MVP quote categories matching the DailyVibe product spec.
enum QuoteCategorySlug {
  love('love', 'Love'),
  life('life', 'Life'),
  motivation('motivation', 'Motivation'),
  friendship('friendship', 'Friendship'),
  sadEmotional('sad-emotional', 'Sad/Emotional'),
  success('success', 'Success'),
  selfLove('self-love', 'Self-love'),
  attitude('attitude', 'Attitude'),
  family('family', 'Family'),
  happiness('happiness', 'Happiness');

  const QuoteCategorySlug(this.slug, this.defaultLabel);

  final String slug;
  final String defaultLabel;
}
