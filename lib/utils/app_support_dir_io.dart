import 'dart:io';

/// 纯 Dart 实现（非 Flutter 环境，例如 `bin/lbpssh_tui.dart`）。
///
/// 目录约定尽量与 path_provider 保持一致，避免同一台机器上 GUI 与 TUI
/// 读写到不同的配置目录：
/// - Linux: `$XDG_DATA_HOME` 或 `~/.local/share`
/// - macOS: `~/Library/Application Support`
/// - Windows: `%APPDATA%`
Future<Directory> getApplicationSupportDirectory() async {
  final env = Platform.environment;
  String base;
  if (Platform.isWindows) {
    base = env['APPDATA'] ?? '${env['USERPROFILE'] ?? '.'}\\AppData\\Roaming';
  } else if (Platform.isMacOS) {
    base = '${env['HOME'] ?? '.'}/Library/Application Support';
  } else {
    base = env['XDG_DATA_HOME'] ?? '${env['HOME'] ?? '.'}/.local/share';
  }
  return Directory(base);
}
