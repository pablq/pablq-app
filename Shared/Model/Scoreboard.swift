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

    /// Scores are on screen but the latest refresh failed, so they may be old.
    /// The only time freshness is worth mentioning.
    var isStale: Bool {
        failed && games != nil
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
