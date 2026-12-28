//
//  TeamWidget.swift
//  LatestScores
//

import SwiftUI
import WidgetKit

/// One team's game: on the Home Screen and Lock Screen, and as watch complications.
struct TeamWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: "team_widget",
            intent: SelectTeamIntent.self,
            provider: TeamTimelineProvider()
        ) { entry in
            TeamWidgetView(entry: entry)
        }
        .configurationDisplayName("Team Score")
        .description("Your team's game today, updated live.")
        .supportedFamilies(Self.families)
    }

    private static var families: [WidgetFamily] {
        #if os(watchOS)
        [.accessoryRectangular, .accessoryCircular, .accessoryInline, .accessoryCorner]
        #else
        [.systemSmall, .systemMedium, .accessoryRectangular, .accessoryCircular, .accessoryInline]
        #endif
    }
}

struct TeamWidgetView: View {
    let entry: TeamEntry

    @Environment(\.widgetFamily) private var family

    var body: some View {
        content
            .containerBackground(for: .widget) { background }
            .widgetURL(entry.team?.league.url)
    }

    @ViewBuilder private var background: some View {
        if isSystemFamily {
            VStack(spacing: 0) {
                if let team = entry.team, entry.game != nil {
                    TeamStripe(team: team).frame(height: 6)
                }
                Rectangle().fill(Color.paper)
            }
        } else {
            Color.clear
        }
    }

    /// Home Screen sizes, which only exist on iOS.
    private var isSystemFamily: Bool {
        #if os(iOS)
        family == .systemSmall || family == .systemMedium
        #else
        false
        #endif
    }

    @ViewBuilder private var content: some View {
        if let team = entry.team, let game = entry.game {
            switch family {
            case .accessoryInline:
                Text(Self.inlineText(game, for: team))
            case .accessoryCircular:
                CircularGameView(game: game, team: team)
            case .accessoryRectangular:
                RectangularGameView(game: game, league: team.league)
            #if os(watchOS)
            case .accessoryCorner:
                Image(systemName: team.league.symbol)
                    .font(.title3)
                    .widgetLabel { Text(Self.inlineText(game, for: team)) }
            #endif
            default:
                #if os(iOS)
                SystemGameView(game: game, team: team, isMedium: family == .systemMedium)
                #else
                RectangularGameView(game: game, league: team.league)
                #endif
            }
        } else {
            MessageView(entry: entry, compact: !isSystemFamily)
        }
    }

    /// "CHI 3–1 PHI · Final", or "CHI vs PHI · 7:00 PM" before the game.
    static func inlineText(_ game: Game, for team: Team) -> String {
        let mine = game.away.abbr == team.abbr ? game.away : game.home
        let other = game.away.abbr == team.abbr ? game.home : game.away
        if let ours = mine.score, let theirs = other.score {
            return "\(mine.abbr) \(ours)–\(theirs) \(other.abbr) · \(game.statusText())"
        }
        return "\(mine.abbr) vs \(other.abbr) · \(game.statusText())"
    }
}

// MARK: - Families

private struct SystemGameView: View {
    let game: Game
    let team: Team
    let isMedium: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(team.league.abbreviation, systemImage: team.league.symbol)
                .font(.caption2.weight(.bold))
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
            GameStatusLabel(game: game)
            TeamScoreRow(side: game.away, game: game, league: team.league, style: isMedium ? .full : .compact)
            TeamScoreRow(side: game.home, game: game, league: team.league, style: isMedium ? .full : .compact)
            if isMedium, game.state != .upcoming, !game.notes.isEmpty {
                Text(game.notes.prefix(2).joined(separator: " · "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(.top, 4)
    }
}

private struct RectangularGameView: View {
    let game: Game
    let league: League

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(game.statusText())
                .font(.caption2.weight(.bold))
                .textCase(.uppercase)
                .foregroundStyle(game.state == .live ? AnyShapeStyle(Color.live) : AnyShapeStyle(.secondary))
                .widgetAccentable()
            row(game.away)
            row(game.home)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ side: Game.Side) -> some View {
        HStack {
            Text(side.abbr)
            Spacer()
            if let score = side.score { Text(score, format: .number).monospacedDigit() }
        }
        .font(.headline)
        .foregroundStyle(game.isLoser(side) ? .secondary : .primary)
    }
}

private struct CircularGameView: View {
    let game: Game
    let team: Team

    var body: some View {
        let mine = game.away.abbr == team.abbr ? game.away : game.home
        let other = game.away.abbr == team.abbr ? game.home : game.away
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 0) {
                Text(mine.abbr)
                    .font(.caption2.weight(.bold))
                    .widgetAccentable()
                if let ours = mine.score, let theirs = other.score {
                    Text("\(ours)-\(theirs)")
                        .font(.headline)
                        .monospacedDigit()
                } else {
                    Text(game.start, format: .dateTime.hour())
                        .font(.headline)
                }
            }
            .minimumScaleFactor(0.6)
            .padding(4)
        }
    }
}

private struct MessageView: View {
    let entry: TeamEntry
    let compact: Bool

    private var message: String {
        guard let team = entry.team else { return compact ? "Pick a team" : "Choose a team" }
        if entry.failed { return "Couldn't load scores" }
        return compact ? "No game today" : "No \(team.name) game today"
    }

    var body: some View {
        if compact {
            Text(message)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                if let team = entry.team {
                    Label(team.league.abbreviation, systemImage: team.league.symbol)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Text(message).font(.headline)
                if entry.team == nil {
                    Text("Edit the widget, or pick favorites in the app.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
