//
//  GameCard.swift
//  LatestScores
//

import SwiftUI

/// A scoreboard card: status, away team over home team, and top performers.
/// A favorite's game carries a stripe in that team's two colors. Tapping opens
/// the game on ESPN or NHL.com.
struct GameCard: View {
    let game: Game
    let league: League
    let favorites: [String]

    @Environment(\.openURL) private var openURL

    private var favoriteTeam: Team? {
        game.side(matching: favorites).flatMap { TeamDirectory.team($0.abbr, in: league) }
    }

    var body: some View {
        Button {
            if let link = game.link { openURL(link) }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                GameStatusLabel(game: game)
                TeamScoreRow(side: game.away, game: game, league: league)
                TeamScoreRow(side: game.home, game: game, league: league)
                if game.state != .upcoming, !game.notes.isEmpty {
                    Divider()
                    ForEach(game.notes, id: \.self) { note in
                        Text(note)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            .padding(14)
            .padding(.top, favoriteTeam == nil ? 0 : 6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground))
            .overlay(alignment: .top) {
                if let favoriteTeam {
                    TeamStripe(team: favoriteTeam).frame(height: 6)
                }
            }
            .clipShape(.rect(cornerRadius: 16))
            .contentShape(.rect(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(game.link == nil ? "" : "Opens the game in Safari")
    }
}

#Preview {
    GameCard(game: .sample, league: .nba, favorites: ["CHI"])
        .padding()
        .background(Color(.systemGroupedBackground))
}
