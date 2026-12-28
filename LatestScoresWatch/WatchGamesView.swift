//
//  WatchGamesView.swift
//  LatestScoresWatch
//

import SwiftUI

/// A league's games, grouped like the iPhone app, with favorites pinned and striped.
struct WatchGamesView: View {
    let league: League

    @State private var scoreboard: Scoreboard

    init(league: League) {
        self.league = league
        _scoreboard = State(initialValue: Scoreboard(league: league))
    }

    private var favorites: [String] { Favorites.shared.teams(in: league) }

    var body: some View {
        content
            .navigationTitle(league.abbreviation)
            .polling(scoreboard)
    }

    @ViewBuilder private var content: some View {
        if let games = scoreboard.games {
            if games.isEmpty {
                ContentUnavailableView("No \(league.abbreviation) games today", systemImage: league.symbol)
            } else {
                List {
                    ForEach(GameSection.sections(for: games, favorites: favorites)) { section in
                        Section(section.title) {
                            ForEach(section.games) { game in
                                WatchGameRow(game: game, league: league, favorites: favorites)
                            }
                        }
                    }
                }
            }
        } else if scoreboard.failed {
            ContentUnavailableView {
                Label("Can't reach scores", systemImage: "wifi.exclamationmark")
            } actions: {
                Button("Retry") { Task { await scoreboard.refresh() } }
            }
        } else {
            ProgressView()
        }
    }
}

private struct WatchGameRow: View {
    let game: Game
    let league: League
    let favorites: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let favorite = game.side(matching: favorites).flatMap({ TeamDirectory.team($0.abbr, in: league) }) {
                TeamStripe(team: favorite)
                    .frame(height: 4)
                    .clipShape(.capsule)
            }
            GameStatusLabel(game: game)
            TeamScoreRow(side: game.away, game: game, league: league, style: .compact)
            TeamScoreRow(side: game.home, game: game, league: league, style: .compact)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack { WatchGamesView(league: .nhl) }
}
