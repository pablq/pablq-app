//
//  League.swift
//  LatestScores
//

import Foundation

/// The four leagues, always shown by abbreviation, as on pablq.website.
enum League: String, CaseIterable, Identifiable, Codable, Sendable {
    case mlb, nhl, nfl, nba

    var id: Self { self }

    var abbreviation: String { rawValue.uppercased() }

    var symbol: String {
        switch self {
        case .mlb: "baseball"
        case .nhl: "hockey.puck"
        case .nfl: "football"
        case .nba: "basketball"
        }
    }

    /// Deep link that opens the app on this league, e.g. `latestscores://nba`.
    var url: URL { URL(string: "latestscores://\(rawValue)")! }

    init?(url: URL) {
        guard url.scheme == "latestscores", let league = url.host().flatMap(League.init(rawValue:)) else {
            return nil
        }
        self = league
    }
}

#if DEBUG
extension League {
    /// Debug builds only: launching with `-openLeague nhl` opens that sport
    /// directly, for simulator screenshots without tapping.
    static var launchArgument: League? {
        UserDefaults.standard.string(forKey: "openLeague").flatMap(League.init(rawValue:))
    }
}
#endif
