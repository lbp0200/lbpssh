import 'package:flutter/foundation.dart' as foundation;

/// Flutter 环境日志输出：委托给 `debugPrint`。
void debugPrint(String message, {int? wrapWidth}) {
  foundation.debugPrint(message, wrapWidth: wrapWidth);
}
