//
//  UpdateChecker.swift
//  iclipboard
//
//  Created by Yash Paliwal on 12/09/26
//

import Foundation
import Combine

final class UpdateChecker: ObservableObject {
    static let shared = UpdateChecker()

    @Published var latestVersion: String? = nil
    @Published var releaseURL: URL? = nil
    @Published var hasUpdate = false

    private let ignoredVersionKey = "ignoredUpdateVersion"
    private let repoAPIURL = URL(string: "https://api.github.com/repos/whyashpaliwal/iclipboard/releases/latest")!

    var currentVersion: String {
        return Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.1"
    }

    init() {
        checkForUpdates()
    }

    func checkForUpdates() {
        URLSession.shared.dataTask(with: repoAPIURL) { [weak self] data, response, error in
            guard let self = self, let data = data, error == nil else { return }
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let tagName = json["tag_name"] as? String,
                   let htmlURL = json["html_url"] as? String {
                    let cleanedTag = tagName.trimmingCharacters(in: CharacterSet(charactersIn: "v"))
                    let ignored = UserDefaults.standard.string(forKey: self.ignoredVersionKey)

                    DispatchQueue.main.async {
                        self.latestVersion = cleanedTag
                        self.releaseURL = URL(string: htmlURL)

                        if cleanedTag != ignored && self.isVersion(cleanedTag, newerThan: self.currentVersion) {
                            self.hasUpdate = true
                        } else {
                            self.hasUpdate = false
                        }
                    }
                }
            } catch {
                print("Failed to parse GitHub release JSON: \(error)")
            }
        }.resume()
    }

    func ignoreCurrentUpdate() {
        if let latest = latestVersion {
            UserDefaults.standard.set(latest, forKey: ignoredVersionKey)
            hasUpdate = false
        }
    }

    private func isVersion(_ latest: String, newerThan current: String) -> Bool {
        let latestComponents = latest.split(separator: ".").compactMap { Int($0) }
        let currentComponents = current.split(separator: ".").compactMap { Int($0) }

        for (l, c) in zip(latestComponents, currentComponents) {
            if l > c { return true }
            if l < c { return false }
        }
        return latestComponents.count > currentComponents.count
    }
}
