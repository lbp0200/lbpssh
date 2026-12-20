import 'package:flutter_test/flutter_test.dart';
import 'package:kterm/kterm.dart';

import 'package:lbp_ssh/domain/services/hyperlink_resolver.dart';

void main() {
  group('resolveHyperlinkAt', () {
    late Terminal terminal;

    setUp(() {
      terminal = Terminal(maxLines: 200);
      terminal.resize(80, 24);
    });

    test(
      'Given OSC 8 hyperlink written, When resolving its cell, Then returns the URI',
      () {
        terminal.write('\x1b]8;;https://example.com\x1b\\link\x1b]8;;\x1b\\');

        final uri = resolveHyperlinkAt(terminal, const CellOffset(0, 0));

        expect(uri, 'https://example.com');
      },
    );

    test(
      'Given cell without hyperlink, When resolving it, Then returns null',
      () {
        terminal.write('plain text');

        expect(resolveHyperlinkAt(terminal, const CellOffset(0, 0)), isNull);
      },
    );

    test(
      'Given out-of-range coordinates, When resolving, Then returns null without throwing',
      () {
        terminal.write('hello');

        expect(resolveHyperlinkAt(terminal, const CellOffset(-1, 0)), isNull);
        expect(resolveHyperlinkAt(terminal, const CellOffset(0, -1)), isNull);
        expect(resolveHyperlinkAt(terminal, const CellOffset(999, 0)), isNull);
        expect(
          resolveHyperlinkAt(terminal, const CellOffset(0, 99999)),
          isNull,
        );
      },
    );
  });

  group('isAllowedHyperlinkScheme', () {
    test('Given http or https, When checked, Then allowed', () {
      expect(isAllowedHyperlinkScheme('http://example.com'), isTrue);
      expect(isAllowedHyperlinkScheme('https://example.com/a?b=c'), isTrue);
      expect(isAllowedHyperlinkScheme('HTTPS://EXAMPLE.COM'), isTrue);
    });

    test('Given mailto, When checked, Then allowed', () {
      expect(isAllowedHyperlinkScheme('mailto:user@example.com'), isTrue);
    });

    test(
      'Given dangerous or unsupported schemes, When checked, Then rejected',
      () {
        expect(isAllowedHyperlinkScheme('file:///etc/passwd'), isFalse);
        expect(isAllowedHyperlinkScheme('javascript:alert(1)'), isFalse);
        expect(isAllowedHyperlinkScheme('ftp://example.com'), isFalse);
        expect(isAllowedHyperlinkScheme('ssh://host'), isFalse);
      },
    );

    test('Given relative or malformed URI, When checked, Then rejected', () {
      expect(isAllowedHyperlinkScheme('not a uri'), isFalse);
      expect(isAllowedHyperlinkScheme('/local/path'), isFalse);
      expect(isAllowedHyperlinkScheme(''), isFalse);
    });
  });
}
