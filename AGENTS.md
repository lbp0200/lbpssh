# AGENTS.md - Development Guidelines for lbpSSH

This document provides guidelines and commands for agentic coding agents working in the lbpSSH Flutter project.

## Project Overview

lbpSSH is a cross-platform SSH terminal manager built with Flutter for Windows, Linux, and macOS. It manages SSH connections with multiple authentication methods, supports jump/bastion hosts, and syncs configurations to GitHub Gist/Repository or Gitee. Desktop only — no mobile platform support.

**Key dependencies:**
- **SSH**: dartssh2
- **Terminal**: kterm, flutter_pty
- **State**: flutter_riverpod
- **Networking**: dio
- **Encryption**: encrypt

## Project Structure

```
lib/
├── main.dart              # App entry point, DI setup via ProviderScope
├── core/                  # Constants, theme configuration
├── data/                  # Models (JSON-serializable), repositories
├── domain/                # Services, use cases
├── presentation/          # Screens, widgets, Riverpod providers
└── utils/                 # Utilities (encryption, etc.)
test/                      # Test files
```

## Commands

| Task | Command |
|------|---------|
| Install deps | `flutter pub get` |
| Analyze | `flutter analyze --no-fatal-infos` |
| Format | `dart format .` |
| Test (all) | `flutter test` |
| Test (single) | `flutter test test/models/ssh_connection_test.dart` |
| Test (by name) | `flutter test --name="SshConnection"` |
| Generate | `dart run build_runner build --delete-conflicting-outputs` |
| Build | `flutter build macos --debug` (also `linux`, `windows`) |
| Run | `flutter run -d macos` (also `linux`, `windows`) |
| Clean | `flutter clean` |

**Workflow:** make changes → `flutter analyze` → run relevant tests → code generation if needed → build.

## Code Style Guidelines

### Import Organization
1. Dart/Flutter imports (alphabetical)
2. Third-party package imports (alphabetical)
3. Project imports with relative paths (alphabetical)

```dart
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../../data/models/ssh_connection.dart';
import '../providers/connection_provider.dart';
```

### Naming Conventions
- Files: `snake_case.dart`
- Classes: `PascalCase`
- Variables/Methods: `camelCase`
- Constants: `SCREAMING_SNAKE_CASE`
- Private members: Leading underscore (`_privateMethod`)

### Type Guidelines
- Always specify return types for methods
- Use `final` by default, `var` only when necessary
- Prefer concrete types over `dynamic`
- Use `required` for required named parameters

### Model Pattern
Models use `@JsonSerializable()` with `part '*.g.dart'` and include:
- `copyWith()` method
- `fromJson()` and `toJson()` factories

### Widget Guidelines
- Use `const` constructors when possible
- Extract widgets >100 lines to separate files
- Always specify `Key` parameter
- Break long widgets into smaller components

### Error Handling
- Use try-catch for async operations
- Check `mounted`/`context.mounted` in async callbacks
- Provide user-friendly error messages
- Log errors appropriately (avoid sensitive data)

## State Management (Riverpod)

State is managed with `flutter_riverpod` and `riverpod_annotation`:
- Wrap widget tree with `ProviderScope` in `main.dart`
- Use `ConsumerWidget` or `Consumer` to access providers
- Use `ref.watch()` for reactive access, `ref.read()` for one-shot
- Use `@riverpod` annotation for providers
- Use `StateNotifierProvider` / `NotifierProvider` for complex state

## Testing Guidelines

- Unit tests: `test/models/`, `test/utils/`, `test/repositories/`
- Widget tests: `test/widgets/`
- Naming: `*_test.dart`
- Group tests by functionality with `group()`
- Mock external dependencies

## Critical Rules

1. **Never commit secrets** (passwords, tokens, keys) in code
2. **Always run `flutter analyze`** before committing
3. **Test on multiple platforms** before pushing
4. **Follow Material Design** guidelines for UI
5. **Use consistent code formatting** (`dart format .`)
6. **Sensitive data** encrypted with user-provided master password

## Development Notes

- Flutter 3.10.7+ required
- Configuration stored in local JSON file (`~/.config/lbpSSH/ssh_connections.json` on Linux)

## Release Process

```bash
# 1. Update version in pubspec.yaml
# 2. Commit: git add pubspec.yaml && git commit -m "release: bump version to X.Y.Z"
# 3. Tag: git tag vX.Y.Z
# 4. Push: git push && git push origin vX.Y.Z
```

## Homebrew

- **Tap**: `lbp0200/homebrew-lbpssh-tap`
- **Install**: `brew install lbp0200/homebrew-lbpssh-tap/lbpssh`
- **CI**: GitHub Actions (`ci.yml`) 在打 tag 发版时自动更新 cask 的 version 和 sha256
- **本地 cask 目录**: `homebrew/Casks/`（用于开发测试）

## Debugging

### Flutter DevTools via WebSocket

Flutter DevTools browser UI requires a Chrome extension. Instead, connect directly to the VM Service WebSocket:

```bash
# 1. Run the app and get the VM Service URL from output:
flutter run -d macos
# Look for: "A Dart VM Service on macOS is available at: http://127.0.0.1:XXXXX/..."

# 2. Connect via Python WebSocket (see memory: flutter_devtools_websocket.md)
```

常用 `ext.flutter.*` 方法：

| 方法 | 用途 |
|------|------|
| `ext.flutter.debugDumpApp` | 获取完整 widget tree |
| `ext.flutter.debugDumpRenderTree` | 获取 renderObject tree（输出很大，建议用 HTTP 方式） |
| `ext.flutter.isWidgetTreeReady` | 检查 widget tree 是否就绪 |
| `ext.flutter.didSendFirstFrameEvent` | 检查首帧是否已发送 |
| `ext.flutter.inspector.getDetailsSubtree` | 获取某节点的完整子树 |

注意：
- WebSocket 单帧约 1MB 限制，`debugDumpRenderTree` 需改用 HTTP
- App 暂停时部分方法会 NPE，需先 resume
- isolateId 每次运行都不同，需动态获取

## Kitty Protocol References

- **Kitty 协议文档**: `/Users/lbp/Projects/KittyProtocol/docs/kitty/docs`
- **Kitty 协议 Dart 实现源码**: `/Users/lbp/Projects/KittyProtocol`
- **kterm 终端控件源码**: `/Users/lbp/Projects/kterm.dart`