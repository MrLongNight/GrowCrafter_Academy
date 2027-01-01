/// Redacts a sensitive value from a log string.
typedef LogRedactor = String Function(String value);

final RegExp _emailPattern = RegExp(
  r'\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b',
  caseSensitive: false,
);
final RegExp _phonePattern = RegExp(r'(?<!\w)(?:\+?\d[\d\s()./-]{6,}\d)(?!\w)');
final RegExp _secretAssignmentPattern = RegExp(
  r'''\b(api[_-]?key|access[_-]?token|refresh[_-]?token|token|secret|password)\b(\s*[:=]\s*)(["']?)[^\s,"']+''',
  caseSensitive: false,
);
final RegExp _bearerPattern = RegExp(
  r'\bBearer\s+[A-Za-z0-9._~+/-]+=*',
  caseSensitive: false,
);
final RegExp _userPathPattern = RegExp(
  r'(?:(?:/Users/|/home/)[^/\s]+|[A-Za-z]:\\Users\\[^\\/\\s]+)',
  caseSensitive: false,
);

/// Best-effort redaction for credentials, personal paths and contact details.
String redactSensitiveData(String value) {
  return value
      .replaceAll(_emailPattern, '[REDACTED_EMAIL]')
      .replaceAll(_phonePattern, '[REDACTED_PHONE]')
      .replaceAll(_bearerPattern, 'Bearer [REDACTED_TOKEN]')
      .replaceAllMapped(_secretAssignmentPattern, (match) {
        final label = match.group(1)!;
        final separator = match.group(2)!;
        final normalized = separator.contains(':') ? ': ' : separator;
        return '$label$normalized[REDACTED_SECRET]';
      })
      .replaceAll(_userPathPattern, '[REDACTED_USER_PATH]');
}
