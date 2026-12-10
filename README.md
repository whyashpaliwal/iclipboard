# iclipboard 📋✨

> *The macOS menu-bar clipboard manager that Windows 11 wishes it could be.*

`iclipboard` lives silently in your menu bar, maintaining a media-aware history of everything you copy. Summon it with **⌘⇧V**, review your glass-style cards (text, images, videos, or files), and paste instantly into any app.

---

## 🚀 Why iclipboard? (Superior to Windows 11)

- **Pinned Clips Protection:** Pin your essential code snippets or text clips so they never drop off the history limit.
- **Instant Search Filtering:** Type right inside the HUD to search your clipboard history instantly.
- **Launch at Login:** One toggle in the header automatically boots iclipboard when your Mac starts.
- **In-App Update Checker:** Automatically notifies you when a new release is available on GitHub.
- **Rich Media Caching:** Safely caches copied images and files with generated thumbnails so clips persist even if original files move or delete.
- **Sleek Glass HUD:** Designed natively in SwiftUI with macOS liquid glass styling.

---

## 📥 Installation

1. Head over to the [Releases](https://github.com/whyashpaliwal/iclipboard/releases) page and download the latest `iclipboard-<version>.dmg`.
2. Open the DMG.
3. **The Easiest Way:** Double-click **`Install-iclipboard.command`** inside the DMG! It automatically copies the app to your **Applications** folder, clears macOS Gatekeeper quarantine, and launches iclipboard instantly.
   *(Or simply drag `iclipboard.app` into Applications manually).*

> 🍏 **Note on macOS Gatekeeper:** Because iclipboard is independently built and open-source (not distributed via the walled-garden Mac App Store), macOS may occasionally display a security caution on first launch. 
> - **Quickest Fix:** Double-click `Install-iclipboard.command` in the DMG, or right-click `iclipboard.app` in Applications and choose **Open**.
> - **Terminal Check:** If macOS insists on being overly cautious, run this one-time command in Terminal:
>   ```bash
>   xattr -cr /Applications/iclipboard.app
>   ```

---

## 🔒 Permissions

| Permission | Why it's needed | Admin Required? |
|---|---|---|
| **Accessibility** | Global hotkey (**⌘⇧V**) and simulated paste into active apps. | ❌ No |
| **Files & Folders** | Reading media copied from protected directories (Desktop, Documents, Downloads). | ❌ No |

`iclipboard` requires **zero** administrator privileges or root access for daily use.

---

## ⌨️ How to Use

1. Grant Accessibility permission when prompted (System Settings → Privacy & Security → Accessibility).
2. Press **⌘⇧V** (or click the menu bar icon) to open your clipboard HUD.
3. Click any card to paste its content. Use the search bar to filter clips, or pin items to keep them forever.
4. **Uninstall:** Select **Uninstall iclipboard** from the menu bar to clean up instantly.
