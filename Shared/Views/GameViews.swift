//
//  GameViews.swift
//  LatestScores
//

import SwiftUI

/// "● 3RD · 4:12" in amber for live games; start time or final status otherwise.
/// Monospaced, like a scoreboard clock.
struct GameStatusLabel: View {
    let game: Game

    var body: some View {
        Group {
            if game.state == .live {
                HStack(spacing: 4) {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 6))
                        .symbolEffect(.pulse)
                    Text(game.statusText())
                }
                .foregroundStyle(Color.live)
            } else {
                Text(game.statusText())
                    .foregroundStyle(.secondary)
            }
        }
        .font(.caption.monospaced().weight(.semibold))
        .textCase(.uppercase)
        .lineLimit(1)
    }
}

/// One team's line in a scoreboard: color chip, name and score. The loser of a
/// finished game is muted, and score changes roll like a scoreboard.
struct TeamScoreRow: View {
    enum Style {
        /// "Chicago Bulls"
        case full
        /// "CHI", for the watch and small widgets
        case compact
    }

    let side: Game.Side
    let game: Game
    let league: League
    var style: Style = .full

    var body: some View {
        let lost = game.isLoser(side)
        HStack(spacing: 8) {
            TeamChip(team: TeamDirectory.team(side.abbr, in: league))
            name
                .lineLimit(1)
            Spacer(minLength: 4)
            if let score = side.score {
                Text(score, format: .number)
                    .font(style == .full ? .title3 : .headline)
                    .fontWeight(lost ? .regular : .bold)
                    .fontDesign(.monospaced)
                    .contentTransition(.numericText(value: Double(score)))
            }
        }
        .foregroundStyle(lost ? .secondary : .primary)
        .animation(.default, value: side.score)
    }

    @ViewBuilder private var name: some View {
        switch style {
        case .compact:
            Text(side.abbr).font(.headline)
        case .full where side.location == side.name:
            Text(side.name).fontWeight(.semibold)
        case .full:
            Text("\(side.location) \(Text(side.name).font(.subheadline).fontWeight(.regular).foregroundStyle(.secondary))")
                .fontWeight(.semibold)
        }
    }
}
