/// Redacts a sensitive value from a log string.
typedef LogRedactor = String Function(String value);

final RegExp _emailPattern = RegExp(
  r'\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b',
  caseSensitive: false,
);
final RegExp _phonePattern = RegExp(
  r'(?<!\w)(?:\+?\d[\d\s()./-]{6,}\d)(?!\w)',
);

/// Best-effort redaction for common email and phone-number formats.
String redactSensitiveData(String value) {
  return value
      .replaceAll(_emailPattern, '[REDACTED_EMAIL]')
      .replaceAll(_phonePattern, '[REDACTED_PHONE]');
}
