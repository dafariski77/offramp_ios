import SwiftUI

struct AppBadgeStyle {
    var foreground: Color
    var background: Color
    var border: Color? = nil

    // Semantic presets
    static let neutral = AppBadgeStyle(
        foreground: .secondary,
        background: Color(.secondarySystemFill)
    )

    static let accent = AppBadgeStyle(
        foreground: .accentColor,
        background: Color.accentColor.opacity(0.14)
    )

    static let success = AppBadgeStyle(
        foreground: .green,
        background: .green.opacity(0.14)
    )

    static let warning = AppBadgeStyle(
        foreground: .orange,
        background: .orange.opacity(0.14)
    )

    static let danger = AppBadgeStyle(
        foreground: .red,
        background: .red.opacity(0.14)
    )

    static func custom(
        foreground: Color,
        background: Color? = nil,
        border: Color? = nil
    ) -> AppBadgeStyle {
        AppBadgeStyle(
            foreground: foreground,
            background: background ?? foreground.opacity(0.14),
            border: border
        )
    }
}

enum AppBadgeSize {
    case small, regular, large

    var font: Font {
        switch self {
        case .small: .caption2.weight(.semibold)
        case .regular: .caption.weight(.semibold)
        case .large: .subheadline.weight(.semibold)
        }
    }

    var horizontalPadding: CGFloat {
        switch self {
        case .small: 7
        case .regular: 10
        case .large: 12
        }
    }

    var verticalPadding: CGFloat {
        switch self {
        case .small: 3
        case .regular: 5
        case .large: 6
        }
    }
}
struct AppBadge: View {
    let text: String
    var systemImage: String? = nil
    var showDot: Bool = false
    var style: AppBadgeStyle = .neutral
    var size: AppBadgeSize = .regular
    var cornerRadius: CGFloat? = nil

    var body: some View {
        HStack(spacing: 5) {
            if showDot {
                Circle()
                    .fill(style.foreground)
                    .frame(width: 6, height: 6)
            }

            if let systemImage {
                Image(systemName: systemImage)
                    .imageScale(.small)
            }

            Text(text)
                .lineLimit(1)
        }
        .font(size.font)
        .foregroundStyle(style.foreground)
        .padding(.horizontal, size.horizontalPadding)
        .padding(.vertical, size.verticalPadding)
        .background {
            badgeBackground
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var badgeBackground: some View {
        if let cornerRadius {
            let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            shape
                .fill(style.background)
                .overlay {
                    if let border = style.border {
                        shape.strokeBorder(border, lineWidth: 1)
                    }
                }
        } else {
            let shape = Capsule()
            shape
                .fill(style.background)
                .overlay {
                    if let border = style.border {
                        shape.strokeBorder(border, lineWidth: 1)
                    }
                }
        }
    }
}
