//
//  LatestScoresWatchApp.swift
//  LatestScoresWatch
//

import SwiftUI

@main
struct LatestScoresWatchApp: App {
    init() {
        // Start iCloud sync so favorites (picked on iPhone) reach the complications.
        _ = Favorites.shared
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                List(League.allCases) { league in
                    NavigationLink(value: league) {
                        Label(league.abbreviation, systemImage: league.symbol)
                            .font(.headline)
                    }
                }
                .navigationTitle("Scores")
                .navigationDestination(for: League.self) { league in
                    WatchGamesView(league: league)
                }
            }
        }
    }
}
