import 'package:kterm/kterm.dart';

/// 解析终端缓冲区某个单元格上的 OSC 8 超链接 URI。
///
/// kterm 在解析 `ESC ] 8 ; params ; uri ST` 时会把 URI 登记在
/// `Terminal.hyperlinks` 中，并把 id 写到单元格的 hyperlinkId 上。
/// [offset] 是 `TerminalView.onTapUp` 给出的绝对缓冲区坐标
/// （行号含回滚区，列号为 0 起始）。
///
/// 越界或该单元格没有超链接时返回 null。
String? resolveHyperlinkAt(Terminal terminal, CellOffset offset) {
  final buffer = terminal.buffer;
  final lines = buffer.lines;
  if (offset.y < 0 || offset.y >= lines.length) return null;

  final line = lines[offset.y];
  if (offset.x < 0 || offset.x >= line.length) return null;

  final hyperlinkId = line.getHyperlinkId(offset.x);
  if (hyperlinkId == 0) return null;

  return terminal.getHyperlinkUri(hyperlinkId);
}

/// 允许通过点击打开的超链接协议白名单。
///
/// 终端输出由远端程序控制，若不加限制，恶意程序可以输出
/// `file://`、`javascript:` 等 URI 诱导用户点击后执行本地动作。
bool isAllowedHyperlinkScheme(String uri) {
  final parsed = Uri.tryParse(uri);
  if (parsed == null || !parsed.hasScheme) return false;
  switch (parsed.scheme.toLowerCase()) {
    case 'http':
    case 'https':
    case 'mailto':
      return true;
    default:
      return false;
  }
}
