import 'package:flutter_test/flutter_test.dart';
import 'package:wuxia/util/app_routes.dart';

void main() {
  group('open/<base64url> route', () {
    // Encoded by the browser extension's base64Url() (extension/background.js).
    const fromExtension = {
      'aHR0cHM6Ly9yb2xpYXNjYW4uY29tL21hbmdhL2FyY2htYWdlLXRyYW5zY2VuZGluZy10aHJvdWdoLXJlZ3Jlc3Npb24v':
          'https://roliascan.com/manga/archmage-transcending-through-regression/',
      'aHR0cHM6Ly9lem1hbmdhLm9yZy9zZXJpZXMvYT94PTEmeT0lMkYjZnJhZw': 'https://ezmanga.org/series/a?x=1&y=%2F#frag',
      'aHR0cHM6Ly_kvovjgYguanAv5ryr55S7LzE': 'https://例え.jp/漫画/1',
    };

    test('decodes what the extension encodes', () {
      fromExtension.forEach((encoded, url) {
        expect(matchOpenUrlRoute('open/$encoded'), url);
        expect(openUrlRouteName(url), 'open/$encoded');
      });
    });

    test('accepts a leading slash', () {
      expect(matchOpenUrlRoute('/${openUrlRouteName('https://example.com/manga/x')}'), 'https://example.com/manga/x');
    });

    test('keeps percent-escapes in the URL as they are', () {
      const url = 'https://example.com/manga/a%20b?q=%25';
      expect(matchOpenUrlRoute(openUrlRouteName(url)), url);
    });

    test('rejects anything but http(s) URLs', () {
      for (final url in ['javascript:alert(1)', 'file:///etc/passwd', 'ftp://example.com/x', 'https:no-host', 'not a url']) {
        expect(matchOpenUrlRoute(openUrlRouteName(url)), isNull, reason: url);
      }
    });

    test('rejects malformed routes', () {
      for (final route in ['open/', 'open/not+base64', 'open/a', 'open/aHR0cHM6Ly9leGFtcGxlLmNvbQ/extra', 'manga/1']) {
        expect(matchOpenUrlRoute(route), isNull, reason: route);
      }
    });
  });
}
