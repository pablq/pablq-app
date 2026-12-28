//
//  Scoreboard.swift
//  LatestScores
//

import Foundation
import Observation
import SwiftUI

/// Today's games for one league, refreshed while its screen is visible.
@MainActor @Observable
final class Scoreboard {
    let league: League

    /// Nil until the first successful load.
    private(set) var games: [Game]?
    /// True when the latest refresh failed; games from an earlier load stay on screen.
    private(set) var failed = false
    private(set) var updatedAt: Date?

    private let client: ScoresClient

    init(league: League, client: ScoresClient = ScoresClient()) {
        self.league = league
        self.client = client
    }

    func refresh() async {
        do {
            games = try await client.games(for: league)
            failed = false
            updatedAt = .now
        } catch {
            if !Task.isCancelled { failed = true }
        }
    }

    var liveCount: Int {
        games?.filter { $0.state == .live }.count ?? 0
    }

    /// "Updated 4:05 PM · 2 live", like the website's status line.
    var summary: String {
        var parts: [String] = []
        if failed, games != nil {
            parts.append("Update failed · retrying")
        } else if let updatedAt {
            parts.append("Updated \(updatedAt.formatted(date: .omitted, time: .shortened))")
        }
        if liveCount > 0 { parts.append("\(liveCount) live") }
        return parts.joined(separator: " · ")
    }
}

extension View {
    /// Refreshes `scoreboard` now and every `interval` while the view is on screen.
    func polling(_ scoreboard: Scoreboard, every interval: Duration = .seconds(30)) -> some View {
        task(id: scoreboard.league) {
            while !Task.isCancelled {
                await scoreboard.refresh()
                try? await Task.sleep(for: interval)
            }
        }
    }
}
