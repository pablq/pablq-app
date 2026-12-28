//
//  TeamTimelineProvider.swift
//  LatestScores
//

import AppIntents
import WidgetKit

struct TeamEntry: TimelineEntry {
    let date: Date
    /// Nil when no team is chosen and there are no favorites.
    let team: Team?
    /// The team's most relevant game today: live, else next, else most recent.
    let game: Game?
    var failed = false

    static let sample = TeamEntry(
        date: .now,
        team: TeamDirectory.team("CHI", in: .nba),
        game: .sample
    )
}

struct TeamTimelineProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> TeamEntry {
        .sample
    }

    func snapshot(for configuration: SelectTeamIntent, in context: Context) async -> TeamEntry {
        if context.isPreview { return .sample }
        return await load(configuration).entry
    }

    func timeline(for configuration: SelectTeamIntent, in context: Context) async -> Timeline<TeamEntry> {
        let (entry, next) = await load(configuration)
        return Timeline(entries: [entry], policy: .after(next))
    }

    #if os(watchOS)
    /// Watch complications can't be edited on the watch, so offer your favorites.
    func recommendations() -> [AppIntentRecommendation<SelectTeamIntent>] {
        let stored = Favorites.stored()
        let favorites = League.allCases.flatMap { league in
            (stored[league] ?? []).compactMap { TeamDirectory.team($0, in: league) }
        }
        return [AppIntentRecommendation(intent: SelectTeamIntent(), description: "Your team")] +
            favorites.map {
                AppIntentRecommendation(intent: SelectTeamIntent(team: TeamEntity($0)), description: "\($0.name)")
            }
    }
    #endif

    private func load(_ configuration: SelectTeamIntent) async -> (entry: TeamEntry, next: Date) {
        let now = Date.now
        guard let team = configuration.team?.team ?? Favorites.firstStoredTeam() else {
            return (TeamEntry(date: now, team: nil, game: nil), now + 6 * 3600)
        }
        do {
            let games = try await ScoresClient().games(for: team.league).filter { $0.involves(team.abbr) }
            let game = Self.mostRelevant(games)
            return (TeamEntry(date: now, team: team, game: game), Self.nextRefresh(after: now, for: game))
        } catch {
            return (TeamEntry(date: now, team: team, game: nil, failed: true), now + 15 * 60)
        }
    }

    static func mostRelevant(_ games: [Game]) -> Game? {
        games.first { $0.state == .live }
            ?? games.filter { $0.state == .upcoming }.min { $0.start < $1.start }
            ?? games.filter { $0.state == .final }.max { $0.start < $1.start }
    }

    /// Every 5 minutes during a game, at tip-off for a game later today, otherwise every 2 hours.
    static func nextRefresh(after now: Date, for game: Game?) -> Date {
        switch game?.state {
        case .live:
            now + 5 * 60
        case .upcoming:
            min(max(game?.start ?? now, now + 5 * 60), now + 3600)
        default:
            now + 2 * 3600
        }
    }
}
