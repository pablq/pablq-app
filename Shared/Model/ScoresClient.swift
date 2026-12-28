//
//  ScoresClient.swift
//  LatestScores
//

import Foundation

struct ScoresClient: Sendable {
    var baseURL = URL(string: "https://pablq.website")!

    func games(for league: League) async throws -> [Game] {
        let url = baseURL.appending(path: "sports/\(league.rawValue)")
        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode([Game].self, from: data)
    }
}
