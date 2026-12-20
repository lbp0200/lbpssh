/// Shell 集成（OSC 133）与工作目录（OSC 7）的解析工具。
///
/// 终端本身只负责显示；解析成结构化事件后由 [TerminalSession] 消费。
/// 之所以单独抽成纯函数：这些序列来自远端 shell，格式多样且容易带
/// 异常参数，集中在一处解析便于写单元测试覆盖边界情况。
library;

/// OSC 133 的标记类型。
enum ShellIntegrationMark {
  /// 命令输出结束 / 提示符开始（A）。
  promptStart,

  /// 提示符结束，用户开始输入（B）。
  promptEnd,

  /// 命令开始执行（C）。
  commandStart,

  /// 命令执行结束，附带退出码（D）。
  commandEnd,
}

/// 一次 OSC 133 事件的解析结果。
class ShellIntegrationEvent {
  const ShellIntegrationEvent({
    required this.mark,
    this.exitCode,
    this.command,
  });

  final ShellIntegrationMark mark;
  final int? exitCode;
  final String? command;

  @override
  String toString() =>
      'ShellIntegrationEvent(mark: $mark, exitCode: $exitCode, command: $command)';
}

/// 解析 OSC 133 的 payload（`args` 为分号切分后的参数）。
///
/// 例：
/// - `['A']` → promptStart
/// - `['B']` → promptEnd
/// - `['C']` → commandStart
/// - `['D', '0']` → commandEnd, exitCode 0
/// - `['D', '1', 'cmd=ls -la']` → commandEnd, exitCode 1, command `ls -la`
///
/// 无法识别时返回 null（不抛异常，远端输出不可信）。
ShellIntegrationEvent? parseShellIntegration(List<String> args) {
  if (args.isEmpty) return null;
  final mark = args.first.trim().toUpperCase();
  switch (mark) {
    case 'A':
      return const ShellIntegrationEvent(
        mark: ShellIntegrationMark.promptStart,
      );
    case 'B':
      return const ShellIntegrationEvent(mark: ShellIntegrationMark.promptEnd);
    case 'C':
      return const ShellIntegrationEvent(
        mark: ShellIntegrationMark.commandStart,
      );
    case 'D':
      int? exitCode;
      String? command;
      for (final arg in args.skip(1)) {
        final trimmed = arg.trim();
        if (trimmed.isEmpty) continue;
        if (trimmed.startsWith('exit=')) {
          exitCode = int.tryParse(trimmed.substring(5));
        } else if (trimmed.startsWith('cmd=')) {
          command = trimmed.substring(4);
        } else {
          exitCode ??= int.tryParse(trimmed);
        }
      }
      return ShellIntegrationEvent(
        mark: ShellIntegrationMark.commandEnd,
        exitCode: exitCode,
        command: command,
      );
    default:
      return null;
  }
}

/// 解析 OSC 7 的工作目录（`file://host/path` 或直接 `/path`）。
///
/// 返回解码后的路径；无法解析时返回 null。
String? parseWorkingDirectoryOsc7(String raw) {
  final value = raw.trim();
  if (value.isEmpty) return null;
  if (value.startsWith('file://')) {
    final uri = Uri.tryParse(value);
    if (uri == null) return null;
    try {
      // `file://host` 没有路径段，Uri.path 会是 "/" —— 视为无效。
      if (uri.pathSegments.isEmpty) return null;
      return Uri.decodeComponent(uri.path);
    } catch (_) {
      return null;
    }
  }
  // 部分 shell 直接发路径，不做 file:// 包装
  if (value.startsWith('/')) return value;
  return null;
}

/// 从 OSC 133;D 的参数里提取 `cwd=`（部分 shell 集成扩展会带上）。
String? parseCwdFromShellIntegration(List<String> args) {
  for (final arg in args) {
    final trimmed = arg.trim();
    if (trimmed.startsWith('cwd=')) {
      final raw = trimmed.substring(4);
      if (raw.isEmpty) return null;
      try {
        return Uri.decodeComponent(raw);
      } catch (_) {
        return raw;
      }
    }
  }
  return null;
}

/// 解码 `file://` URI 里的百分号编码（供测试与调用方复用）。
String decodePathComponent(String path) {
  try {
    return Uri.decodeComponent(path);
  } catch (_) {
    return path;
  }
}
