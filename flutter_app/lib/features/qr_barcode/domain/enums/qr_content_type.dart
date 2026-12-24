/// Extensible QR content types supported by the TechHub+ QR & Barcode foundation.
enum QrContentType {
  plainText('Plain text', 'Text note or arbitrary string'),
  websiteUrl('Website URL', 'HTTP/HTTPS web link'),
  wifi('Wi-Fi', 'Wireless network credentials'),
  vCard('Contact / vCard', 'Shareable contact card (vCard 3.0)'),
  phone('Phone number', 'Direct dial tel: link'),
  email('Email', 'Pre-filled mailto: link'),
  sms('SMS', 'Pre-filled text message'),
  geoLocation('Location', 'Geographic coordinates (geo:)'),
  calendarEvent('Calendar event', 'iCalendar VEVENT entry'),
  upiPayment('UPI payment', 'NPCI upi://pay payment link'),
  businessInfo('Business info', 'Company contact & website card'),
  socialProfile('Social profile', 'Social media profile URL');

  const QrContentType(this.label, this.description);

  final String label;
  final String description;

  static QrContentType fromName(String? raw) {
    if (raw == null || raw.isEmpty) return QrContentType.plainText;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return QrContentType.plainText;
  }
}
