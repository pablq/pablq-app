//
//  Palette.swift
//  LatestScores
//

import SwiftUI

/// Two tones, shared with pablq.website: near-black ink on light cream, flipped
/// in dark mode. Text uses `.primary`/`.secondary`, so it follows along. The
/// watch is always dark, so it always gets the dark tones.
extension Color {
    static let paper = adaptive(light: (0xfa, 0xf8, 0xf2), dark: (0x0b, 0x0b, 0x0b))
    static let card = adaptive(light: (0xff, 0xfd, 0xf8), dark: (0x16, 0x16, 0x16))

    private static func adaptive(light: (Int, Int, Int), dark: (Int, Int, Int)) -> Color {
        #if os(watchOS)
        return Color(dark)
        #else
        return Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light) })
        #endif
    }
}

private extension Color {
    init(_ rgb: (Int, Int, Int)) {
        self.init(red: Double(rgb.0) / 255, green: Double(rgb.1) / 255, blue: Double(rgb.2) / 255)
    }
}

#if !os(watchOS)
private extension UIColor {
    convenience init(_ rgb: (Int, Int, Int)) {
        self.init(red: CGFloat(rgb.0) / 255, green: CGFloat(rgb.1) / 255, blue: CGFloat(rgb.2) / 255, alpha: 1)
    }
}
#endif
