//
//  SportPicker.swift
//  LatestScores
//

import SwiftUI

/// What the app opens to: four big sport tiles. Nothing loads until one is
/// tapped; then the sports move into the tab bar.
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
                                    VStack(spacing: 14) {
                                        Image(systemName: league.symbol)
                                            .font(.system(size: 44))
                                            // Same box for every symbol, so the names line up.
                                            .frame(height: 56)
                                            .accessibilityHidden(true)
                                        Text(league.abbreviation)
                                            .font(.headline)
                                            .tracking(1.5)
                                    }
                                }
                                .contentShape(.rect(cornerRadius: 20))
                        }
                        .buttonStyle(.plain)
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
