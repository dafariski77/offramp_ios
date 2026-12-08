//
//  OnboardingBaselineView.swift
//  OffRamp
//
//  Created by Dafa Riski on 01/12/26.
//

import SwiftUI

struct OnboardingBaselineView: View {
    @Binding var selectedApps: Set<TrackedSocialApp>
    @Binding var selectedPace: Int
    @Binding var sleepTime: Date

    private let dailyPaces: [Int] = [30, 45, 60]

    private func toggleSelection(for app: TrackedSocialApp) {
        if selectedApps.contains(app) {
            guard selectedApps.count > 1 else { return }
            selectedApps.remove(app)
        } else {
            selectedApps.insert(app)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("YOUR BASELINE")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.accentPrimary)

                    Text("Set your daily baseline.")
                        .font(.largeTitle.bold())
                }

                AppCard(eyebrow: "APPS TO MONITOR") {
                    VStack(spacing: 0) {
                        ForEach(TrackedSocialApp.allCases, id: \.self) { app in
                            let isSelected = selectedApps.contains(app)

                            Button {
                                toggleSelection(for: app)
                            } label: {
                                HStack {
                                    Text(app.displayName)
                                        .foregroundStyle(.inkPrimary)
                                    Spacer()
                                    if isSelected {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.accentPrimary)
                                    }
                                }
                                .font(.headline.weight(.semibold))
                                .padding(.vertical, 10)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            if app != TrackedSocialApp.allCases.last {
                                Divider()
                            }
                        }
                    }
                }

                AppCard(eyebrow: "DAILY SHORT-FORM PACE") {
                    HStack(alignment: .center, spacing: 14) {
                        ForEach(dailyPaces, id: \.self) { pace in
                            SelectionChip(
                                title: "\(pace)m",
                                isSelected: selectedPace == pace,
                                action: {
                                    selectedPace = pace
                                }
                            )
                        }
                    }
                }

                AppCard(eyebrow: "PROTECT SLEEP AFTER") {
                    HStack(alignment: .center) {
                        Text("Evening Wind-Down")
                            .font(.headline.weight(.semibold))

                        Spacer()

                        DatePicker(
                            "Evening Wind-Down",
                            selection: $sleepTime,
                            displayedComponents: [.hourAndMinute]
                        )
                        .labelsHidden()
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
    OnboardingBaselineView(
        selectedApps: .constant(Set(TrackedSocialApp.allCases)),
        selectedPace: .constant(45),
        sleepTime: .constant(.now)
    )
}
