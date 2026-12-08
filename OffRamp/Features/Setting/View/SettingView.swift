//
//  SettingView.swift
//  OffRamp
//
//  Created by Dafa Riski on 03/12/26.
//

import SwiftData
import SwiftUI

struct SettingView: View {
    @Bindable var viewModel: SettingViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Daily Baseline")
                    .font(.largeTitle.bold())

                monitoredAppsCard
                dailyPaceCard
                windDownCard
                automationCard
                focusShieldCard

                Button {
                    viewModel.savePreferences()
                } label: {
                    Text(viewModel.savedConfirmation ? "Saved" : "Save")
                }
                .buttonStyle(.primary)
                .clipShape(.capsule)
                .padding(.top, 8)
            }
            .padding()
        }
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .background(.canvasPrimary)
        .onAppear {
            viewModel.loadPreferences()
        }
    }

    private var monitoredAppsCard: some View {
        AppCard(eyebrow: "APPS TO MONITOR") {
            VStack(spacing: 0) {
                ForEach(viewModel.availableApps, id: \.self) { app in
                    let isSelected = viewModel.selectedApps.contains(app)

                    Button {
                        viewModel.toggleApp(app)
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

                    if app != viewModel.availableApps.last {
                        Divider()
                    }
                }
            }
        }
    }

    private var dailyPaceCard: some View {
        AppCard(eyebrow: "DAILY SHORT-FORM PACE") {
            HStack(alignment: .center, spacing: 14) {
                ForEach(viewModel.dailyPaces, id: \.self) { pace in
                    SelectionChip(
                        title: "\(pace)m",
                        isSelected: viewModel.selectedPace == pace,
                        action: {
                            viewModel.selectedPace = pace
                        }
                    )
                }
            }
        }
    }

    private var windDownCard: some View {
        AppCard(eyebrow: "PROTECT SLEEP AFTER") {
            HStack(alignment: .center) {
                Text("Evening Wind-Down")
                    .font(.headline.weight(.semibold))

                Spacer()

                DatePicker(
                    "Evening Wind-Down",
                    selection: $viewModel.sleepTime,
                    displayedComponents: [.hourAndMinute]
                )
                .labelsHidden()
            }
        }
    }

    private var automationCard: some View {
        AppCard(eyebrow: "TRACKING & CHECK-INS") {
            VStack(spacing: 12) {
                Toggle("Evening Auto Counter", isOn: $viewModel.eveningAutoCounterEnabled)
                    .font(.subheadline.weight(.semibold))
                    .tint(.accentPrimary)

                Divider()

                Toggle("Pre-Open Check-In", isOn: $viewModel.preOpenCheckInEnabled)
                    .font(.subheadline.weight(.semibold))
                    .tint(.accentPrimary)
            }
        }
    }

    private var focusShieldCard: some View {
        AppCard(eyebrow: "FOCUS & WIND-DOWN") {
            VStack(alignment: .leading, spacing: 12) {
                Button("Schedule Evening Wind-Down Live Activity") {
                    viewModel.scheduleEveningWindDown()
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.accentPrimary)

                Divider()

                Button("Enable Defensive 30m Focus Shield") {
                    Task {
                        await viewModel.startDefensiveFocusBlock(durationMinutes: 30)
                    }
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.accentSage)

                if let status = viewModel.shieldStatusText {
                    Text(status)
                        .font(.caption)
                        .foregroundStyle(.inkSecondary)
                }
            }
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: ScrollSession.self, UserPreferences.self, DailyReflection.self, configurations: config)
    let vm = SettingViewModel(modelContext: container.mainContext)
    return SettingView(viewModel: vm)
        .modelContainer(container)
}
