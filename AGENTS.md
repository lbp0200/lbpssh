# AGENTS.md - Development Guidelines for lbpSSH

This document provides guidelines and commands for agentic coding agents working in the lbpSSH Flutter project.

## Project Overview

lbpSSH is a cross-platform SSH terminal manager built with Flutter for Windows, Linux, and macOS. It manages SSH connections with multiple authentication methods, supports jump/bastion hosts and SOCKS5 proxies, and syncs configurations to GitHub Gist. Desktop only — no mobile platform support.

**Key dependencies:**
- **SSH**: dartssh2 (sessions, SFTP, port forwarding)
- **Terminal**: kterm, flutter_pty
- **State**: flutter_riverpod (`NotifierProvider`, no codegen)
- **Networking**: dio
- **Encryption**: pointycastle (AES, local key file)
- **Serialization**: json_annotation + build_runner

## Project Structure

```
lib/
├── main.dart              # App entry point, DI setup via ProviderScope
├── core/                  # Constants, theme (LinearColors / LinearSpacing)
├── data/                  # Models (JSON-serializable), repositories
├── domain/                # models (pure data types) + services (SSH, terminal, SFTP/Kitty, sync, import/export)
├── l10n/                  # Hand-written AppLocalizations + ARB sources
├── presentation/          # providers/ (Riverpod NotifierProvider), screens/, widgets/
├── tui/                   # Experimental TUI screens (runnable, see note below)
└── utils/                 # Utilities (encryption, color, sizes, sentry, validators)
bin/lbpssh_tui.dart        # Experimental TUI entry point (`dart run bin/lbpssh_tui.dart`)
test/                      # Unit / widget / golden / benchmark tests
integration_test/          # Flutter integration tests
docs/                      # Design plans, audits, debug notes
```

> `lib/tui/` + `bin/lbpssh_tui.dart` are experimental and runnable via `dart run bin/lbpssh_tui.dart`
> (the data layer uses conditional exports in `lib/utils/app_support_dir.dart` / `app_log.dart`, so
> `ConnectionRepository` no longer pulls in Flutter/`dart:ui`). Only the
> list/form/ssh-launcher logic is unit-tested.

## Commands

| Task | Command |
|------|---------|
| Install deps | `flutter pub get` |
| Analyze | `flutter analyze --no-fatal-infos` |
| Format | `dart format .` |
| Test (all) | `flutter test` |
| Test (single) | `flutter test test/data/models/ssh_connection_test.dart` |
| Test (by name) | `flutter test --name="SshConnection"` |
| SSH integration tests | `ENABLE_SSH_INTEGRATION_TESTS=1 SSH_TEST_HOST=localhost SSH_TEST_USER=test flutter test` |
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

State is managed with plain `flutter_riverpod` `Notifier` / `NotifierProvider` — **no** `riverpod_annotation` / `@riverpod` codegen:
- Wrap widget tree with `ProviderScope` in `main.dart`; services are injected via `overrides` there
- Use `ConsumerWidget` or `Consumer` to access providers
- Use `ref.watch()` for reactive access, `ref.read()` for one-shot
- Each feature has a `Notifier` subclass plus a `final xxxProvider = NotifierProvider<XxxNotifier, XxxState>(XxxNotifier.new)`
- Services that need test substitution expose a factory `Provider` (e.g. `sshServiceFactoryProvider`, `localTerminalServiceFactoryProvider`)

## Testing Guidelines

- Unit tests: `test/data/models/`, `test/data/repositories/`, `test/domain/services/`, `test/core/`, `test/utils/`, `test/tui/`, `test/l10n/`
- Widget tests: `test/presentation/widgets/`, `test/presentation/providers/`
- Golden tests: `test/golden/` (macOS only) — Benchmarks: `test/benchmarks/` — A11y: `test/a11y/`
- SSH round-trip tests live in `test/integration/` and are skipped unless `ENABLE_SSH_INTEGRATION_TESTS=1`
- Naming: `*_test.dart`; group tests by functionality with `group()`
- Mock external dependencies with `mocktail`

## Critical Rules

1. **Never commit secrets** (passwords, tokens, keys) in code
2. **Always run `flutter analyze`** before committing (zero issues expected)
3. **Test on multiple platforms** before pushing
4. **Follow the Linear design tokens** in `lib/core/theme/app_theme.dart` for UI
5. **Use consistent code formatting** (`dart format .`); CI runs `dart format --set-exit-if-changed .`
6. **Sensitive data** (`password`, `privateKeyContent`, `keyPassphrase`) is AES-encrypted on disk with a random 32-byte key stored next to the config as `encryption.key` — there is no user master password

## Development Notes

- Flutter **3.44.4** is used in CI; `pubspec.lock` pins `dart >=3.12.0`, `flutter >=3.44.0` (pubspec `sdk: ^3.10.7`)
- Configuration is stored in the app support directory (`getApplicationSupportDirectory()/lbpSSH/`)
  - `ssh_connections.json` (sensitive fields encrypted) + `encryption.key`
  - macOS: `~/Library/Application Support/lbpSSH/`
  - Linux: `~/.local/share/<application-id>/lbpSSH/`
  - Windows: `%APPDATA%/<company>/<app>/lbpSSH/`
- `~/.ssh/config` is read-only input for connections using the `sshConfig` auth type
- `shared_preferences` holds app config (`app_config`) and sync config (`sync_settings`)

## Dependencies

- `dartssh2` 4.x drops legacy algorithms (SHA-1 kex, `ssh-rsa`, CBC) by default; direct connections retry once with `legacyFallbackAlgorithms` (`lib/domain/services/ssh_legacy_algorithms.dart`)
- `dependency_overrides` pins the `file_picker` family to exact versions (see comments in `pubspec.yaml`) — do not remove
- `intl` is held at `^0.20.2` (required by `flutter_localizations`); `test` is `any` because `flutter_test` pins `test_api`

## Release Process

```bash
# 1. Update version in pubspec.yaml AND AppConstants.appVersion (lib/core/constants/app_constants.dart)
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