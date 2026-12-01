import SwiftUI
import UIKit

enum AppTheme {
    // MARK: - Adaptive Semantic Surfaces
    static let canvasPrimary = Color(light: HexColor(0xF5F6F7), dark: HexColor(0x121417))
    static let surfaceCard = Color(light: HexColor(0xFFFFFF), dark: HexColor(0x1A1D22))
    static let surfaceSubtle = Color(light: HexColor(0xEEF0F2), dark: HexColor(0x23272E))
    static let hairlineBorder = Color(light: Color.black.opacity(0.08), dark: Color.white.opacity(0.09))

    // MARK: - Ink & Calm Accents
    static let inkPrimary = Color(light: HexColor(0x14171A), dark: HexColor(0xF1F3F5))
    static let inkSecondary = Color(light: HexColor(0x5A626A), dark: HexColor(0x98A1AB))
    static let accentTeal = Color(light: HexColor(0x3A7D7C), dark: HexColor(0x5CA4A3))
    static let accentAmber = Color(light: HexColor(0xC68818), dark: HexColor(0xD99B26))
    static let accentTerracotta = Color(light: HexColor(0xB8533B), dark: HexColor(0xC9644B))

    // MARK: - Spatial & Geometry Constants
    static let cardRadius: CGFloat = 16
    static let cardPaddingH: CGFloat = 18
    static let cardPaddingV: CGFloat = 16
    static let minTouchTarget: CGFloat = 44
}

// MARK: - Tactile Detent Button Style
struct AppTactileButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(reduceMotion ? 1.0 : (configuration.isPressed ? 0.98 : 1.0))
            .opacity(configuration.isPressed ? 0.90 : 1.0)
            .animation(.spring(response: 0.26, dampingFraction: 0.8), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, isPressed in
                if isPressed {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }
            }
    }
}

// MARK: - Hex Color Helpers
private struct HexColor {
    let r: Double, g: Double, b: Double
    init(_ hex: UInt32) {
        self.r = Double((hex >> 16) & 0xFF) / 255.0
        self.g = Double((hex >> 8) & 0xFF) / 255.0
        self.b = Double(hex & 0xFF) / 255.0
    }
}

private extension Color {
    init(light: HexColor, dark: HexColor) {
        self.init(
            light: Color(red: light.r, green: light.g, blue: light.b),
            dark: Color(red: dark.r, green: dark.g, blue: dark.b)
        )
    }

    init(light: Color, dark: Color) {
        self.init(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}
