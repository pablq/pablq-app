//
//  SelectTeamIntent.swift
//  LatestScores
//

import AppIntents
import WidgetKit

/// The team a widget or complication follows. Left empty, it follows your
/// first favorite team.
struct SelectTeamIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Team"
    static let description = IntentDescription("Follow one team's game.")

    @Parameter(title: "Team")
    var team: TeamEntity?

    init() {}

    init(team: TeamEntity?) {
        self.team = team
    }
}

struct TeamEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Team"
    static let defaultQuery = TeamQuery()

    let id: String
    let league: League
    let abbr: String
    let displayName: String

    init(_ team: Team) {
        id = team.id
        league = team.league
        abbr = team.abbr
        displayName = team.displayName
    }

    var team: Team? { TeamDirectory.team(abbr, in: league) }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(displayName)",
            subtitle: "\(league.abbreviation)",
            image: .init(systemName: league.symbol)
        )
    }
}

struct TeamQuery: EntityStringQuery {
    func entities(for identifiers: [TeamEntity.ID]) async throws -> [TeamEntity] {
        identifiers.compactMap(TeamDirectory.team(id:)).map(TeamEntity.init)
    }

    func entities(matching string: String) async throws -> IntentItemCollection<TeamEntity> {
        let matches = Self.allTeams.filter {
            $0.displayName.localizedCaseInsensitiveContains(string) || $0.league.abbreviation == string.uppercased()
        }
        return IntentItemCollection(items: matches.map(TeamEntity.init))
    }

    /// Favorites first, then every team by league.
    func suggestedEntities() async throws -> IntentItemCollection<TeamEntity> {
        let stored = Favorites.stored()
        let favorites = League.allCases.flatMap { league in
            (stored[league] ?? []).compactMap { TeamDirectory.team($0, in: league) }
        }
        var sections: [IntentItemSection<TeamEntity>] = []
        if !favorites.isEmpty {
            sections.append(IntentItemSection("Your teams", items: favorites.map { IntentItem(TeamEntity($0)) }))
        }
        for league in League.allCases {
            let items = TeamDirectory.teams(in: league).map { IntentItem(TeamEntity($0)) }
            sections.append(IntentItemSection("\(league.abbreviation)", items: items))
        }
        return IntentItemCollection(sections: sections)
    }

    private static var allTeams: [Team] {
        League.allCases.flatMap(TeamDirectory.teams(in:))
    }
}
