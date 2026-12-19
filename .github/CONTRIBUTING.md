# Contributing to lbpSSH

Welcome to lbpSSH! We appreciate your interest in contributing.

## Development Setup

1. Fork the repository
2. Clone your fork: `git clone https://github.com/YOUR_USERNAME/lbpSSH.git`
3. Use Flutter **3.44.4** (matches CI; `pubspec.lock` requires Dart `>=3.12.0`)
4. Install dependencies: `flutter pub get`
5. Create a feature branch: `git checkout -b feature/your-feature`

## Code Style

- Follow Flutter/Dart conventions
- Use meaningful variable and function names
- Add comments for complex logic
- Format before committing: `dart format .` (CI runs `dart format --set-exit-if-changed .`)
- Static analysis must be clean: `flutter analyze` (zero issues expected)
- UI colors/spacing must use the Linear tokens in `lib/core/theme/app_theme.dart`

## Testing

- Write tests for new features
- Run all tests: `flutter test`
- SSH integration tests in `test/integration/` are skipped unless enabled:

  ```bash
  ENABLE_SSH_INTEGRATION_TESTS=1 SSH_TEST_HOST=localhost SSH_TEST_USER=test flutter test
  ```

- Golden tests under `test/golden/` only run on macOS

## Pull Request Process

1. Update documentation for any changes
2. Add tests for new functionality
3. Ensure CI passes (Linux/macOS/Windows matrix)
4. Request review from maintainers

## Questions?

Open an issue for questions about contributing.
