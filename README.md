# lbpSSH

Cross-platform SSH Terminal Manager

<div align="center">

[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux%20%7C%20macOS-green.svg)](#)
[![Flutter](https://img.shields.io/badge/Flutter-3.44.4+-blue.svg)](#)
[![CI](https://github.com/lbp0200/lbpssh/actions/workflows/ci.yml/badge.svg)](https://github.com/lbp0200/lbpssh/actions/workflows/ci.yml)

[English](README.md) | [中文](README.zh-CN.md)

</div>

---

## Features

- **SSH Connection Management** - Add, edit, delete SSH connections
- **Multiple Authentication Methods** - Password, Private Key, Private Key + Passphrase, `~/.ssh/config` host entries
- **Jump Host Support** - Connect through jump/bastion hosts (direct-tcpip forwarding)
- **SOCKS5 Proxy** - Connect through a SOCKS5 proxy with optional authentication
- **Terminal Emulator** - Full interactive terminal based on kterm (Kitty keyboard protocol, inline images, search bar)
- **Local Terminal** - PTY-backed local shell tab next to SSH sessions
- **Multi-tab Support** - Open several remote and local sessions at once, with a status bar (state, session duration, reconnect)
- **SFTP File Browser** - Browse, upload, download, create folder, delete files on the remote host
- **Drag & Drop Upload** - Drop files onto the terminal to upload them
- **Import / Export** - Export connections to a local JSON file and import them back (with preview, overwrite or prefix mode)
- **Configuration Sync** - Sync connections to a private GitHub Gist
- **Encrypted Storage** - Passwords, private key contents and passphrases are AES-encrypted on disk

---

## Why lbpSSH

| Feature | lbpSSH | Termius | MobaXterm | PuTTY | Tabby |
|---------|--------|---------|-----------|-------|-------|
| **Cross-platform** | ✅ Win/Lin/Mac | ✅ Win/Lin/Mac | ❌ Windows | ❌ Windows | ✅ Win/Lin/Mac |
| **Open Source & Free** | ✅ MIT | ❌ Paid | ❌ Paid | ✅ Free | ✅ Free |
| **Config Sync** | ✅ GitHub Gist | ✅ Termius Cloud | ❌ | ❌ | ❌ |
| **Jump Host** | ✅ | ✅ | ✅ | ❌ | ✅ |
| **Multi-tab** | ✅ | ✅ | ✅ | ❌ | ✅ |
| **Encrypted Storage** | ✅ | ✅ | ✅ | ❌ | ❌ |
| **Import / Export** | ✅ JSON | ✅ | ❌ | ❌ | ❌ |

### Key Advantages

1. **Fully Open Source** - MIT license, completely transparent code

2. **Privacy First** - All sensitive fields encrypted locally; sync target is your own private Gist

3. **Flutter Based** - Modern UI, single codebase multi-platform

---

## Download & Install

### macOS

#### Homebrew (Recommended)

```bash
# Add Homebrew Tap
brew tap lbp0200/homebrew-lbpssh-tap

# Install lbpSSH
brew install --cask lbpssh
```

#### Manual Download

Download `lbpSSH-macos-universal.zip` from [GitHub Releases](https://github.com/lbp0200/lbpssh/releases/latest), unzip and drag `lbpSSH.app` to Applications.

---

### Windows

Download `lbpSSH-windows-x64.zip` from [GitHub Releases](https://github.com/lbp0200/lbpssh/releases/latest) and run `lbpSSH.exe`.

---

### Linux

Download `lbpSSH-linux-x64.zip` from [GitHub Releases](https://github.com/lbp0200/lbpssh/releases/latest) and run:

```bash
cd bundle
chmod +x lbpSSH
./lbpSSH
```

---

## Screenshots

![lbpSSH Terminal](docs/screen/截屏ll.jpg)

---

## Quick Start

### Requirements

- Flutter **3.44.4+** (Dart SDK `^3.12`)
- Desktop platform support (Windows, Linux, macOS)

> The pinned Flutter version in CI (`.github/workflows/ci.yml`) is `3.44.4`.

### Install Dependencies

```bash
flutter pub get
```

### Run Application

```bash
# Windows
flutter run -d windows

# Linux
flutter run -d linux

# macOS
flutter run -d macos
```

### Build for Release

```bash
# Windows
flutter build windows --release

# Linux
flutter build linux --release

# macOS
flutter build macos --release
```

---

## Configuration Sync

Sync SSH config to a private GitHub Gist for multi-device sharing.
Only **GitHub Gist** is supported (the older Gitee Gist support was removed from the codebase).

1. Create a Personal Access Token at [GitHub Settings](https://github.com/settings/tokens/new?scopes=gist) (need `gist` scope)
2. Enter token in sync settings
3. Optionally fill Gist ID (leave blank to auto-create on first upload)
4. Save config, then use "Upload" to sync

Notes:

- **Download** checks for conflicts (same connection id, different version/timestamp) before overwriting local data; conflicts surface as an error dialog.
- When "auto sync" is enabled and an access token is set, a background timer uploads the config every N minutes (interval configurable, default 5). Manual Upload/Download still works at any time.

---

## Usage

### Add SSH Connection

1. Click "Add Connection" button
2. Fill connection info:
   - Connection name
   - Host address and port
   - Username
   - Auth method:
     - Password
     - Private Key
     - Private Key + Passphrase
     - SSH Config (pick a host from `~/.ssh/config`)
3. Optional: Configure jump host, SOCKS5 proxy, notes
4. Click "Save"

### Connection Management

- Click connection to open terminal
- Multi-tab for multiple servers (and local terminals)
- Drag files to terminal to upload
- Search/filter the sidebar connection list
- Status bar under the terminal: connection state, session duration, `user@host`, reconnect button

### Terminal

- Built-in search bar (`Ctrl+F` / `Cmd+F` to open, `F3` / `Cmd+G` for next, `Shift+F3` / `Cmd+Shift+G` for previous)
- Keyboard protocol (Kitty `CSI > 1 u`) can be toggled in Settings → Terminal Settings
- Settings → Terminal Settings: font family/size/weight, letter spacing, line height, padding, colors, local shell path

### File Transfer

lbpSSH browses remote files over SFTP (`dartssh2`), falling back to shell commands (`ls -la`, `mkdir`, `rm`, `rmdir`) when SFTP is unavailable.
Upload and download use the Kitty file transfer protocol (OSC 5113).

> **Note**: Upload/download require a Kitty file-transfer tool on the remote side — lbpSSH probes it with `ki version`

---

## Terminal Protocol Support

### Active in the app

| Feature | Protocol | Where |
|---------|----------|-------|
| File transfer (upload/download) | OSC 5113 | `lib/domain/services/kitty_file_transfer_service.dart` + SFTP browser |
| Clipboard read/write | OSC 52 | `lib/domain/services/terminal_service.dart` |
| Desktop notifications | OSC 99 / OSC 777 | kterm → `TerminalSession.notificationStream` → in-app snackbar |
| Inline images (Kitty graphics) | APC `G` (`ESC _ G … ST`) | kterm `GraphicsManager` + `lib/presentation/widgets/graphics_overlay.dart` |
| Keyboard protocol | Kitty `CSI > 1 u` | kterm `setKittyMode` (toggled by Terminal Settings) |
| Terminal search | kterm search bar | `TerminalView(showSearchBar: true)` |
| Hyperlinks (click to open) | OSC 8 | kterm → `lib/domain/services/hyperlink_resolver.dart` → `url_launcher` (http/https/mailto only) |
| Shell integration | OSC 133 | kterm `onPrivateOSC` → `lib/domain/services/shell_integration_parser.dart` → `TerminalSession.shellIntegrationStream` |
| Working directory tracking | OSC 7 | kterm `onPrivateOSC` → `TerminalSession.workingDirectory` |

### Parsed by kterm but not wired into the UI

- Window title (OSC 0/1/2) — kterm exposes `onTitleChange`; the app does not subscribe

### Kitty services

Only the file-transfer stack is kept in `lib/domain/services/`:
`kitty_file_transfer_service.dart`, `kitty_file_transfer_encoder.dart`,
`kitty_file_transfer_models.dart` and the shared `kitty_service_base.dart`. The 16 other
`kitty_*` protocol helper files (notifications, graphics, layout, screenshots, remote control,
keyboard, terminal modes, sessions, multiple cursors, underline styles, wide-gamut colors,
search, launch, actions, text sizing/marks/pointer shapes/color stack/prompt colors/window
titles) were dead code — never instantiated by the UI — and were removed.

### File transfer features (service layer)

- ✅ File upload (`sendFile`) and drag-and-drop upload
- ✅ File download (`downloadFile`)
- ✅ File list browsing, directory navigation, create/remove directory, remove file
- ✅ Directory tree upload (`sendDirectory`) and symlink upload (`sendSymlink`)
- ✅ Compression (`compression=zlib`), quiet mode, pre-shared password auth, transfer cancel
- ✅ Metadata preservation (permissions, mtime)
- ✅ Protocol probing (`checkProtocolSupport`)

> The UI currently exposes upload, download, new folder, delete and refresh. The remaining
> capabilities are available through `KittyFileTransferService` only.

### Remote helper tool

The app expects a Kitty file-transfer capable binary named `ki` on the remote host
(probed via `ki version`):

```bash
# Prebuilt standalone binaries are published with kitty releases
# https://github.com/kovidgoyal/kitty/releases
```

---

## Project Structure

```
lib/
├── main.dart                    # App entry point, DI via ProviderScope
├── core/                        # Theme (LinearColors/LinearSpacing) & constants
├── data/                        # Models (JSON-serializable) & repositories
│   ├── models/
│   └── repositories/
├── domain/                      # Business logic
│   ├── models/                  # Pure data types (SyncConfig, ...)
│   └── services/                # SSH, terminal, SFTP/Kitty, sync, import/export...
├── l10n/                        # Hand-written AppLocalizations + ARB sources
├── presentation/                # Flutter UI
│   ├── providers/               # Riverpod NotifierProviders
│   ├── screens/
│   └── widgets/
├── tui/                         # Experimental TUI screens (see note below)
└── utils/                       # Encryption, color, sizes, Sentry, validators
bin/lbpssh_tui.dart              # Experimental TUI entry point
test/                            # Unit / widget / golden / benchmark tests
integration_test/                # Flutter integration tests
docs/                            # Design plans, audits, debug notes
```

> **TUI note**: `lib/tui/` and `bin/lbpssh_tui.dart` are an experimental terminal UI that runs with
> `dart run bin/lbpssh_tui.dart` (pure Dart VM — the data layer no longer pulls in Flutter; config
> lives at `$LBPSSH_CONFIG_DIR/ssh_connections.json`, default `~/.lbpSSH/`). It only covers
> connection list + add/edit form + spawning the system `ssh` client; the Flutter GUI remains the
> main application.

---

## Tech Stack

| Technology | Purpose |
|------------|---------|
| Flutter | Cross-platform UI |
| dartssh2 | SSH client (sessions, SFTP, port forwarding) |
| kterm | Terminal emulator |
| flutter_pty | Local PTY support |
| flutter_riverpod | State management (`NotifierProvider`) |
| dio | HTTP client (GitHub Gist sync) |
| pointycastle | AES encryption for stored credentials |
| json_annotation | Model serialization (`build_runner`) |
| sentry | Error tracking (`--dart-define=SENTRY_DSN=`) |
| shared_preferences | App & sync config storage |
| path_provider | Config directory resolution |
| socks5_proxy | SOCKS5 proxy support |
| window_manager | Window management |
| desktop_drop / cross_file | Drag-and-drop upload |
| file_picker | File import/export and pickers |
| url_launcher | Open external links |
| utopia_tui | TUI framework (experimental) |

---

## Development

### Code Conventions

- Files: `snake_case`
- Classes: `PascalCase`
- Variables/Methods: `camelCase`
- Private members: underscore prefix

### Code Generation

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Code Analysis & Formatting

```bash
flutter analyze
dart format --set-exit-if-changed .
```

### Tests

```bash
flutter test
```

SSH integration tests (`test/integration/`) are skipped unless enabled:

```bash
ENABLE_SSH_INTEGRATION_TESTS=1 SSH_TEST_HOST=localhost SSH_TEST_USER=test flutter test
```

---

## Contributing

Issues and PRs welcome!

---

## License

MIT License
