import SwiftUI
import UIKit

enum AppTheme {
    // MARK: - Adaptive Semantic Surfaces (Precision Chronograph & Editorial Ink)
    static let canvasPrimary = Color.canvasPrimary
    static let surfaceCard = Color.surfaceCard
    static let surfaceSubtle = Color.surfaceSubtitle
    static let hairlineBorder = Color.hairlineBorder

    // MARK: - Ink & Calm Accents
    static let inkPrimary = Color.inkPrimary
    static let inkSecondary = Color.inkSecondary
    static let accentSignal = Color.accentPrimary
    static let accentVerdigris = Color.accentSage
    static let accentAmber = Color.accentOchre
    static let accentTeal = Color.accentSage
    static let accentTerracotta = Color.accentPrimary

    // MARK: - Spatial & Geometry Constants
    static let cardRadius: CGFloat = 18
    static let cardPaddingH: CGFloat = 18
    static let cardPaddingV: CGFloat = 18
    static let minTouchTarget: CGFloat = 44
}

enum ChronoColor {
    static let canvasPrimary = AppTheme.canvasPrimary
    static let surfaceCard = AppTheme.surfaceCard
    static let surfaceSubtle = AppTheme.surfaceSubtle
    static let hairlineBorder = AppTheme.hairlineBorder
    static let inkPrimary = AppTheme.inkPrimary
    static let inkSecondary = AppTheme.inkSecondary
    static let accentSignal = AppTheme.accentSignal
    static let accentVerdigris = AppTheme.accentVerdigris
    static let accentAmber = AppTheme.accentAmber
}

struct ChronoCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(AppTheme.cardPaddingH)
            .background(ChronoColor.surfaceCard, in: RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous)
                    .strokeBorder(ChronoColor.hairlineBorder, lineWidth: 1)
            )
    }
}

extension View {
    func chronoCard() -> some View {
        modifier(ChronoCardModifier())
    }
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
