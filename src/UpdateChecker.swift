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

    private let currentVersion = "1.0.1"
    private let repoAPIURL = URL(string: "https://api.github.com/repos/whyashpaliwal/iclipboard/releases/latest")!

    init() {
        checkForUpdates()
    }

    func checkForUpdates() {
        URLSession.shared.dataTask(with: repoAPIURL) { [weak self] data, response, error in
            guard let data = data, error == nil else { return }
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let tagName = json["tag_name"] as? String,
                   let htmlURL = json["html_url"] as? String {
                    let cleanedTag = tagName.trimmingCharacters(in: CharacterSet(charactersIn: "v"))
                    DispatchQueue.main.async {
                        self?.latestVersion = cleanedTag
                        self?.releaseURL = URL(string: htmlURL)
                        if cleanedTag > (self?.currentVersion ?? "1.0.1") {
                            self?.hasUpdate = true
                        }
                    }
                }
            } catch {
                print("Failed to parse GitHub release JSON: \(error)")
            }
        }.resume()
    }
}
