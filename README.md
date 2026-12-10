# iclipboard

A macOS menu-bar clipboard manager that keeps a media-aware history of everything you copy, presented in glass-style cards you can paste back into any app.

**Version:** 1.0.0

---

## What it does

`iclipboard` lives in your menu bar and records your clipboard as a bounded history (most recent 10 items). Press the global hotkey (**⌘⇧V**) to open a floating HUD, pick a clip, and it pastes back into the previously active application.

## Key features

- **Text, images, videos, and files** copied from Finder, browsers, or any app are all captured.
- **Media-aware caching:** images and videos are copied into the app's Application Support cache with generated thumbnails, so clips remain viewable even if the original file moves or is deleted.
- **Security-scoped bookmarks** let the app read files from protected folders (Desktop, Documents, Downloads) without repeated permission dialogs.
- **Duplicate handling:** re-copying the same text moves it to the top instead of duplicating it; empty or whitespace-only clips are ignored.
- **Bounded history:** strictly capped at 10 items; the oldest entry drops off when a new one arrives.
- **Persistence:** history survives app restarts via UserDefaults.
- **Accessibility-aware:** polls for Accessibility permission silently and opens System Settings when needed.
- **Single-instance guard:** launching a second copy quits immediately.
- **One-click uninstall:** menu bar → **Uninstall iclipboard** moves the app to Trash (or drag `iclipboard.app` to Trash manually).

---

## Install

### From a release (recommended)

1. Go to the [Releases](https://github.com/whyashpaliwal/iclipboard/releases) page.
2. Download `iclipboard-1.0.0.dmg`.
3. Open the DMG and drag **iclipboard.app** into your **Applications** folder.
4. **First Launch Notice (macOS Gatekeeper):** Because iclipboard is distributed via GitHub Releases without a paid Apple Developer ID certificate ($99/yr), modern macOS versions may show a strict warning suggesting to *"Move to Bin"*.
   - **How to fix in 1 second (Terminal):** Open your Terminal app and run this one-time command to clear the download quarantine flag:
     ```bash
     xattr -cr /Applications/iclipboard.app
     ```
     Once run, the app will open normally forever with a double-click or Spotlight search!
   - **Alternative (Right-Click):** Right-click (or Control-click) on `iclipboard.app` in Applications and select **Open**.

### From source (Xcode)

1. Clone the repo and open `iclipboard.xcodeproj` in Xcode.
2. Build and run the `iclipboard` scheme.
3. Grant Accessibility permission when prompted.

---

## Permissions (what iclipboard needs)

| Permission | Why it's needed | Admin required? |
|---|---|---|
| **Accessibility** | Global hotkey (⌘⇧V) and synthesizing Cmd+V to paste into the previously active app. | No |
| **Files & Folders** (Desktop, Documents, Downloads) | Reading media copied from those folders via security-scoped bookmarks. Granted per-folder by macOS. | No |
| **Input Monitoring** | Not required for normal use. | No |

iclipboard does **not** require admin rights or an administrator password for daily use. It only needs Accessibility permission, which you grant in **System Settings → Privacy & Security → Accessibility**.

---

## How to use

1. Grant Accessibility permission when prompted (needed for the global hotkey and synthesized paste).
2. Press **⌘⇧V** (or click "Toggle Clipboard" in the menu bar) to open the HUD near your cursor.
3. Click any card to paste its contents back into the app you were using.
4. Use **Clear** in the header to empty the history; **Quit** to exit.

---

## Uninstall

- **From the app:** Menu bar → **Uninstall iclipboard** → the app moves itself to the Trash.
- **Manually:** Drag `iclipboard.app` from **Applications** to the Trash.

History/cache data under `~/Library/Application Support/com.yashpaliwal.iclipboard/` can be deleted separately if you want a fully clean removal.

---

## Project structure

```
src/                      # App source
  AccessibilityManager.swift  # Accessibility permission polling
  AppDelegate.swift         # App lifecycle, hotkey registration, paste-and-dismiss, uninstall
  Assets.xcassets           # App icons + accent color
  ClipboardItem.swift       # Data model for a clipboard entry
  ClipboardMonitor.swift    # Polls NSPasteboard, maintains history, persists it
  ContentView.swift         # Glass-style HUD UI (SwiftUI)
  FloatingPanel.swift       # Borderless floating HUD panel + global hotkey manager
  iclipboardApp.swift       # SwiftUI entry point / menu bar extra
  Info.plist                # App bundle metadata
  MediaCacheManager.swift   # Caches media files + thumbnails, security-scoped copies
  PasteboardMediaHandler.swift  # Writes items back to NSPasteboard for pasting
Tests/iclipboardTests/      # XCTest unit tests
Tests/iclipboardUITests/    # Xcode UI tests (launch + performance)
.github/workflows/build-release.yml  # CI: builds app + publishes DMG on release
```

---

## Testing

Run the unit tests from Xcode with the `iclipboard` scheme:

```bash
xcodebuild -project iclipboard.xcodeproj -scheme iclipboard -configuration Debug test
```

UI tests (`iclipboardUITests`) verify app launch behavior.

---

## Requirements

- macOS
- Xcode (for building from source)
- Accessibility permission (System Settings → Privacy & Security → Accessibility)

---

## License

[MIT](LICENSE)

---

[Contributing](CONTRIBUTING.md) · [Code of Conduct](CODE_OF_CONDUCT.md) · [Security Policy](SECURITY.md)
