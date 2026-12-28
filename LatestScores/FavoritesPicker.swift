//
//  FavoritesPicker.swift
//  LatestScores
//

import SwiftUI

/// Pick any number of teams in a league. Their games are pinned to the top,
/// and the choices sync to Apple Watch and widgets.
struct FavoritesPicker: View {
    let league: League

    @State private var query = ""
    @Environment(\.dismiss) private var dismiss

    private var favorites: Favorites { .shared }

    private var teams: [Team] {
        let all = TeamDirectory.teams(in: league)
        guard !query.isEmpty else { return all }
        return all.filter { $0.displayName.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            List(teams) { team in
                Button {
                    favorites.toggle(team.abbr, in: league)
                } label: {
                    HStack(spacing: 12) {
                        TeamChip(team: team, size: 16)
                        Text("\(team.location == team.name ? "" : team.location + " ")\(Text(team.name).foregroundStyle(.secondary))")
                        Spacer()
                        if favorites.contains(team.abbr, in: league) {
                            Image(systemName: "checkmark")
                                .fontWeight(.semibold)
                                .accessibilityHidden(true)
                        }
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(favorites.contains(team.abbr, in: league) ? .isSelected : [])
                .listRowBackground(Color.card)
            }
            .scrollContentBackground(.hidden)
            .background(Color.paper)
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always))
            .navigationTitle("Your \(league.abbreviation) teams")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Clear") { favorites.clear(league) }
                        .disabled(favorites.teams(in: league).isEmpty)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    FavoritesPicker(league: .nhl)
}
