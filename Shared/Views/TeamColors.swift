//
//  TeamColors.swift
//  LatestScores
//

import SwiftUI

/// A team's primary and secondary colors, split diagonally. The hairline ring
/// keeps white or black halves visible against any background.
struct TeamChip: View {
    let team: Team?
    var size: CGFloat = 12

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size / 4)
        shape
            .fill(
                LinearGradient(
                    stops: [
                        .init(color: team?.primary ?? .gray, location: 0.5),
                        .init(color: team?.secondary ?? .gray, location: 0.5)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay { shape.strokeBorder(.gray.opacity(0.35), lineWidth: 1) }
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// The band across the top of a favorite team's card: primary color, then secondary.
struct TeamStripe: View {
    let team: Team

    var body: some View {
        LinearGradient(
            stops: [
                .init(color: team.primary, location: 0.65),
                .init(color: team.secondary, location: 0.65)
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
        .overlay(alignment: .bottom) {
            Rectangle().fill(.gray.opacity(0.35)).frame(height: 0.5)
        }
        .accessibilityHidden(true)
    }
}
