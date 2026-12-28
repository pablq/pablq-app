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
            // The four sports as icons, like the iPhone's home screen.
            NavigationStack(path: $path) {
                ScrollView {
                    LazyVGrid(columns: [GridItem(spacing: 8), GridItem()], spacing: 8) {
                        ForEach(League.allCases) { league in
                            NavigationLink(value: league) {
                                Image(systemName: league.symbol)
                                    .font(.title2)
                                    .frame(maxWidth: .infinity, minHeight: 64)
                            }
                            .accessibilityLabel(league.abbreviation)
                        }
                    }
                }
                .navigationDestination(for: League.self) { league in
                    WatchGamesView(league: league)
                }
            }
        }
    }
}
