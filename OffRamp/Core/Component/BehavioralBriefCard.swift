import SwiftUI

struct BehavioralBriefCard: View {
    let brief: BehavioralBriefModel
    let isApplied: Bool
    let onApplyAction: () -> Void

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("PATTERN INSIGHT")
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(0.8)
                        .foregroundStyle(.inkSecondary)

                    Spacer()

                    AppBadge(
                        text: brief.patternBadge,
                        systemImage: brief.sfSymbol,
                        style: .custom(foreground: .accentSage)
                    )
                }

                Text(brief.headline)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.inkPrimary)

                Text(brief.supportingDetail)
                    .font(.subheadline)
                    .foregroundStyle(.inkSecondary)

                Button(action: onApplyAction) {
                    Text(isApplied ? "Applied" : brief.ctaTitle)
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.bordered)
                .tint(isApplied ? .accentSage : .accentPrimary)
                .disabled(isApplied)
                .padding(.top, 2)
            }
        }
    }
}
