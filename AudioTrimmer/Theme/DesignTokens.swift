import SwiftUI

// MARK: - Color Tokens

extension Color {
    static let keyTimeDefault = Color.pink
    static let keyTimeSelected = Color.yellow
    static let selectionBorderStart = Color.yellow
    static let waveformActive = Color.white
    static let waveformInactive = Color.gray
    static let playbackCurrent = Color.green
    static let buttonPlay = Color.blue
    static let buttonReset = Color.gray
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
    static let selectionWindowBorder: CGFloat = 3
}
