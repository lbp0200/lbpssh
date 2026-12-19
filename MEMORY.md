# lbpSSH Project Memory

## Release Process
```bash
# 1. Update version in pubspec.yaml (also bump AppConstants.appVersion in lib/core/constants/app_constants.dart)
# 2. Commit: git add pubspec.yaml && git commit -m "release: bump version to X.Y.Z"
# 3. Tag: git tag vX.Y.Z
# 4. Push: git push && git push origin vX.Y.Z
# 5. CI handles: build, release, Homebrew cask update
```

## Changelog
- `.github/workflows/changelog.yml` auto-generates CHANGELOG.md on push to main using `git log <prev_tag>..HEAD --no-merges`
- The workflow commits as `github-actions[bot]`, so `git pull --rebase` before pushing

## State Management
- flutter_riverpod (migrated from provider); plain `Notifier`/`NotifierProvider`, no `riverpod_annotation` codegen

## Platform Support
- macOS, Linux, Windows (Flutter desktop)
- TUI mode: `lib/tui/` + `bin/lbpssh_tui.dart` (utopia_tui) — experimental and currently NOT runnable
  (`dart run bin/lbpssh_tui.dart` fails: `ConnectionRepository` imports Flutter/`dart:ui`)

## Key Dependencies
- dartssh2 — SSH protocol (sessions, SFTP, port forwarding)
- kterm — terminal emulator
- flutter_riverpod — state management
- pointycastle — AES encryption for stored credentials
- sentry — error tracking (DSN via `--dart-define=SENTRY_DSN=`)
- utopia_tui — TUI rendering (experimental)
