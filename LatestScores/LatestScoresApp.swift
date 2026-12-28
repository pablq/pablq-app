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
                    // A fresh view per sport, so only the sport on screen loads.
                    LeagueView(league: league) { selection = $0 }
                        .id(league)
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
