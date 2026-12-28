//
//  SportPicker.swift
//  LatestScores
//

import SwiftUI

/// What the app opens to: four big sport icons. Nothing loads until one is
/// tapped; then the sports move into the icon row above the scores.
struct SportPicker: View {
    let pick: (League) -> Void

    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(spacing: 12), count: sizeClass == .regular ? 4 : 2), spacing: 12) {
                    ForEach(League.allCases) { league in
                        Button { pick(league) } label: {
                            // The square card sets the size; the symbol and name sit on top.
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.card)
                                .aspectRatio(1, contentMode: .fit)
                                .overlay {
                                    Image(systemName: league.symbol)
                                        .font(.system(size: 48))
                                }
                                .contentShape(.rect(cornerRadius: 20))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(league.abbreviation)
                    }
                }
                .padding()
            }
            .background(Color.paper)
            .navigationTitle("Latest Scores")
        }
    }
}

#Preview {
    SportPicker { _ in }
}
