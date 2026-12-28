//
//  GameViews.swift
//  LatestScores
//

import SwiftUI

/// "P3 13:08" in amber for live games; start time or final status otherwise.
/// Monospaced, like a scoreboard clock.
struct GameStatusLabel: View {
    let game: Game

    var body: some View {
        Group {
            if game.state == .live {
                Text(game.statusText())
                    .fontWeight(.bold)
                    .foregroundStyle(Color.live)
                    // Live is shown by color; say it too.
                    .accessibilityLabel("Live, \(game.statusText())")
            } else {
                Text(game.statusText())
                    .foregroundStyle(.secondary)
            }
        }
        .font(.caption.monospaced())
        .textCase(.uppercase)
        .lineLimit(1)
    }
}

/// One team's line in a scoreboard: color chip, nickname and score. The loser
/// of a finished game is muted, and score changes roll like a scoreboard.
struct TeamScoreRow: View {
    let side: Game.Side
    let game: Game
    let league: League

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let lost = game.isLoser(side)
        HStack(spacing: 8) {
            TeamChip(team: TeamDirectory.team(side.abbr, in: league))
            // One name per team: "Blackhawks", not "Chicago Blackhawks".
            Text(side.name)
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 4)
            if let score = side.score {
                Text(score, format: .number)
                    .font(.title3)
                    .fontWeight(lost ? .regular : .bold)
                    .fontDesign(.monospaced)
                    .contentTransition(.numericText(value: Double(score)))
            }
        }
        .foregroundStyle(lost ? .secondary : .primary)
        .animation(.default, value: side.score)
    }

}
