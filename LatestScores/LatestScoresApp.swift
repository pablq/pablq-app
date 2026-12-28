//
//  LatestScoresApp.swift
//  LatestScores
//

import SwiftUI

@main
struct LatestScoresApp: App {
    /// The league on screen, remembered between launches like the website's last league.
    @AppStorage("league") private var selection: League = .nba

    init() {
        // First launch: open a league with favorites, if any were synced from iCloud.
        if UserDefaults.standard.string(forKey: "league") == nil,
           let league = League.allCases.first(where: { !Favorites.shared.teams(in: $0).isEmpty }) {
            selection = league
        }
    }

    var body: some Scene {
        WindowGroup {
            TabView(selection: $selection) {
                ForEach(League.allCases) { league in
                    Tab(league.abbreviation, systemImage: league.symbol, value: league) {
                        LeagueView(league: league)
                    }
                }
            }
            .onOpenURL { url in
                if let league = League(url: url) { selection = league }
            }
        }
    }
}
