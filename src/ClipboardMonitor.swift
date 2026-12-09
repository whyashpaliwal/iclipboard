//
//  ClipboardMonitor.swift
//  iclipboard
//
//  Created by Yash Paliwal on 12/09/26
//

import Cocoa
import Combine
import Foundation

final class ClipboardMonitor: ObservableObject {
    static let shared = ClipboardMonitor()

    @Published var history: [ClipboardItem] = []
    @Published var isMonitoring = false
    @Published var searchText: String = ""

    private var timer: Timer?
    private var lastChangeCount: Int = 0
    private let defaultsKey = "savedClipboardHistory"
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        loadSavedHistory()
        self.lastChangeCount = NSPasteboard.general.changeCount
        startMonitoring()
    }

    var filteredHistory: [ClipboardItem] {
        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return history
        }
        return history.filter { item in
            item.text.localizedCaseInsensitiveContains(searchText) ||
            (item.originalFileName?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    func startMonitoring() {
        guard !isMonitoring else { return }
        isMonitoring = true
        lastChangeCount = NSPasteboard.general.changeCount

        let newTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.checkForChanges()
        }
        RunLoop.main.add(newTimer, forMode: .common)
        timer = newTimer
    }

    func stopMonitoring() {
        isMonitoring = false
        timer?.invalidate()
        timer = nil
    }

    func checkForChanges() {
        let currentChangeCount = NSPasteboard.general.changeCount
        guard currentChangeCount != lastChangeCount else { return }
        lastChangeCount = currentChangeCount

        let pasteboard = NSPasteboard.general

        if let candidate = detectMedia(from: pasteboard) {
            processMedia(candidate)
            return
        }

        guard let newText = pasteboard.string(forType: .string) else { return }
        processNewText(newText)
    }

    func processNewText(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        let performUpdate = { [weak self] in
            guard let self = self else { return }
            guard text != self.history.first?.text else { return }

            self.history.removeAll { $0.text == text }

            let newItem = ClipboardItem(text: text)
            self.history.insert(newItem, at: 0)

            self.enforceCapacity()
            self.saveHistory()
        }

        if Thread.isMainThread {
            performUpdate()
        } else {
            DispatchQueue.main.async(execute: performUpdate)
        }
    }

    func togglePin(for item: ClipboardItem) {
        if let index = history.firstIndex(where: { $0.id == item.id }) {
            history[index].isPinned.toggle()
            sortHistory()
            saveHistory()
        }
    }

    func removeItem(_ item: ClipboardItem) {
        history.removeAll { $0.id == item.id }
        saveHistory()
    }

    private func enforceCapacity() {
        let pinnedItems = history.filter { $0.isPinned }
        var unpinnedItems = history.filter { !$0.isPinned }

        if unpinnedItems.count > 10 {
            unpinnedItems = Array(unpinnedItems.prefix(10))
        }

        history = pinnedItems + unpinnedItems
    }

    private func sortHistory() {
        history.sort { item1, item2 in
            if item1.isPinned != item2.isPinned {
                return item1.isPinned && !item2.isPinned
            }
            return item1.timestamp > item2.timestamp
        }
    }

    private enum MediaCandidate {
        case file(URL)
        case image(Data, String)
    }

    private func detectMedia(from pasteboard: NSPasteboard) -> MediaCandidate? {
        if let types = pasteboard.types {
            if types.contains(.fileURL),
               let urlString = pasteboard.string(forType: .fileURL),
               let url = URL(string: urlString) {
                return .file(url)
            }
            if types.contains(.tiff), let data = pasteboard.data(forType: .tiff) {
                return .image(data, "image/tiff")
            }
            if types.contains(.png), let data = pasteboard.data(forType: .png) {
                return .image(data, "image/png")
            }
        }
        return nil
    }

    private func processMedia(_ candidate: MediaCandidate) {
        let performUpdate = { [weak self] in
            guard let self = self else { return }
            var newItem: ClipboardItem?

            switch candidate {
            case .file(let url):
                let ext = url.pathExtension.lowercased()
                let mime = (ext == "mp4" || ext == "mov") ? "video/mp4" : "image/jpeg"
                let cached = MediaCacheManager.shared.cacheMedia(originalURL: url, mimeType: mime)
                let bookmark = try? url.bookmarkData(options: .suitableForBookmarkFile, includingResourceValuesForKeys: nil, relativeTo: nil)

                newItem = ClipboardItem(
                    text: "[File] \(url.lastPathComponent)",
                    type: ext == "mp4" || ext == "mov" ? .video : .file,
                    fileURL: url,
                    cachedURL: cached.cachedURL,
                    thumbnailURL: cached.thumbnailURL,
                    mimeType: mime,
                    size: (try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int64) ?? 0,
                    originalFileName: url.lastPathComponent,
                    bookmarkData: bookmark
                )
            case .image(let data, let mime):
                if let img = NSImage(data: data) {
                    let cached = MediaCacheManager.shared.cacheImage(img, mimeType: mime)
                    newItem = ClipboardItem(
                        text: "[Image]",
                        type: .image,
                        cachedURL: cached.cachedURL,
                        thumbnailURL: cached.thumbnailURL,
                        mimeType: mime,
                        size: Int64(data.count),
                        originalFileName: "Screenshot.png"
                    )
                }
            }

            if let item = newItem {
                if self.history.first?.text != item.text {
                    self.history.removeAll { $0.text == item.text }
                    self.history.insert(item, at: 0)
                    self.enforceCapacity()
                    self.saveHistory()
                }
            }
        }

        if Thread.isMainThread {
            performUpdate()
        } else {
            DispatchQueue.main.async(execute: performUpdate)
        }
    }

    func clearHistory() {
        history = history.filter { $0.isPinned }
        saveHistory()
    }

    private func saveHistory() {
        do {
            let data = try JSONEncoder().encode(history)
            userDefaults.set(data, forKey: defaultsKey)
        } catch {
            print("Failed to encode clipboard history: \(error)")
        }
    }

    private func loadSavedHistory() {
        guard let data = userDefaults.data(forKey: defaultsKey) else { return }
        do {
            let decoded = try JSONDecoder().decode([ClipboardItem].self, from: data)
            self.history = decoded
        } catch {
            print("Failed to decode clipboard history: \(error)")
        }
    }
}
