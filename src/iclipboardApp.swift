//
//  iclipboardApp.swift
//  iclipboard
//
//  Created by Yash Paliwal on 12/09/26
//

import SwiftUI

@main
struct iclipboardApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var updateChecker = UpdateChecker.shared

    var body: some Scene {
        MenuBarExtra("iclipboard", systemImage: "doc.on.clipboard") {
            Button("Toggle Clipboard") {
                appDelegate.toggleHUD()
            }
            .keyboardShortcut("v", modifiers: [.command, .shift])

            Divider()

            if updateChecker.hasUpdate, let url = updateChecker.releaseURL, let latest = updateChecker.latestVersion {
                Button("🚀 Update Available (v\(latest))") {
                    NSWorkspace.shared.open(url)
                }
                Button("🔇 Ignore This Version") {
                    updateChecker.ignoreCurrentUpdate()
                }
                Divider()
            }

            Button("Uninstall iclipboard") {
                appDelegate.uninstall()
            }

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }
}
