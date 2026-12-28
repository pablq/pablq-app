//
//  LatestScoresApp.swift
//  LatestScores
//

import SwiftUI

@main
struct LatestScoresApp: App {
    /// The league on screen. It starts empty, so nothing loads until a sport
    /// is picked, or a widget or link opens one.
    @State private var selection: League?

    init() {
        #if DEBUG
        _selection = State(initialValue: League.launchArgument)
        #endif
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if let league = selection {
                    TabView(selection: Binding { league } set: { selection = $0 }) {
                        ForEach(League.allCases) { league in
                            Tab(league.abbreviation, systemImage: league.symbol, value: league) {
                                LeagueView(league: league) { selection = nil }
                            }
                        }
                    }
                } else {
                    SportPicker { selection = $0 }
                }
            }
            .animation(.default, value: selection == nil)
            .onOpenURL { url in
                if let league = League(url: url) { selection = league }
            }
        }
    }
}
