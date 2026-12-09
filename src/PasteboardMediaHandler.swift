//
//  PasteboardMediaHandler.swift
//  iclipboard
//
//  Created by Yash Paliwal on 12/09/26
//

import Cocoa
import Foundation

final class PasteboardMediaHandler {
    static let shared = PasteboardMediaHandler()

    private init() {}

    /// Writes a history item back to the general pasteboard so it pastes
    /// as a real file or image object into Finder, Messages, Pages, etc.
    func write(_ item: ClipboardItem) -> Bool {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()

        switch item.type {
        case .text:
            pasteboard.declareTypes([.string], owner: nil)
            pasteboard.setString(item.text, forType: .string)
            return true

        case .image, .video:
            return writeMedia(item, to: pasteboard)

        case .file:
            return writeFile(item, to: pasteboard)
        }
    }

    private func writeMedia(_ item: ClipboardItem, to pasteboard: NSPasteboard) -> Bool {
        guard let cachedURL = item.cachedURL ?? item.fileURL else { return false }

        let fileManager = FileManager.default
        let originalName = item.originalFileName ?? cachedURL.lastPathComponent

        // Copy to a temp file with the original name so the receiving app
        // (Finder, Messages, Pages) sees a real file with the correct name.
        let tempURL = fileManager.temporaryDirectory
            .appendingPathComponent(originalName)
        if fileManager.fileExists(atPath: tempURL.path) {
            try? fileManager.removeItem(at: tempURL)
        }
        guard (try? fileManager.copyItem(at: cachedURL, to: tempURL)) != nil else {
            return false
        }

        var types: [NSPasteboard.PasteboardType] = [.fileURL]
        if item.type == .image {
            types.append(contentsOf: [.png, .tiff])
        }

        pasteboard.declareTypes(types, owner: nil)

        // Write the actual file URL so apps receive a real file object.
        pasteboard.writeObjects([tempURL as NSURL])

        // Explicitly set the filename so Messages / Finder / Pages don't
        // generate a synthetic name like "Pasted <date>.fileloc".
        let filenamesType = NSPasteboard.PasteboardType(rawValue: "NSFilenames")
        pasteboard.setPropertyList([originalName], forType: filenamesType)

        // Also provide image data for apps that expect an image (Pages, Messages).
        if item.type == .image, let image = NSImage(contentsOf: tempURL) {
            if let tiff = image.tiffRepresentation {
                pasteboard.setData(tiff, forType: .tiff)
            }
            if let png = pngData(from: image) {
                pasteboard.setData(png, forType: .png)
            }
        }

        // Keep the temp file alive long enough for the receiving app to read it.
        DispatchQueue.global(qos: .background).asyncAfter(deadline: .now() + 30) {
            try? fileManager.removeItem(at: tempURL)
        }

        return true
    }

    private func writeFile(_ item: ClipboardItem, to pasteboard: NSPasteboard) -> Bool {
        guard let cachedURL = item.cachedURL ?? item.fileURL else { return false }

        let fileManager = FileManager.default
        let originalName = item.originalFileName ?? cachedURL.lastPathComponent

        let tempURL = fileManager.temporaryDirectory
            .appendingPathComponent(originalName)
        if fileManager.fileExists(atPath: tempURL.path) {
            try? fileManager.removeItem(at: tempURL)
        }
        guard (try? fileManager.copyItem(at: cachedURL, to: tempURL)) != nil else {
            return false
        }

        pasteboard.declareTypes([.fileURL], owner: nil)
        pasteboard.writeObjects([tempURL as NSURL])

        let filenamesType = NSPasteboard.PasteboardType(rawValue: "NSFilenames")
        pasteboard.setPropertyList([originalName], forType: filenamesType)

        DispatchQueue.global(qos: .background).asyncAfter(deadline: .now() + 30) {
            try? fileManager.removeItem(at: tempURL)
        }

        return true
    }

    private func pngData(from image: NSImage) -> Data? {
        guard let tiff = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiff)
        else {
            return nil
        }
        return bitmap.representation(using: .png, properties: [:])
    }
}
