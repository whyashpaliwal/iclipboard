//
//  LoginItemManager.swift
//  iclipboard
//
//  Created by Yash Paliwal on 12/09/26
//

import Combine
import Foundation
import ServiceManagement

final class LoginItemManager: ObservableObject {
    static let shared = LoginItemManager()

    @Published var isLaunchAtLoginEnabled: Bool {
        didSet {
            setLaunchAtLogin(isLaunchAtLoginEnabled)
        }
    }

    private init() {
        if #available(macOS 13.0, *) {
            self.isLaunchAtLoginEnabled = SMAppService.mainApp.status == .enabled
        } else {
            self.isLaunchAtLoginEnabled = false
        }
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        if #available(macOS 13.0, *) {
            do {
                if enabled {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                print("Failed to update login item status: \(error)")
            }
        }
    }
}
