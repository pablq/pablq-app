//
//  LeagueView.swift
//  LatestScores
//

import SwiftUI

/// One league's games as scoreboard cards, grouped and refreshed live.
struct LeagueView: View {
    let league: League
    /// Back to the sport tiles, like the website's title link.
    var showAllSports: () -> Void = {}

    @State private var scoreboard: Scoreboard
    @State private var isPickingFavorites = false
    @Environment(\.scenePhase) private var scenePhase

    init(league: League, showAllSports: @escaping () -> Void = {}) {
        self.league = league
        self.showAllSports = showAllSports
        _scoreboard = State(initialValue: Scoreboard(league: league))
    }

    private var favorites: [String] { Favorites.shared.teams(in: league) }

    var body: some View {
        NavigationStack {
            content
                .background(Color.paper)
                .navigationTitle(league.abbreviation)
                .navigationSubtitle(scoreboard.summary)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("All sports", systemImage: "square.grid.2x2", action: showAllSports)
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Your \(league.abbreviation) teams", systemImage: favorites.isEmpty ? "star" : "star.fill") {
                            isPickingFavorites = true
                        }
                    }
                }
                .sheet(isPresented: $isPickingFavorites) {
                    FavoritesPicker(league: league)
                }
        }
        .polling(scoreboard)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await scoreboard.refresh() } }
        }
    }

    @ViewBuilder private var content: some View {
        if let games = scoreboard.games {
            if games.isEmpty {
                ContentUnavailableView(
                    "No \(league.abbreviation) games today",
                    systemImage: league.symbol,
                    description: Text("Check back tomorrow.")
                )
            } else {
                cards(GameSection.sections(for: games, favorites: favorites))
            }
        } else if scoreboard.failed {
            ContentUnavailableView {
                Label("Couldn't reach the scoreboard", systemImage: "wifi.exclamationmark")
            } description: {
                Text("Check your connection and try again.")
            } actions: {
                Button("Try Again") { Task { await scoreboard.refresh() } }
                    .buttonStyle(.bordered)
            }
        } else {
            // Placeholder cards hold sample teams; VoiceOver hears "Loading" instead.
            cards([GameSection(group: .laterToday, games: Game.placeholders(count: 6))])
                .redacted(reason: .placeholder)
                .allowsHitTesting(false)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading \(league.abbreviation) scores")
        }
    }

    private func cards(_ sections: [GameSection]) -> some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 8) {
                ForEach(sections) { section in
                    Text(section.title)
                        .font(.footnote.weight(.semibold))
                        .textCase(.uppercase)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 4)
                        .padding(.top, 16)
                        .accessibilityAddTraits(.isHeader)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 12)], spacing: 12) {
                        ForEach(section.games) { game in
                            GameCard(game: game, league: league, favorites: favorites)
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
        .refreshable { await scoreboard.refresh() }
    }
}

#Preview {
    LeagueView(league: .nba)
}
