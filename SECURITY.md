# Security Policy

## Supported Versions

| Version | Supported |
| ------- | --------- |
| 1.0.0   | ✅        |

## Reporting a Vulnerability

Please disclose security vulnerabilities responsibly. Do not open a public GitHub issue for security issues.

Contact the maintainer through GitHub on the `whyashpaliwal/iclipboard` repository. We will acknowledge your report within 5 business days and work with you on a fix and coordinated disclosure.

## Security considerations for iclipboard

- iclipboard reads your clipboard history. History is stored in `UserDefaults` (plain text) and media is cached under `~/Library/Application Support/com.yashpaliwal.iclipboard/media`.
- The app requests **Accessibility** permission to support the global hotkey (⌘⇧V) and synthesized paste. It never requires admin rights.
- If you paste sensitive data (passwords, keys), be aware it is retained in the bounded 10-item history until cleared or rotated out.
