import 'package:flutter_test/flutter_test.dart';

import 'package:lbp_ssh/domain/services/shell_integration_parser.dart';

void main() {
  group('parseShellIntegration', () {
    test(
      'Given A/B/C marks, When parsed, Then maps to prompt/command marks',
      () {
        expect(
          parseShellIntegration(['A'])!.mark,
          ShellIntegrationMark.promptStart,
        );
        expect(
          parseShellIntegration(['B'])!.mark,
          ShellIntegrationMark.promptEnd,
        );
        expect(
          parseShellIntegration(['C'])!.mark,
          ShellIntegrationMark.commandStart,
        );
      },
    );

    test(
      'Given D with exit code positionally, When parsed, Then exitCode set',
      () {
        final event = parseShellIntegration(['D', '0'])!;

        expect(event.mark, ShellIntegrationMark.commandEnd);
        expect(event.exitCode, 0);
      },
    );

    test(
      'Given D with exit= and cmd=, When parsed, Then both are extracted',
      () {
        final event = parseShellIntegration(['D', 'exit=2', 'cmd=ls -la'])!;

        expect(event.exitCode, 2);
        expect(event.command, 'ls -la');
      },
    );

    test('Given lowercase mark, When parsed, Then still recognized', () {
      expect(
        parseShellIntegration(['a'])!.mark,
        ShellIntegrationMark.promptStart,
      );
    });

    test('Given empty or unknown mark, When parsed, Then returns null', () {
      expect(parseShellIntegration([]), isNull);
      expect(parseShellIntegration(['Z']), isNull);
      expect(parseShellIntegration(['']), isNull);
    });

    test(
      'Given D with non-numeric exit, When parsed, Then exitCode is null',
      () {
        final event = parseShellIntegration(['D', 'oops'])!;

        expect(event.mark, ShellIntegrationMark.commandEnd);
        expect(event.exitCode, isNull);
      },
    );
  });

  group('parseWorkingDirectoryOsc7', () {
    test('Given file:// URI, When parsed, Then path is decoded', () {
      expect(parseWorkingDirectoryOsc7('file://host/Users/me'), '/Users/me');
      expect(
        parseWorkingDirectoryOsc7('file://host/tmp/my%20dir'),
        '/tmp/my dir',
      );
    });

    test('Given plain absolute path, When parsed, Then returned as-is', () {
      expect(parseWorkingDirectoryOsc7('/var/log'), '/var/log');
    });

    test('Given empty or non-absolute value, When parsed, Then null', () {
      expect(parseWorkingDirectoryOsc7(''), isNull);
      expect(parseWorkingDirectoryOsc7('   '), isNull);
      expect(parseWorkingDirectoryOsc7('relative/path'), isNull);
    });

    test('Given file:// without path, When parsed, Then null', () {
      expect(parseWorkingDirectoryOsc7('file://host'), isNull);
    });
  });

  group('parseCwdFromShellIntegration', () {
    test('Given cwd= argument, When parsed, Then returns decoded path', () {
      expect(
        parseCwdFromShellIntegration(['D', 'cwd=%2Ftmp%2Fdir']),
        '/tmp/dir',
      );
    });

    test('Given no cwd= argument, When parsed, Then returns null', () {
      expect(parseCwdFromShellIntegration(['D', 'exit=0']), isNull);
    });

    test('Given empty cwd=, When parsed, Then returns null', () {
      expect(parseCwdFromShellIntegration(['cwd=']), isNull);
    });
  });

  group('decodePathComponent', () {
    test(
      'Given malformed percent encoding, When decoded, Then returns input',
      () {
        expect(decodePathComponent('%E0%A4%A'), '%E0%A4%A');
      },
    );

    test('Given valid encoding, When decoded, Then decodes', () {
      expect(decodePathComponent('a%20b'), 'a b');
    });
  });
}
