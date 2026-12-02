import SwiftUI

struct AppButtonStyle: ButtonStyle {
    var backgroundColor: Color = .accentPrimary
    var foregroundColor: Color = .white
    var verticalPadding: CGFloat = 16
    var horizontalPadding: CGFloat = 16
    var cornerRadius: CGFloat = 12
    var borderColor: Color? = nil
    var fullWidth: Bool = true

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(isEnabled ? foregroundColor : foregroundColor.opacity(0.6))
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .padding(.vertical, verticalPadding)
            .padding(.horizontal, horizontalPadding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(isEnabled ? backgroundColor : backgroundColor.opacity(0.4))
            )
            .overlay {
                if let borderColor {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(borderColor, lineWidth: 1.5)
                }
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == AppButtonStyle {
    static var primary: AppButtonStyle {
        AppButtonStyle()
    }

    static var secondary: AppButtonStyle {
        AppButtonStyle(
            backgroundColor: Color(.secondarySystemBackground),
            foregroundColor: .inkPrimary,
            borderColor: Color(.separator)
        )
    }

    static var destructive: AppButtonStyle {
        AppButtonStyle(
            backgroundColor: .red,
            foregroundColor: .white
        )
    }

    static func custom(
        background: Color,
        foreground: Color = .white,
        verticalPadding: CGFloat = 16,
        cornerRadius: CGFloat = 12,
        fullWidth: Bool = true
    ) -> AppButtonStyle {
        AppButtonStyle(
            backgroundColor: background,
            foregroundColor: foreground,
            verticalPadding: verticalPadding,
            cornerRadius: cornerRadius,
            fullWidth: fullWidth
        )
    }
}
