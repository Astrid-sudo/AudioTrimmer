import SwiftUI
import UIKit

// MARK: - Adaptive Color Initializer

extension Color {
    /// Creates a color that resolves to `light` or `dark` based on the current color scheme.
    init(light: Color, dark: Color) {
        self.init(uiColor: UIColor(dynamicProvider: { traits in
            traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        }))
    }
}

// MARK: - Palette

enum Palette {
    /// #495867
    static let blueSlate    = Color(red: 0.286, green: 0.345, blue: 0.404)
    /// #577399
    static let glaucous     = Color(red: 0.341, green: 0.451, blue: 0.600)
    /// #bdd5ea
    static let paleSky      = Color(red: 0.741, green: 0.835, blue: 0.918)
    /// #f7f7ff
    static let ghostWhite   = Color(red: 0.969, green: 0.969, blue: 1.000)
    /// #F5A623
    static let warmAmber    = Color(red: 0.961, green: 0.651, blue: 0.137)
    /// #E08416
    static let mediumOrange = Color(red: 0.878, green: 0.518, blue: 0.086)
}

// MARK: - Color Tokens

extension Color {
    static let keyTimeDefault       = Palette.glaucous
    static let keyTimeSelected      = Color(light: Palette.mediumOrange, dark: Palette.warmAmber)
    static let selectionBorderStart = Color(light: Palette.mediumOrange, dark: Palette.warmAmber)
    static let selectionWindowBackground = Color.white.opacity(0.05)
    static let waveformActive       = Color(light: Palette.blueSlate,    dark: Palette.paleSky)
    static let waveformPlayed       = Color(light: Palette.blueSlate,    dark: Palette.ghostWhite)
    static let waveformInactive     = Color(light: Palette.paleSky,      dark: Palette.glaucous)
    static let playbackCurrent      = Color(light: Palette.mediumOrange, dark: Palette.warmAmber)
    static let textPrimary          = Color(light: Palette.blueSlate,    dark: Palette.ghostWhite)
    static let buttonPlay           = Color(light: Palette.blueSlate,    dark: Palette.glaucous)
    static let buttonReset          = Color.gray
}

// MARK: - Spacing Tokens

enum Spacing {
    static let small: CGFloat = 8
    static let medium: CGFloat = 16
    static let large: CGFloat = 24
}

// MARK: - Corner Radius Tokens

enum CornerRadius {
    static let minimal: CGFloat = 1
    static let small: CGFloat = 2
    static let medium: CGFloat = 4
    static let large: CGFloat = 8
    static let extraLarge: CGFloat = 12
}

// MARK: - Sizing Tokens

enum Sizing {
    static let keyTimeDot: CGFloat = 10
    static let keyTimeDotTapTarget: CGFloat = 20
    static let trackHeight: CGFloat = 4
    static let waveformHeight: CGFloat = 80
    static let waveformBarMaxHeight: CGFloat = 60
    static let waveformBarWidth: CGFloat = 3
    static let waveformBarSpacing: CGFloat = 2
    static let buttonWidth: CGFloat = 80
    static let buttonHeight: CGFloat = 40
    static let pickerHeight: CGFloat = 120
    static let selectionWindowBorderWidth: CGFloat = 5
    static let selectionWindowRatio: CGFloat = 1.0 / 3.0
}

// MARK: - View Modifiers

private struct CardPanelModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(Color.gray.opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.extraLarge))
    }
}

extension View {
    func cardPanel() -> some View {
        modifier(CardPanelModifier())
    }
}
