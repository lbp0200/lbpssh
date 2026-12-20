/// 应用支持目录解析。
///
/// 条件导出：Flutter 环境（`dart.library.ui` 可用）走 `path_provider`，
/// 纯 Dart 环境（TUI / CLI）走基于环境变量的实现。
/// 这样 `ConnectionRepository` / `EncryptionUtil` 等数据层与加密代码
/// 不会在编译期拉入 `dart:ui`，TUI 才能在 VM 上运行。

library;

export 'app_support_dir_io.dart'
    if (dart.library.ui) 'app_support_dir_flutter.dart';
