//
//  LeagueView.swift
//  LatestScores
//

import SwiftUI

/// One league's games as scoreboard cards, refreshed live. "‹ Latest Scores"
/// goes home, the star picks teams and the icon row switches sports.
struct LeagueView: View {
    let league: League
    /// Switches sport, or goes back to the sport tiles with nil.
    var select: (League?) -> Void = { _ in }

    @State private var scoreboard: Scoreboard
    @State private var isPickingFavorites = false
    @Environment(\.scenePhase) private var scenePhase

    init(league: League, select: @escaping (League?) -> Void = { _ in }) {
        self.league = league
        self.select = select
        _scoreboard = State(initialValue: Scoreboard(league: league))
    }

    private var favorites: [String] { Favorites.shared.teams(in: league) }

    var body: some View {
        NavigationStack {
            content
                .safeAreaInset(edge: .top, spacing: 0) {
                    LeagueTabs(selected: league, isStale: scoreboard.isStale) { select($0) }
                }
                .background(Color.paper)
                // Read by VoiceOver; on screen the selected icon already says it.
                .navigationTitle(league.abbreviation)
                .toolbarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        // Chevron and text spelled out: toolbars show a Label's icon only.
                        Button { select(nil) } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                Text("Latest Scores")
                            }
                            .fontWeight(.semibold)
                            .fixedSize()
                        }
                        .tint(.primary)
                    }
                    .sharedBackgroundVisibility(.hidden)
                    ToolbarItem(placement: .principal) {
                        Color.clear.frame(width: 1, height: 1).accessibilityHidden(true)
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Your \(league.abbreviation) teams", systemImage: favorites.isEmpty ? "star" : "star.fill") {
                            isPickingFavorites = true
                        }
                        .tint(.primary)
                    }
                    .sharedBackgroundVisibility(.hidden)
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

    /// Groups (your teams, live, later, final) are told apart by space alone:
    /// each card already shows whether it's live, later or final.
    private func cards(_ sections: [GameSection]) -> some View {
        ScrollView {
            if scoreboard.isStale, let updatedAt = scoreboard.updatedAt {
                Text("Last updated \(updatedAt, format: .relative(presentation: .named)) · Pull to refresh")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.top, 10)
            }
            LazyVStack(spacing: 22) {
                ForEach(sections) { section in
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 12)], spacing: 10) {
                        ForEach(section.games) { game in
                            GameCard(game: game, league: league, favorites: favorites)
                        }
                    }
                }
            }
            .padding()
            .opacity(scoreboard.isStale ? 0.5 : 1)
        }
        .refreshable { await scoreboard.refresh() }
    }
}

/// The four sports as icons under the navigation bar, like the website's tabs.
/// An amber dot marks the sport whose scores couldn't refresh.
private struct LeagueTabs: View {
    let selected: League
    let isStale: Bool
    let select: (League) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(League.allCases) { league in
                let isSelected = league == selected
                Button { select(league) } label: {
                    Image(systemName: league.symbol)
                        .font(.title3)
                        .overlay(alignment: .topTrailing) {
                            if isSelected && isStale {
                                Circle().fill(Color.live).frame(width: 7, height: 7).offset(x: 6, y: -3)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .foregroundStyle(isSelected ? .primary : .secondary)
                        .overlay(alignment: .bottom) {
                            if isSelected { Rectangle().frame(height: 2).padding(.horizontal, 18) }
                        }
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(league.abbreviation)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 8)
        .background(Color.paper)
        .overlay(alignment: .bottom) { Divider() }
    }
}

#Preview {
    LeagueView(league: .nba)
}
