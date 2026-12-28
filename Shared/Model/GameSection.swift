//
//  GameSection.swift
//  LatestScores
//

import Foundation

/// Games grouped the way the website shows them: your teams, then live, later today,
/// upcoming (another day) and final, each sorted by start time.
struct GameSection: Identifiable, Sendable {
    enum Group: String, CaseIterable, Sendable {
        case yourTeams = "Your teams"
        case live = "Live"
        case laterToday = "Later today"
        case upcoming = "Upcoming"
        case final = "Final"
    }

    let group: Group
    let games: [Game]

    var id: Group { group }
    var title: String { group.rawValue }

    static func sections(
        for games: [Game],
        favorites: [String],
        now: Date = .now,
        calendar: Calendar = .current
    ) -> [GameSection] {
        let buckets = Dictionary(grouping: games.sorted { $0.start < $1.start }) { game -> Group in
            if game.side(matching: favorites) != nil { return .yourTeams }
            switch game.state {
            case .live: return .live
            case .final: return .final
            case .upcoming: return calendar.isDate(game.start, inSameDayAs: now) ? .laterToday : .upcoming
            }
        }
        return Group.allCases.compactMap { group in
            buckets[group].map { GameSection(group: group, games: $0) }
        }
    }
}
