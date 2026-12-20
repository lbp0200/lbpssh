import 'dart:io';

import 'package:path_provider/path_provider.dart' as path_provider;

/// Flutter 环境实现：委托给 `path_provider` 插件。
Future<Directory> getApplicationSupportDirectory() =>
    path_provider.getApplicationSupportDirectory();
