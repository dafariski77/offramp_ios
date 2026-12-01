import SwiftUI

struct AppCard<Content: View, Trailing: View>: View {
    private let eyebrow: String?
    private let systemImage: String?
    private let accentColor: Color
    private let backgroundColor: Color
    private let onTap: (() -> Void)?
    private let trailing: Trailing
    private let content: Content

    init(
        eyebrow: String? = nil,
        systemImage: String? = nil,
        accentColor: Color = AppTheme.accentTeal,
        onTap: (() -> Void)? = nil,
        backgroundColor: Color = .surfaceCard,
        @ViewBuilder trailing: () -> Trailing = { EmptyView() },
        @ViewBuilder content: () -> Content
    ) {
        self.eyebrow = eyebrow
        self.systemImage = systemImage
        self.accentColor = accentColor
        self.backgroundColor = backgroundColor
        self.onTap = onTap
        self.trailing = trailing()
        self.content = content()
    }

    var body: some View {
        Group {
            if let onTap {
                Button(action: onTap) {
                    cardSurface
                }
                .buttonStyle(AppTactileButtonStyle())
            } else {
                cardSurface
            }
        }
    }

    private var cardSurface: some View {
        VStack(alignment: .leading, spacing: 12) {
            if eyebrow != nil || systemImage != nil || Trailing.self != EmptyView.self {
                headerRow
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppTheme.cardPaddingH)
        .padding(.vertical, AppTheme.cardPaddingV)
        .background(backgroundColor)
        .clipShape(.rect(cornerRadius: AppTheme.cardRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous)
                .strokeBorder(AppTheme.hairlineBorder, lineWidth: 1)
        )
        .contentShape(.rect(cornerRadius: AppTheme.cardRadius, style: .continuous))
    }

    private var headerRow: some View {
        HStack(spacing: 8) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(accentColor)
                    .accessibilityHidden(true)
            }

            if let eyebrow {
                Text(eyebrow)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AppTheme.inkSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            trailing
        }
    }
}

// MARK: - Tabular Metric Row Helper
struct AppMetricValue: View {
    let value: String
    let unit: String?
    let caption: String

    init(_ value: String, unit: String? = nil, caption: String) {
        self.value = value
        self.unit = unit
        self.caption = caption
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.title2.weight(.semibold).monospacedDigit())
                    .foregroundStyle(AppTheme.inkPrimary)

                if let unit {
                    Text(unit)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.inkSecondary)
                }
            }

            Text(caption)
                .font(.footnote)
                .foregroundStyle(AppTheme.inkSecondary)
        }
        .accessibilityElement(children: .combine)
    }
}
