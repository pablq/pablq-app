//
//  Game.swift
//  LatestScores
//

import Foundation

/// One game, as served by `pablq.website/sports/<league>`.
struct Game: Identifiable, Hashable, Decodable, Sendable {
    enum State: String, Decodable, Sendable {
        case upcoming = "pre"
        case live = "in"
        case final = "post"
    }

    struct Side: Hashable, Decodable, Sendable {
        let abbr: String
        let location: String
        let name: String
        let score: Int?
        let winner: Bool
    }

    let id: String
    let state: State
    /// Server display text such as "4th · 2:00", "Final/OT" or "TBD".
    /// Nil for most upcoming games: `statusText` formats their start time locally.
    let status: String?
    let start: Date
    let link: URL?
    let away: Side
    let home: Side
    let notes: [String]

    init(
        id: String, state: State, status: String?, start: Date, link: URL?,
        away: Side, home: Side, notes: [String] = []
    ) {
        self.id = id
        self.state = state
        self.status = status
        self.start = start
        self.link = link
        self.away = away
        self.home = home
        self.notes = notes
    }

    private enum CodingKeys: String, CodingKey {
        case id, state, status, start, link, away, home, notes
    }

    init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decode(String.self, forKey: .id)
        state = try values.decode(State.self, forKey: .state)
        status = try values.decodeIfPresent(String.self, forKey: .status)
        start = try Game.parseDate(values.decode(String.self, forKey: .start))
        link = try values.decodeIfPresent(String.self, forKey: .link).flatMap(URL.init(string:))
        away = try values.decode(Side.self, forKey: .away)
        home = try values.decode(Side.self, forKey: .home)
        notes = try values.decodeIfPresent([String].self, forKey: .notes) ?? []
    }

    /// ESPN sends "2026-12-27T21:05Z" (no seconds); the NHL sends "2026-12-27T20:00:00Z".
    static func parseDate(_ string: String) throws -> Date {
        var value = string
        if value.firstMatch(of: #/T\d{2}:\d{2}Z$/#) != nil {
            value.insert(contentsOf: ":00", at: value.index(before: value.endIndex))
        }
        return try Date(value, strategy: .iso8601)
    }
}

extension Game {
    var sides: [Side] { [away, home] }

    /// The side whose team appears first in `abbrs` (favorites are kept in pick order).
    func side(matching abbrs: [String]) -> Side? {
        abbrs.lazy.compactMap { abbr in sides.first { $0.abbr == abbr } }.first
    }

    func involves(_ abbr: String) -> Bool {
        away.abbr == abbr || home.abbr == abbr
    }

    /// Muted in the UI: the team that lost a finished game.
    func isLoser(_ side: Side) -> Bool {
        state == .final && !side.winner && sides.contains(where: \.winner)
    }

    /// "4th · 2:00", "Final", "7:00 PM", or "Fri, Feb 19 · 1:05 PM" for a game on another day.
    func statusText(now: Date = .now, calendar: Calendar = .current) -> String {
        switch state {
        case .live:
            return status ?? "Live"
        case .final:
            return status ?? "Final"
        case .upcoming:
            let time = status == "TBD" ? "TBD" : start.formatted(date: .omitted, time: .shortened)
            if calendar.isDate(start, inSameDayAs: now) { return time }
            return start.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()) + " · " + time
        }
    }
}

// MARK: - Samples for placeholders and previews

extension Game {
    static let sample = Game(
        id: "sample",
        state: .live,
        status: "3rd · 4:12",
        start: .now,
        link: nil,
        away: Side(abbr: "BOS", location: "Boston", name: "Celtics", score: 88, winner: false),
        home: Side(abbr: "CHI", location: "Chicago", name: "Bulls", score: 91, winner: false),
        notes: ["J. Tatum 24 PTS", "C. White 19 PTS"]
    )

    /// Stand-ins shown redacted while the first load is in flight.
    static func placeholders(count: Int) -> [Game] {
        (0..<count).map { index in
            Game(
                id: "placeholder-\(index)",
                state: .upcoming,
                status: nil,
                start: .now,
                link: nil,
                away: Side(abbr: "AWY", location: "Away City", name: "Team", score: nil, winner: false),
                home: Side(abbr: "HOM", location: "Home City", name: "Team", score: nil, winner: false)
            )
        }
    }
}
