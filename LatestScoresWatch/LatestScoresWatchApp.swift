//
//  LatestScoresWatchApp.swift
//  LatestScoresWatch
//

import SwiftUI

@main
struct LatestScoresWatchApp: App {
    @State private var path: [League] = []

    init() {
        // Start iCloud sync so favorites (picked on iPhone) reach the complications.
        _ = Favorites.shared
        #if DEBUG
        _path = State(initialValue: League.launchArgument.map { [$0] } ?? [])
        #endif
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $path) {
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
