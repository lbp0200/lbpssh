/// 日志输出抽象：Flutter 环境用 `debugPrint`，纯 Dart 环境回落到 `print`。
///
/// 单独抽出是为了让数据层 / 加密工具不直接依赖 `package:flutter/foundation.dart`
/// （它会间接引入 `dart:ui`，导致 TUI 无法在 Dart VM 运行）。

library;

export 'app_log_io.dart' if (dart.library.ui) 'app_log_flutter.dart';
