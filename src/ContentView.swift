//
//  ContentView.swift
//  iclipboard
//
//  Created by Yash Paliwal on 12/09/26
//

import Cocoa
import CoreGraphics
import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var monitor: ClipboardMonitor
    @StateObject private var loginManager = LoginItemManager.shared
    @Environment(\.colorScheme) private var colorScheme
    private let onClose: (() -> Void)?
    private let onPaste: ((ClipboardItem) -> Void)?

    init(onClose: (() -> Void)? = nil, onPaste: ((ClipboardItem) -> Void)? = nil) {
        self.onClose = onClose
        self.onPaste = onPaste
    }

    private var glassBorderColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.2) : Color.black.opacity(0.08)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Glass Header
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "doc.on.clipboard")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.secondary)

                    Text("iclipboard")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.primary)

                    Text("\(monitor.history.count)")
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(
                            Capsule()
                                .fill(.regularMaterial)
                        )
                        .overlay(
                            Capsule()
                                .stroke(glassBorderColor, lineWidth: 0.5)
                        )

                    Spacer()

                    // Launch at Login Toggle
                    Button(action: {
                        loginManager.isLaunchAtLoginEnabled.toggle()
                    }) {
                        Image(systemName: loginManager.isLaunchAtLoginEnabled ? "power.circle.fill" : "power.circle")
                            .font(.system(size: 16))
                            .foregroundColor(loginManager.isLaunchAtLoginEnabled ? .green : .secondary)
                    }
                    .buttonStyle(.plain)
                    .help(loginManager.isLaunchAtLoginEnabled ? "Launch at login: Enabled" : "Launch at login: Disabled")

                    HeaderClearButton(isDisabled: monitor.history.isEmpty) {
                        monitor.clearHistory()
                    }
                }

                // Search Bar for instant filtering (superior to Windows 11)
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)

                    TextField("Search history...", text: $monitor.searchText)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12))

                    if !monitor.searchText.isEmpty {
                        Button(action: { monitor.searchText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.primary.opacity(0.05))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(glassBorderColor, lineWidth: 0.5)
                )
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 10)

            // Scrollable Cards or Empty State
            let items = monitor.filteredHistory
            if items.isEmpty {
                VStack(spacing: 12) {
                    Spacer()
                    ZStack {
                        Circle()
                            .fill(Color.primary.opacity(0.04))
                            .frame(width: 60, height: 60)
                            .blur(radius: 8)

                        Image(systemName: monitor.searchText.isEmpty ? "tray" : "magnifyingglass")
                            .font(.system(size: 28, weight: .light))
                            .foregroundColor(.secondary.opacity(0.7))
                    }

                    Text(monitor.searchText.isEmpty ? "No clipboard clips yet" : "No matching clips")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)

                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(items) { item in
                            LiquidGlassCardView(item: item) {
                                pasteItem(item)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                }
            }
        }
        .frame(width: 360, height: 490)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            LinearGradient(
                colors: [Color.white.opacity(0.18), Color.white.opacity(0.02)],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(glassBorderColor, lineWidth: 1)
                .allowsHitTesting(false)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Color.black.opacity(0.25), radius: 24, x: 0, y: 12)
    }

    private func pasteItem(_ item: ClipboardItem) {
        if let onPaste = onPaste {
            onPaste(item)
        } else {
            _ = PasteboardMediaHandler.shared.write(item)

            onClose?()

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                let source = CGEventSource(stateID: .hidSystemState)
                let vKeyCode: CGKeyCode = 9

                guard let keyDown = CGEvent(keyboardEventSource: source, virtualKey: vKeyCode, keyDown: true),
                      let keyUp = CGEvent(keyboardEventSource: source, virtualKey: vKeyCode, keyDown: false) else { return }

                keyDown.flags = .maskCommand
                keyUp.flags = .maskCommand

                keyDown.post(tap: .cghidEventTap)
                keyUp.post(tap: .cghidEventTap)
                keyDown.post(tap: .cgAnnotatedSessionEventTap)
                keyUp.post(tap: .cgAnnotatedSessionEventTap)
            }
        }
    }
}

struct LiquidGlassCardView: View {
    @EnvironmentObject private var monitor: ClipboardMonitor
    let item: ClipboardItem
    let onSelect: () -> Void
    @State private var isHovered = false

    private var pinColor: Color {
        item.isPinned ? .accentColor : .secondary.opacity(0.6)
    }

    private var pinHelp: String {
        item.isPinned ? "Unpin item" : "Pin item"
    }

    private var pinIconName: String {
        item.isPinned ? "pin.fill" : "pin"
    }

    private var cardStrokeColor: Color {
        item.isPinned ? Color.accentColor.opacity(0.4) : Color.primary.opacity(0.06)
    }

    private var cardStrokeWidth: CGFloat {
        item.isPinned ? 1.5 : 0.5
    }

    private var cardBackgroundFill: Color {
        isHovered ? Color.primary.opacity(0.08) : Color.primary.opacity(0.03)
    }

    var body: some View {
        Button(action: onSelect) {
            HStack(alignment: .top, spacing: 10) {
                thumbnailPreview
                    .frame(width: 36, height: 36)

                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .top) {
                        Text(titleText)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.primary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)

                        Spacer(minLength: 4)

                        HStack(spacing: 8) {
                            Button(action: { monitor.togglePin(for: item) }) {
                                Image(systemName: pinIconName)
                                    .font(.system(size: 11))
                                    .foregroundColor(pinColor)
                            }
                            .buttonStyle(.plain)
                            .help(pinHelp)

                            Button(action: { monitor.removeItem(item) }) {
                                Image(systemName: "xmark")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary.opacity(0.6))
                            }
                            .buttonStyle(.plain)
                            .help("Delete item")
                        }
                    }

                    HStack {
                        Text(timeString(from: item.timestamp))
                            .font(.caption2)
                            .foregroundColor(.secondary)

                        if item.isPinned {
                            Text("• Pinned")
                                .font(.caption2.weight(.semibold))
                                .foregroundColor(.accentColor)
                        }

                        Spacer()

                        Text("Click to paste")
                            .font(.caption2)
                            .foregroundColor(.accentColor)
                            .opacity(isHovered ? 1.0 : 0.0)
                    }
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(cardBackgroundFill)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(cardStrokeColor, lineWidth: cardStrokeWidth)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .onHover { hovering in
            isHovered = hovering
        }
    }

    @ViewBuilder
    private var thumbnailPreview: some View {
        if let thumbURL = item.thumbnailURL ?? item.cachedURL,
           let nsImage = NSImage(contentsOf: thumbURL) {
            Image(nsImage: nsImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 36, height: 36)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(Color.primary.opacity(0.12), lineWidth: 0.5)
                )
        } else {
            groupIcon
                .frame(width: 36, height: 36)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.primary.opacity(0.05))
                )
                .foregroundColor(.secondary)
        }
    }

    private var groupIcon: some View {
        switch item.type {
        case .text:
            return Image(systemName: "text.alignleft")
                .font(.system(size: 15))
        case .image:
            return Image(systemName: "photo")
                .font(.system(size: 15))
        case .video:
            return Image(systemName: "video")
                .font(.system(size: 15))
        case .file:
            return Image(systemName: "doc")
                .font(.system(size: 15))
        }
    }

    private var titleText: String {
        if !item.text.isEmpty {
            return item.text
        }
        if let name = item.originalFileName {
            return name
        }
        return "Clip"
    }

    private func timeString(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

struct HeaderClearButton: View {
    let isDisabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Clear")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(isDisabled ? .secondary.opacity(0.4) : .accentColor)
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }
}
