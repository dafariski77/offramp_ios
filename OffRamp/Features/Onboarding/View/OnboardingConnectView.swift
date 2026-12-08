//
//  OnboardingConnectView.swift
//  OffRamp
//
//  Created by Dafa Riski on 01/12/26.
//

import SwiftUI

struct OnboardingConnectView: View {
    @Environment(\.openURL) private var openURL
    @Binding var isZeroSetup: Bool
    @Binding var shortcutsConfigured: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("LIVE COUNTER TRIGGER")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.accentPrimary)

                    Text("Connect live counter.")
                        .font(.largeTitle.bold())
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("AUTOMATIC ON APP OPEN · RECOMMENDED")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.accentPrimary)

                        Text(
                            "1. Shortcuts -> Automation -> App\n2. Select TikTok & Instagram -> Is Opened\n3. Run 'Drift Check-In' (Ask Before: Off)"
                        )
                        .font(.footnote)
                        .lineSpacing(4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(.surfaceSubtitle, in: RoundedRectangle(cornerRadius: 12))

                        Button {
                            if let url = URL(string: "shortcuts://") {
                                openURL(url)
                            }
                        } label: {
                            Text("Open Shortcuts")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.inkPrimary, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)

                        Button {
                            shortcutsConfigured.toggle()
                        } label: {
                            HStack {
                                Image(systemName: shortcutsConfigured ? "checkmark.circle.fill" : "checkmark")
                                Text(shortcutsConfigured ? "Ready" : "Mark Ready")
                            }
                            .font(.headline)
                            .foregroundStyle(.accentSage)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.accentSage.opacity(0.2), in: RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                }

                AppCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ZERO-SETUP EVENING COUNTER")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.accentSage)

                        Toggle(isOn: $isZeroSetup) {
                            Text("Auto-start Lock Screen pacing timer at 22:30 without Shortcuts.")
                                .font(.subheadline)
                                .foregroundStyle(.inkSecondary)
                        }
                        .tint(.accentSage)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

#Preview {
    OnboardingConnectView(isZeroSetup: .constant(true), shortcutsConfigured: .constant(false))
}
