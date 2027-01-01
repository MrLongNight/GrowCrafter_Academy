import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/data/logging/log_redactor.dart';

void main() {
  group('redactSensitiveData privacy boundaries', () {
    test('masks bearer tokens and credential assignments', () {
      final result = redactSensitiveData(
        'Authorization: Bearer eyJhbGciOi.test-token '
        'api_key=sk_live_123 secret:top-secret password=hunter2',
      );

      expect(result, contains('Bearer [REDACTED_TOKEN]'));
      expect(result, contains('api_key=[REDACTED_SECRET]'));
      expect(result, contains('secret: [REDACTED_SECRET]'));
      expect(result, contains('password=[REDACTED_SECRET]'));
      expect(result, isNot(contains('eyJhbGciOi.test-token')));
      expect(result, isNot(contains('sk_live_123')));
      expect(result, isNot(contains('top-secret')));
      expect(result, isNot(contains('hunter2')));
    });

    test('masks user names in Unix and Windows home paths', () {
      final result = redactSensitiveData(
        'read failed at /home/alice/private/config.json and '
        r'C:\Users\Bob\AppData\secret.json',
      );

      expect(result, isNot(contains('alice')));
      expect(result, isNot(contains('Bob')));
      expect(result, contains('[REDACTED_USER_PATH]/private/config.json'));
    });

    test('masks email addresses without destroying error context', () {
      final result = redactSensitiveData(
        'StateError: upload failed for alice@example.com; retryable=false',
      );

      expect(result, contains('StateError: upload failed for'));
      expect(result, contains('[REDACTED_EMAIL]'));
      expect(result, contains('retryable=false'));
      expect(result, isNot(contains('alice@example.com')));
    });

    test('leaves ordinary diagnostics and non-secret identifiers intact', () {
      const message = 'FormatException: invalid course_id=course_42 at step 3';
      expect(redactSensitiveData(message), message);
    });
  });
}
