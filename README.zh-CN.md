# lbpSSH

跨平台 SSH 终端管理器

<div align="center">

[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux%20%7C%20macOS-green.svg)](#)
[![Flutter](https://img.shields.io/badge/Flutter-3.44.4+-blue.svg)](#)
[![CI](https://github.com/lbp0200/lbpssh/actions/workflows/ci.yml/badge.svg)](https://github.com/lbp0200/lbpssh/actions/workflows/ci.yml)

[English](README.md) | [中文](README.zh-CN.md)

</div>

---

## 功能特性

- **SSH 连接管理** - 添加、编辑、删除 SSH 连接配置
- **多种认证方式** - 密码、私钥、私钥+密钥密码、`~/.ssh/config` 主机条目
- **跳板机支持** - 通过跳板机连接到目标服务器（direct-tcpip 转发）
- **SOCKS5 代理** - 支持带认证的 SOCKS5 代理
- **终端模拟器** - 基于 kterm 的完整交互式终端（Kitty 键盘协议、内联图片、搜索栏）
- **本地终端** - 基于 PTY 的本地 Shell 标签页，与 SSH 会话并列
- **多标签页** - 同时打开多个远程/本地会话，底部状态栏显示状态、连接时长、重连
- **SFTP 文件浏览器** - 浏览、上传、下载、新建文件夹、删除远程文件
- **拖拽上传** - 把本地文件拖到终端即可上传
- **导入导出** - 连接配置导出为本地 JSON 并支持导回（预览、覆盖或加前缀）
- **配置同步** - 同步到私有 GitHub Gist
- **加密存储** - 密码、私钥内容、密钥密码在磁盘上 AES 加密

---

## 为什么选择 lbpSSH

| 功能 | lbpSSH | Termius | MobaXterm | PuTTY | Tabby |
|------|---------|---------|-----------|-------|-------|
| **跨平台** | ✅ Win/Lin/Mac | ✅ Win/Lin/Mac | ❌ Windows | ❌ Windows | ✅ Win/Lin/Mac |
| **开源免费** | ✅ MIT | ❌ 收费 | ❌ 收费 | ✅ 免费 | ✅ 免费 |
| **配置同步** | ✅ GitHub Gist | ✅ Termius Cloud | ❌ | ❌ | ❌ |
| **跳板机** | ✅ | ✅ | ✅ | ❌ | ✅ |
| **多标签页** | ✅ | ✅ | ✅ | ❌ | ✅ |
| **加密存储** | ✅ | ✅ | ✅ | ❌ | ❌ |
| **导入导出** | ✅ JSON | ✅ | ❌ | ❌ | ❌ |

### 核心优势

1. **完全开源** - MIT 许可证，代码完全透明

2. **隐私优先** - 敏感字段本地加密；同步目标是自己的私有 Gist

3. **Flutter 开发** - 现代化 UI，一套代码多平台

---

## 下载安装

### macOS

#### Homebrew (推荐)

```bash
# 添加 Homebrew Tap
brew tap lbp0200/homebrew-lbpssh-tap

# 安装 lbpSSH
brew install --cask lbpssh
```

#### 手动下载

从 [GitHub Releases](https://github.com/lbp0200/lbpssh/releases/latest) 下载 `lbpSSH-macos-universal.zip`，解压后拖动 `lbpSSH.app` 到 Applications 文件夹。

---

### Windows

从 [GitHub Releases](https://github.com/lbp0200/lbpssh/releases/latest) 下载 `lbpSSH-windows-x64.zip`，解压后运行 `lbpSSH.exe`。

---

### Linux

从 [GitHub Releases](https://github.com/lbp0200/lbpssh/releases/latest) 下载 `lbpSSH-linux-x64.zip`，解压后运行：

```bash
cd bundle
chmod +x lbpSSH
./lbpSSH
```

---

## 截图

![lbpSSH 终端](docs/screen/截屏ll.jpg)

---

## 快速开始

### 前置要求

- Flutter **3.44.4+**（Dart SDK `^3.12`）
- Desktop platform support (Windows, Linux, macOS)

> CI 固定 Flutter 版本为 `3.44.4`（见 `.github/workflows/ci.yml`）。

### 安装依赖

```bash
flutter pub get
```

### 运行应用

```bash
# Windows
flutter run -d windows

# Linux
flutter run -d linux

# macOS
flutter run -d macos
```

### 构建发布版本

```bash
# Windows
flutter build windows --release

# Linux
flutter build linux --release

# macOS
flutter build macos --release
```

---

## 配置同步

将 SSH 配置同步到私有 GitHub Gist，方便多设备共享。
仅支持 **GitHub Gist**（早期的 Gitee Gist 支持已从代码中移除）。

1. 访问 [GitHub Settings](https://github.com/settings/tokens/new?scopes=gist) 创建 Personal Access Token（需勾选 `gist` 权限）
2. 在"同步设置"中填入 Token，选择是否填写 Gist ID（留空则首次上传自动创建）
3. 点击"保存配置"，然后使用"上传配置"同步到 Gist

说明：

- **下载**会先做冲突检测（相同连接 ID 但版本/时间不同），冲突会以错误对话框提示。
- 开启「自动同步」并设置了 Token 后，后台定时器会按间隔（默认 5 分钟，可配置）自动上传配置；手动上传/下载随时可用。

---

## 使用说明

### 添加 SSH 连接

1. 点击应用栏的"添加连接"按钮
2. 填写连接信息：
   - 连接名称
   - 主机地址和端口
   - 用户名
   - 选择认证方式：
     - 密码认证
     - 密钥认证
     - 密钥+密码认证
     - SSH Config（从 `~/.ssh/config` 选择主机）
3. 可选：配置跳板机、SOCKS5 代理、备注
4. 点击"保存"

### 连接管理

- 点击连接列表中的连接打开终端
- 支持多标签页同时连接多个服务器（以及本地终端）
- 支持拖拽文件到终端上传
- 侧边栏支持搜索过滤连接
- 终端下方状态栏：连接状态、连接时长、`user@host`、重连按钮

### 终端

- 内置搜索栏（`Ctrl+F` / `Cmd+F` 打开，`F3` / `Cmd+G` 下一个，`Shift+F3` / `Cmd+Shift+G` 上一个）
- 键盘协议（Kitty `CSI > 1 u`）可在 设置 → 终端设置 中开关
- 终端设置：字体、字号、字重、字间距、行高、内边距、配色、本地 Shell 路径

### 文件传输

lbpSSH 通过 SFTP（`dartssh2`）浏览远程文件，SFTP 不可用时回退到 shell 命令（`ls -la`、`mkdir`、`rm`、`rmdir`）。
上传/下载使用 Kitty 文件传输协议（OSC 5113）。

> **注意**: 上传/下载需要远端有 Kitty 文件传输工具 —— lbpSSH 会用 `ki version` 探测

---

## 终端协议支持

### 应用内实际启用

| 功能 | 协议 | 位置 |
|------|------|------|
| 文件传输（上传/下载） | OSC 5113 | `lib/domain/services/kitty_file_transfer_service.dart` + SFTP 浏览器 |
| 剪贴板读写 | OSC 52 | `lib/domain/services/terminal_service.dart` |
| 桌面通知 | OSC 99 / OSC 777 | kterm → `TerminalSession.notificationStream` → 应用内 Snackbar |
| 内联图片（Kitty Graphics） | APC `G`（`ESC _ G … ST`） | kterm `GraphicsManager` + `lib/presentation/widgets/graphics_overlay.dart` |
| 键盘协议 | Kitty `CSI > 1 u` | kterm `setKittyMode`（终端设置开关） |
| 终端搜索 | kterm 搜索栏 | `TerminalView(showSearchBar: true)` |
| 超链接（点击打开） | OSC 8 | kterm → `lib/domain/services/hyperlink_resolver.dart` → `url_launcher`（仅 http/https/mailto） |
| Shell 集成 | OSC 133 | kterm `onPrivateOSC` → `lib/domain/services/shell_integration_parser.dart` → `TerminalSession.shellIntegrationStream` |
| 工作目录追踪 | OSC 7 | kterm `onPrivateOSC` → `TerminalSession.workingDirectory` |

### kterm 已解析但应用未接入

- 窗口标题（OSC 0/1/2）—— kterm 有 `onTitleChange`，应用未订阅

### Kitty 服务

`lib/domain/services/` 只保留文件传输相关实现：`kitty_file_transfer_service.dart`、
`kitty_file_transfer_encoder.dart`、`kitty_file_transfer_models.dart` 以及公共基类
`kitty_service_base.dart`。其余 16 个 `kitty_*` 协议辅助文件（通知、图形、布局、截图、远程控制、
键盘、终端模式、会话、多光标、下划线样式、广色域、搜索、程序启动、终端操作、文本大小/标记/指针
形状/颜色栈/提示符颜色/窗口标题）从未被 UI 实例化，属于死代码，已删除。

### 文件传输能力（服务层）

- ✅ 文件上传（`sendFile`）与拖拽上传
- ✅ 文件下载（`downloadFile`）
- ✅ 文件列表浏览、目录导航、新建/删除目录、删除文件
- ✅ 目录树上传（`sendDirectory`）与符号链接上传（`sendSymlink`）
- ✅ 压缩传输（`compression=zlib`）、静默模式、预共享密码、传输取消
- ✅ 元数据保留（permissions、mtime）
- ✅ 协议探测（`checkProtocolSupport`）

> UI 目前只暴露上传、下载、新建文件夹、删除、刷新；其余能力需通过 `KittyFileTransferService` 调用。

### 远端辅助工具

应用期望远端有名为 `ki` 的 Kitty 文件传输工具（通过 `ki version` 探测）：

```bash
# 官方随 kitty 发布提供独立静态二进制
# https://github.com/kovidgoyal/kitty/releases
```

---

## 项目结构

```
lib/
├── main.dart                    # 应用入口，ProviderScope 注入
├── core/                        # 主题（LinearColors/LinearSpacing）与常量
├── data/                        # 数据层
│   ├── models/                  # JSON 序列化模型
│   └── repositories/            # 连接配置仓库
├── domain/                      # 业务逻辑层
│   ├── models/                  # 纯数据类型（SyncConfig 等）
│   └── services/                # SSH、终端、SFTP/Kitty、同步、导入导出…
├── l10n/                        # 手写 AppLocalizations + ARB 源文件
├── presentation/                # 展示层
│   ├── providers/               # Riverpod NotifierProvider
│   ├── screens/                 # 页面
│   └── widgets/                 # 组件
├── tui/                         # 实验性 TUI 界面（见下方说明）
└── utils/                       # 加密、颜色、大小格式化、Sentry、校验
bin/lbpssh_tui.dart              # 实验性 TUI 入口
test/                            # 单元 / widget / golden / 基准测试
integration_test/                # Flutter 集成测试
docs/                            # 设计计划、审计、调试记录
```

> **TUI 说明**：`lib/tui/` 与 `bin/lbpssh_tui.dart` 是实验性终端界面，可运行
> `dart run bin/lbpssh_tui.dart`（纯 Dart VM —— 数据层已不依赖 Flutter；配置在
> `$LBPSSH_CONFIG_DIR/ssh_connections.json`，默认 `~/.lbpSSH/`）。它只覆盖连接列表 +
> 新增/编辑表单 + 拉起系统 `ssh`，主应用仍是 Flutter GUI。

---

## 技术栈

| 技术 | 用途 |
|------|------|
| Flutter | UI 框架 |
| dartssh2 | SSH 客户端（会话、SFTP、端口转发） |
| kterm | 终端模拟器 |
| flutter_pty | 本地伪终端支持 |
| flutter_riverpod | 状态管理（`NotifierProvider`） |
| dio | HTTP 客户端（GitHub Gist 同步） |
| pointycastle | 存储凭据的 AES 加密 |
| json_annotation | 模型序列化（`build_runner`） |
| sentry | 错误追踪（`--dart-define=SENTRY_DSN=`） |
| shared_preferences | 应用与同步配置存储 |
| path_provider | 配置目录解析 |
| socks5_proxy | SOCKS5 代理支持 |
| window_manager | 窗口管理 |
| desktop_drop / cross_file | 拖拽上传 |
| file_picker | 文件导入导出与选择器 |
| url_launcher | 打开外部链接 |
| utopia_tui | TUI 框架（实验性） |

---

## 开发

### 代码规范

- 文件命名使用 `snake_case`
- 类使用 `PascalCase`
- 变量方法使用 `camelCase`
- 私有成员使用下划线前缀

### 代码生成

修改模型类后需要重新生成代码：

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 代码分析与格式化

```bash
flutter analyze
dart format --set-exit-if-changed .
```

### 测试

```bash
flutter test
```

`test/integration/` 下的 SSH 集成测试默认跳过，需显式开启：

```bash
ENABLE_SSH_INTEGRATION_TESTS=1 SSH_TEST_HOST=localhost SSH_TEST_USER=test flutter test
```

---

## 贡献

欢迎提交 Issue 和 Pull Request！

---

## 许可证

MIT License
