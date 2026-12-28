//
//  Team.swift
//  LatestScores
//

import SwiftUI

/// A team with its two colors, from the bundled `teams.json`
/// (the same file pablq.website uses for its favorites picker).
struct Team: Identifiable, Hashable, Sendable {
    let league: League
    let abbr: String
    let location: String
    let name: String
    let primary: Color
    let secondary: Color

    var id: String { "\(league.rawValue):\(abbr)" }

    /// "Chicago Bulls", or just "Athletics" when a team has no city.
    var displayName: String { location == name ? name : "\(location) \(name)" }
}

enum TeamDirectory {
    static let all: [League: [Team]] = load()

    static func teams(in league: League) -> [Team] {
        all[league] ?? []
    }

    static func team(_ abbr: String, in league: League) -> Team? {
        teams(in: league).first { $0.abbr == abbr }
    }

    /// Looks up a `Team.id` such as "nba:CHI".
    static func team(id: String) -> Team? {
        let parts = id.split(separator: ":", maxSplits: 1).map(String.init)
        guard parts.count == 2, let league = League(rawValue: parts[0]) else { return nil }
        return team(parts[1], in: league)
    }

    private struct Row: Decodable {
        let abbr, location, name, color, alt: String
    }

    private static func load() -> [League: [Team]] {
        guard let url = Bundle.main.url(forResource: "teams", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let rows = try? JSONDecoder().decode([String: [Row]].self, from: data) else {
            return [:]
        }
        var result: [League: [Team]] = [:]
        for (key, list) in rows {
            guard let league = League(rawValue: key) else { continue }
            result[league] = list.map { row in
                let primary = Color(hex: row.color) ?? .gray
                return Team(
                    league: league,
                    abbr: row.abbr,
                    location: row.location,
                    name: row.name,
                    primary: primary,
                    secondary: Color(hex: row.alt) ?? primary
                )
            }
        }
        return result
    }
}

extension Color {
    /// Six-digit hex such as "e31937", as ESPN provides team colors.
    init?(hex: String) {
        guard hex.count == 6, let value = UInt32(hex, radix: 16) else { return nil }
        self.init(
            red: Double((value >> 16) & 0xff) / 255,
            green: Double((value >> 8) & 0xff) / 255,
            blue: Double(value & 0xff) / 255
        )
    }
}
