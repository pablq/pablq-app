//
//  Favorites.swift
//  LatestScores
//

import Foundation
import Observation
import WidgetKit

/// Favorite teams per league, kept in the order they were picked (the first one
/// picked wins when two favorites play each other).
///
/// Synced across iPhone and Apple Watch through iCloud key-value storage, and
/// mirrored into the app group so widgets and complications, which can't
/// observe iCloud, can read them with `Favorites.stored()`.
@MainActor @Observable
final class Favorites {
    static let shared = Favorites()

    nonisolated static let appGroup = "group.com.pablq.PablqApp"
    nonisolated private static let key = "favorites"

    private(set) var byLeague: [League: [String]] = [:]

    private let cloud = NSUbiquitousKeyValueStore.default

    private init() {
        byLeague = Self.decode(cloud.data(forKey: Self.key)) ?? Self.stored()
        NotificationCenter.default.addObserver(
            forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: cloud,
            queue: .main
        ) { _ in
            MainActor.assumeIsolated { Favorites.shared.reloadFromCloud() }
        }
        cloud.synchronize()
    }

    func teams(in league: League) -> [String] {
        byLeague[league] ?? []
    }

    func contains(_ abbr: String, in league: League) -> Bool {
        teams(in: league).contains(abbr)
    }

    func toggle(_ abbr: String, in league: League) {
        var list = teams(in: league)
        if let index = list.firstIndex(of: abbr) {
            list.remove(at: index)
        } else {
            list.append(abbr)
        }
        byLeague[league] = list
        save()
    }

    func clear(_ league: League) {
        byLeague[league] = []
        save()
    }

    private func save() {
        let data = Self.encode(byLeague)
        cloud.set(data, forKey: Self.key)
        mirror(data)
    }

    private func reloadFromCloud() {
        guard let data = cloud.data(forKey: Self.key), let favorites = Self.decode(data) else { return }
        byLeague = favorites
        mirror(data)
    }

    private func mirror(_ data: Data) {
        UserDefaults(suiteName: Self.appGroup)?.set(data, forKey: Self.key)
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// Favorites as last saved on this device, for widgets and complications.
    nonisolated static func stored() -> [League: [String]] {
        decode(UserDefaults(suiteName: appGroup)?.data(forKey: key)) ?? [:]
    }

    /// The first team picked in any league, used when a widget has no team chosen.
    nonisolated static func firstStoredTeam() -> Team? {
        let favorites = stored()
        return League.allCases.lazy
            .compactMap { league in favorites[league]?.first.flatMap { TeamDirectory.team($0, in: league) } }
            .first
    }

    nonisolated private static func decode(_ data: Data?) -> [League: [String]]? {
        guard let data, let raw = try? JSONDecoder().decode([String: [String]].self, from: data) else {
            return nil
        }
        return Dictionary(uniqueKeysWithValues: raw.compactMap { key, value in
            League(rawValue: key).map { ($0, value) }
        })
    }

    nonisolated private static func encode(_ favorites: [League: [String]]) -> Data {
        let raw = Dictionary(uniqueKeysWithValues: favorites.map { ($0.key.rawValue, $0.value) })
        return (try? JSONEncoder().encode(raw)) ?? Data()
    }
}
