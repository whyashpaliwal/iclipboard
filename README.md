# iclipboard

A macOS menu-bar clipboard manager that keeps a media-aware history of everything you copy, presented in glass-style cards you can paste back into any app.

## What it does

`iclipboard` lives in your menu bar and records your clipboard as a bounded history (most recent 10 items). Press the global hotkey (⌘⇧V) to open a floating HUD, pick a clip, and it pastes back into the previously active application.

## Key features

- **Text, images, videos, and files** copied from Finder, browsers, or any app are all captured.
- **Media-aware caching:** images and videos are copied into the app's Application Support cache with generated thumbnails, so clips remain viewable even if the original file moves or is deleted.
- **Security-scoped bookmarks** let the app read files from protected folders (Desktop, Documents, Downloads) without repeated permission dialogs.
- **Duplicate handling:** re-copying the same text moves it to the top instead of duplicating it; empty or whitespace-only clips are ignored.
- **Bounded history:** strictly capped at 10 items; the oldest entry drops off when a new one arrives.
- **Persistence:** history survives app restarts via UserDefaults.
- **Accessibility-aware:** polls for Accessibility permission silently and opens System Settings when needed.
- **Single-instance guard:** launching a second copy quits immediately.

## How to use

1. Build and run `iclipboard` from Xcode (scheme `iclipboard`).
2. Grant Accessibility permission when prompted (needed for the global hotkey and synthesized paste).
3. Press **⌘⇧V** (or click "Toggle Clipboard" in the menu bar) to open the HUD near your cursor.
4. Click any card to paste its contents back into the app you were using.
5. Use **Clear** in the header to empty the history; **Quit** to exit.

## Project structure

```
iclipboard/                # App source
  ClipboardItem.swift      # Data model for a clipboard entry
  ClipboardMonitor.swift   # Polls NSPasteboard, maintains history, persists it
  MediaCacheManager.swift  # Caches media files + thumbnails, security-scoped copies
  PasteboardMediaHandler.swift  # Writes items back to NSPasteboard for pasting
  ContentView.swift        # Glass-style HUD UI (SwiftUI)
  FloatingPanel.swift      # Borderless floating HUD panel + global hotkey manager
  AppDelegate.swift        # App lifecycle, hotkey registration, paste-and-dismiss
  AccessibilityManager.swift  # Accessibility permission polling
  iclipboardApp.swift      # SwiftUI entry point / menu bar extra
iclipboardTests/           # XCTest unit tests
iclipboardUITests/         # Xcode UI tests (launch + performance)
```

## Testing

Run the unit tests from Xcode with the `iclipboard` scheme:

```
xcodebuild -project iclipboard.xcodeproj -scheme iclipboard -configuration Debug test
```

The test suite covers the clipboard model (Codable/Equatable roundtrip), text filtering (empty/whitespace/duplicates), the 10-item FIFO limit, duplicate reordering, history clearing, and media-field JSON roundtrips.

UI tests (`iclipboardUITests`) require a working simulator/CoreSimulator and verify app launch behavior.

## Requirements

- macOS
- Xcode
- Accessibility permission (System Settings → Privacy & Security → Accessibility)
