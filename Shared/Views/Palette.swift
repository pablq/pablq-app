//
//  Palette.swift
//  LatestScores
//

import SwiftUI

/// The two colorways of the LS scoreboard mark, shared with pablq.website:
/// Paper in light mode (ink on off-white) and Night game in dark mode (amber on
/// charcoal). The watch is always dark, so it always gets Night game.
extension Color {
    static let paper = adaptive(light: "f2f0ea", dark: "17191f")
    static let card = adaptive(light: "fcfbf7", dark: "21242b")
    /// Live games: dark amber on paper, scoreboard amber at night.
    static let live = adaptive(light: "9a5a00", dark: "ffc14d")

    /// A team color, lifted to charcoal in dark mode when it is near black,
    /// so black and navy halves stay visible on dark backgrounds.
    static func team(hex: String) -> Color? {
        guard let rgb = RGB(hex: hex) else { return nil }
        #if os(watchOS)
        return Color(rgb.liftedForDark)
        #else
        return Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(rgb.liftedForDark) : UIColor(rgb) })
        #endif
    }

    private static func adaptive(light: String, dark: String) -> Color {
        let light = RGB(hex: light)!, dark = RGB(hex: dark)!
        #if os(watchOS)
        return Color(dark)
        #else
        return Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light) })
        #endif
    }
}

/// An sRGB color from a six-digit hex string such as "e31937".
private struct RGB {
    var red, green, blue: Double

    init?(hex: String) {
        guard hex.count == 6, let value = UInt32(hex, radix: 16) else { return nil }
        red = Double((value >> 16) & 0xff) / 255
        green = Double((value >> 8) & 0xff) / 255
        blue = Double(value & 0xff) / 255
    }

    /// Perceived lightness (OKLab L), 0 for black and 1 for white.
    var lightness: Double {
        func linear(_ c: Double) -> Double { c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
        let (r, g, b) = (linear(red), linear(green), linear(blue))
        let l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
        let m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
        let s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
        return 0.2104542553 * l + 0.7936177850 * m - 0.0040720405 * s
    }

    /// Mixes in just enough white to reach charcoal (the website uses the same 0.42).
    var liftedForDark: RGB {
        var color = self, mix = 0.0
        while color.lightness < 0.42, mix < 1 {
            mix += 0.02
            color.red = red + (1 - red) * mix
            color.green = green + (1 - green) * mix
            color.blue = blue + (1 - blue) * mix
        }
        return color
    }
}

private extension Color {
    init(_ rgb: RGB) { self.init(red: rgb.red, green: rgb.green, blue: rgb.blue) }
}

#if !os(watchOS)
private extension UIColor {
    convenience init(_ rgb: RGB) { self.init(red: rgb.red, green: rgb.green, blue: rgb.blue, alpha: 1) }
}
#endif
