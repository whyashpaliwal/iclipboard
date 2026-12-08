//
//  MediaCacheManager.swift
//  iclipboard
//
//  Created by Yash Paliwal on 12/09/26
//

import AVFoundation
import Cocoa
import Foundation

final class MediaCacheManager {
    static let shared = MediaCacheManager()

    let cacheDirectory: URL
    private let fileManager = FileManager.default
    private let thumbnailMaxSize = CGSize(width: 240, height: 240)
    private let videoThumbnailTime = CMTime(seconds: 1, preferredTimescale: 600)

    private init() {
        guard let appSupport = fileManager.urls(
            for: .applicationSupportDirectory, in: .userDomainMask
        ).first else {
            fatalError("Unable to locate Application Support directory")
        }
        cacheDirectory = appSupport.appendingPathComponent(
            "com.yashpaliwal.iclipboard/media", isDirectory: true
        )
        try? fileManager.createDirectory(
            at: cacheDirectory, withIntermediateDirectories: true
        )
    }

    /// Copies the original media file to the app cache using security-scoped
    /// resource access so reading from protected folders (Downloads, Desktop,
    /// Documents) does not trigger a permission prompt.
    func cacheMedia(originalURL: URL, mimeType: String)
        -> (cachedURL: URL, thumbnailURL: URL?)
    {
        let fileName = UUID().uuidString
            + (originalURL.pathExtension.isEmpty ? "" : "." + originalURL.pathExtension)
        let destURL = cacheDirectory.appendingPathComponent(fileName)

        if !fileManager.fileExists(atPath: destURL.path) {
            copyFileSilently(from: originalURL, to: destURL)
        }

        var thumbnailURL: URL?
        if mimeType.hasPrefix("image/") {
            thumbnailURL = generateAndCacheThumbnail(for: destURL, isVideo: false)
        } else if mimeType.hasPrefix("video/") {
            thumbnailURL = generateAndCacheThumbnail(for: destURL, isVideo: true)
        }

        return (destURL, thumbnailURL)
    }

    /// Reads a file via its security-scoped bookmark and writes it to destURL
    /// without triggering folder-permission dialogs.
    func copyFile(fromBookmark bookmarkData: Data, to destURL: URL) -> Bool {
        var isStale = false
        guard let resolvedURL = try? URL(
            resolvingBookmarkData: bookmarkData,
            options: .withSecurityScope,
            relativeTo: nil,
            bookmarkDataIsStale: &isStale
        ) else {
            return false
        }
        guard resolvedURL.startAccessingSecurityScopedResource() else {
            return false
        }
        defer { resolvedURL.stopAccessingSecurityScopedResource() }
        if !fileManager.fileExists(atPath: destURL.path) {
            return (try? fileManager.copyItem(at: resolvedURL, to: destURL)) != nil
        }
        return true
    }

    /// Best-effort silent copy; falls back to direct copy when the URL is not
    /// security-scoped.
    private func copyFileSilently(from url: URL, to destURL: URL) {
        if url.startAccessingSecurityScopedResource() {
            defer { url.stopAccessingSecurityScopedResource() }
            try? fileManager.copyItem(at: url, to: destURL)
        } else {
            try? fileManager.copyItem(at: url, to: destURL)
        }
    }

    /// Caches an in-memory NSImage (e.g. copied from a browser) as a file + thumbnail.
    func cacheImage(_ image: NSImage, mimeType: String)
        -> (cachedURL: URL, thumbnailURL: URL?)
    {
        guard let tiff = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiff),
              let pngData = bitmap.representation(using: .png, properties: [:])
        else {
            return (URL(string: "")!, nil)
        }

        let tempURL = fileManager.temporaryDirectory
            .appendingPathComponent(UUID().uuidString + ".png")
        try? pngData.write(to: tempURL)

        let result = cacheMedia(originalURL: tempURL, mimeType: mimeType)
        try? fileManager.removeItem(at: tempURL)
        return result
    }

    func generateAndCacheThumbnail(for url: URL, isVideo: Bool) -> URL? {
        let thumbURL = cacheDirectory.appendingPathComponent(url.lastPathComponent + ".thumb.png")

        if fileManager.fileExists(atPath: thumbURL.path) {
            return thumbURL
        }

        let thumbnail: NSImage?
        if isVideo {
            thumbnail = generateVideoThumbnail(from: url)
        } else {
            thumbnail = NSImage(contentsOf: url)?.thumbnail(maxSize: thumbnailMaxSize)
        }

        guard let image = thumbnail,
              let tiff = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiff),
              let pngData = bitmap.representation(using: .png, properties: [:])
        else {
            return nil
        }

        try? pngData.write(to: thumbURL)
        return thumbURL
    }

    private func generateVideoThumbnail(from url: URL) -> NSImage? {
        let asset = AVAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = thumbnailMaxSize
        guard let cgImage = try? generator.copyCGImage(
            at: videoThumbnailTime, actualTime: nil
        ) else {
            return nil
        }
        return NSImage(cgImage: cgImage, size: .zero)
    }

    func clearCache() {
        try? fileManager.removeItem(at: cacheDirectory)
        try? fileManager.createDirectory(
            at: cacheDirectory, withIntermediateDirectories: true
        )
    }
}

extension NSImage {
    func thumbnail(maxSize: CGSize) -> NSImage? {
        guard size.width > 0, size.height > 0 else { return nil }
        let scale = min(maxSize.width / size.width, maxSize.height / size.height, 1.0)
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        guard let rep = bestRepresentation(
            for: NSRect(origin: .zero, size: newSize), context: nil, hints: nil
        ) else {
            return nil
        }
        let thumbnail = NSImage(size: newSize)
        thumbnail.addRepresentation(rep)
        thumbnail.size = newSize
        return thumbnail
    }
}
