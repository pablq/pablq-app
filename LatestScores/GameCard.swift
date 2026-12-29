//
//  GameCard.swift
//  LatestScores
//

import SwiftUI

/// A scoreboard card: status, then away team over home team. Tapping opens
/// the game on ESPN or NHL.com.
struct GameCard: View {
    let game: Game
    let league: League

    @Environment(\.openURL) private var openURL

    var body: some View {
        Button {
            if let link = game.link { openURL(link) }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                GameStatusLabel(game: game)
                TeamScoreRow(side: game.away, game: game, league: league)
                TeamScoreRow(side: game.home, game: game, league: league)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.card)
            .clipShape(.rect(cornerRadius: 16))
            .contentShape(.rect(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(game.link == nil ? "" : "Opens the game in Safari")
    }
}

#Preview {
    GameCard(game: .sample, league: .nba)
        .padding()
        .background(Color.paper)
}
