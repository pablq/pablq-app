//
//  GameTests.swift
//  LatestScoresTests
//

import Foundation
import Testing
@testable import LatestScores

struct GameTests {
    private func decode(_ json: String) throws -> [Game] {
        try JSONDecoder().decode([Game].self, from: Data(json.utf8))
    }

    private func game(
        _ id: String, _ state: Game.State, start: Date = .now,
        away: String = "AWY", home: String = "HOM", winner: String? = nil
    ) -> Game {
        func side(_ abbr: String) -> Game.Side {
            Game.Side(abbr: abbr, location: abbr, name: abbr, score: state == .upcoming ? nil : 1, winner: abbr == winner)
        }
        return Game(id: id, state: state, status: nil, start: start, link: nil, away: side(away), home: side(home))
    }

    @Test func decodesEspnGameWithoutSeconds() throws {
        let games = try decode("""
        [{"id":"401","state":"in","status":"4th · 2:00","start":"2026-12-27T21:05Z",
          "link":"https://www.espn.com/nfl/game?gameId=401",
          "away":{"abbr":"TEN","location":"Tennessee","name":"Titans","score":10,"winner":false},
          "home":{"abbr":"LV","location":"Las Vegas","name":"Raiders","score":16,"winner":false},
          "notes":["F. Mendoza 241 YDS"],"headline":"legacy field, ignored","lineCount":1,"p1":"x"}]
        """)
        let game = try #require(games.first)
        #expect(game.state == .live)
        #expect(game.home.score == 16)
        #expect(game.start == Date(timeIntervalSince1970: 1_798_405_500))
        #expect(game.notes == ["F. Mendoza 241 YDS"])
    }

    @Test func decodesNhlGameWithSecondsAndNoScores() throws {
        let games = try decode("""
        [{"id":"2026020615","state":"pre","status":null,"start":"2026-12-28T00:00:00Z",
          "link":"https://www.nhl.com/gamecenter/dal-vs-mtl",
          "away":{"abbr":"DAL","location":"Dallas","name":"Stars","score":null,"winner":false},
          "home":{"abbr":"MTL","location":"Montréal","name":"Canadiens","score":null,"winner":false},
          "notes":[]}]
        """)
        let game = try #require(games.first)
        #expect(game.state == .upcoming)
        #expect(game.away.score == nil)
        #expect(game.status == nil)
    }

    @Test func favoriteMatchFollowsPickOrder() {
        let matchup = game("1", .live, away: "BOS", home: "CHI")
        #expect(matchup.side(matching: ["CHI", "BOS"])?.abbr == "CHI")
        #expect(matchup.side(matching: ["BOS", "CHI"])?.abbr == "BOS")
        #expect(matchup.side(matching: ["NYR"]) == nil)
    }

    @Test func onlyAFinishedGameHasALoser() {
        let final = game("1", .final, away: "PHI", home: "CHI", winner: "CHI")
        #expect(final.isLoser(final.away))
        #expect(!final.isLoser(final.home))

        let live = game("2", .live, away: "PHI", home: "CHI")
        #expect(!live.isLoser(live.away))
    }

    @Test func sectionsPinFavoritesThenOrderByState() {
        // Noon, so "an hour from now" is still today whenever the test runs.
        let now = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: .now)!
        let games = [
            game("final", .final, start: now - 7200),
            game("later", .upcoming, start: now + 3600),
            game("tomorrow", .upcoming, start: now + 2 * 86_400),
            game("live", .live, start: now - 1800),
            game("mine", .final, start: now - 9000, home: "CHI")
        ]
        let sections = GameSection.sections(for: games, favorites: ["CHI"], now: now)
        #expect(sections.map(\.group) == [.yourTeams, .live, .laterToday, .upcoming, .final])
        #expect(sections.first?.games.map(\.id) == ["mine"])
    }

    @Test func leagueRoundTripsThroughDeepLink() {
        for league in League.allCases {
            #expect(League(url: league.url) == league)
        }
        #expect(League(url: URL(string: "https://pablq.website/#nba")!) == nil)
    }

    @Test func teamDirectoryLoadsEveryLeagueWithColors() {
        #expect(TeamDirectory.teams(in: .nhl).count == 32)
        #expect(TeamDirectory.team(id: "nfl:LAR")?.name == "Rams")
        #expect(TeamDirectory.team("CHW", in: .mlb)?.displayName == "Chicago White Sox")
    }
}
