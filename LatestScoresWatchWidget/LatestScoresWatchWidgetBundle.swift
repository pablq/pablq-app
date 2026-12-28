//
//  LatestScoresWatchWidgetBundle.swift
//  LatestScoresWatchWidget
//

import SwiftUI
import WidgetKit

/// Watch complications: the same team widget, in accessory sizes.
@main
struct LatestScoresWatchWidgetBundle: WidgetBundle {
    var body: some Widget {
        TeamWidget()
    }
}
