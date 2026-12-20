import 'dart:io';

/// 纯 Dart 环境的日志输出（非 Flutter 环境，例如 TUI）。
void debugPrint(String message, {int? wrapWidth}) {
  stdout.writeln(message);
}
