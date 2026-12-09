# Contributing to iclipboard

Thanks for your interest in iclipboard! We welcome contributions of all kinds — bug reports, feature ideas, documentation improvements, and code.

## How to contribute

1. **Fork the repo** and create a branch from `main`.
2. **Make your changes** on your branch.
3. **Run the build & tests** locally:
   ```bash
   xcodebuild -project iclipboard.xcodeproj -scheme iclipboard -configuration Debug test
   ```
4. **Open a pull request** against `main`. Describe what you changed and why.

## Code style

- Follow the existing Swift conventions in the repo (Apple Swift style).
- Keep comments focused on *why*, not *what*.
- Don't change app behavior without discussion — open an issue first for larger changes.

## Reporting issues

Use GitHub Issues. Include your macOS version, Xcode version, and steps to reproduce.

## License

By contributing, you agree your contributions will be licensed under the MIT License.
