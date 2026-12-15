import 'package:flutter_test/flutter_test.dart';
import 'package:lbp_ssh/data/models/file_item.dart';

void main() {
  group('FileItem', () {
    test(
      'Given required fields, When creating FileItem, Then all fields are set correctly',
      () {
        final item = FileItem(
          name: 'test.txt',
          path: '/home/user/test.txt',
          isDirectory: false,
        );

        expect(item.name, 'test.txt');
        expect(item.path, '/home/user/test.txt');
        expect(item.isDirectory, isFalse);
        expect(item.size, 0);
        expect(item.modified, isNull);
        expect(item.permissions, '');
      },
    );

    test(
      'Given directory, When creating FileItem, Then isDirectory is true',
      () {
        final item = FileItem(
          name: 'folder',
          path: '/home/user/folder',
          isDirectory: true,
        );

        expect(item.isDirectory, isTrue);
      },
    );

    test(
      'Given all fields, When creating FileItem, Then all fields are stored',
      () {
        final now = DateTime(2025, 7, 11, 10, 30);
        final item = FileItem(
          name: 'script.sh',
          path: '/tmp/script.sh',
          isDirectory: false,
          size: 4096,
          modified: now,
          permissions: 'rwxr-xr-x',
        );

        expect(item.name, 'script.sh');
        expect(item.path, '/tmp/script.sh');
        expect(item.isDirectory, isFalse);
        expect(item.size, 4096);
        expect(item.modified, now);
        expect(item.permissions, 'rwxr-xr-x');
      },
    );

    test(
      'Given an item, When copyWith changes name, Then other fields are preserved',
      () {
        final item = FileItem(
          name: 'old.txt',
          path: '/home/user/old.txt',
          isDirectory: false,
          size: 100,
          permissions: 'rw-r--r--',
        );

        final copy = item.copyWith(name: 'new.txt');

        expect(copy.name, 'new.txt');
        expect(copy.path, '/home/user/old.txt');
        expect(copy.isDirectory, isFalse);
        expect(copy.size, 100);
        expect(copy.permissions, 'rw-r--r--');
        expect(item, isNot(copy));
      },
    );

    test(
      'Given two items with same fields, When comparing with ==, Then they are equal',
      () {
        final now = DateTime(2025, 7, 11, 10, 30);
        final a = FileItem(
          name: 'same.txt',
          path: '/tmp/same.txt',
          isDirectory: false,
          size: 42,
          modified: now,
          permissions: 'rw-r--r--',
        );
        final b = FileItem(
          name: 'same.txt',
          path: '/tmp/same.txt',
          isDirectory: false,
          size: 42,
          modified: now,
          permissions: 'rw-r--r--',
        );

        expect(a, equals(b));
        expect(a.hashCode, equals(b.hashCode));
      },
    );

    test(
      'Given two items with different fields, When comparing with ==, Then they are not equal',
      () {
        final a = FileItem(name: 'a.txt', path: '/a.txt', isDirectory: false);
        final b = FileItem(name: 'b.txt', path: '/b.txt', isDirectory: false);

        expect(a, isNot(equals(b)));
      },
    );
  });
}
