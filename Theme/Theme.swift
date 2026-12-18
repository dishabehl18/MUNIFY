//
//  Theme.swift
//  MUNIFY
//
//  Colours, spacing, radii, fonts and shared view modifiers.
//

import SwiftUI
import UIKit

// MARK: - THEME

enum Theme {
    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { trait in
            let hex = trait.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1)
        })
    }

    // Brand (same in light and dark)
    static let navy  = Color(red: 0.06, green: 0.12, blue: 0.24)
    static let navy2 = Color(red: 0.14, green: 0.23, blue: 0.40)
    static let gold  = Color(red: 0.89, green: 0.72, blue: 0.30)

    // Accents
    static let blue  = dynamic(light: 0x1A6BFF, dark: 0x4C8DFF)
    static let green = dynamic(light: 0x1E9E5A, dark: 0x3DD68C)
    static let red   = dynamic(light: 0xD93A3A, dark: 0xFF6B6B)
    static let error = Color(red: 1.0, green: 0.36, blue: 0.36)

    // Surfaces & text
    static let bg            = dynamic(light: 0xF4F6FA, dark: 0x0B0F17)
    static let card          = dynamic(light: 0xFFFFFF, dark: 0x1A2130)
    static let surfaceAlt    = dynamic(light: 0xEDF2FA, dark: 0x222B3A)
    static let bar           = dynamic(light: 0xFFFFFF, dark: 0x121823)
    static let tile          = dynamic(light: 0x2B3547, dark: 0x252E40)
    static let text          = dynamic(light: 0x0F1F3D, dark: 0xF2F5FA)
    static let textSecondary = dynamic(light: 0x6B7585, dark: 0x9AA5B8)
}

enum Spacing {
    static let s:  CGFloat = 8
    static let m:  CGFloat = 12
    static let l:  CGFloat = 16
    static let xl: CGFloat = 22
}

enum Radius {
    static let s: CGFloat = 8
    static let m: CGFloat = 14
    static let l: CGFloat = 20
}

extension Font {
    static let munLargeTitle = Font.system(size: 30, weight: .bold)
    static let munSection    = Font.system(size: 18, weight: .bold)
}

// MARK: - MODIFIERS

extension View {
    /// Rounded filled surface used for inputs, chips and small panels.
    func munSurface(radius: CGFloat = 12) -> some View {
        self
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Theme.textSecondary.opacity(0.15), lineWidth: 1)
            }
    }

    /// Padded card.
    func munCard(padding: CGFloat = Spacing.l) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .munSurface(radius: 18)
            .shadow(color: Theme.navy.opacity(0.045), radius: 12, x: 0, y: 5)
    }
}

struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - SECRETARY / EB DASHBOARD STYLE

enum MunifyTheme {
    static let navy = Theme.text
    static let navy2 = Theme.navy2
    static let gold = Theme.gold
    static let blue = Theme.blue
    static let green = Theme.green

    static let background = Theme.bg
    static let card = Theme.card
    static let surfaceAlt = Theme.surfaceAlt
    static let border = Theme.textSecondary.opacity(0.15)
    static let secondary = Theme.textSecondary
}
