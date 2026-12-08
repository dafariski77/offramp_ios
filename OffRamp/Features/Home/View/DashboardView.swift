//
//  DashboardView.swift
//  OffRamp
//
//  Created by Dafa Riski on 03/12/26.
//

import SwiftUI
import SwiftData

struct DashboardView: View {
    @Bindable var viewModel: HomeViewModel
    @State private var briefViewModel = BehavioralBriefViewModel()

    private var paceColor: Color {
        switch viewModel.paceStatus {
        case .overPace: return .accentPrimary
        case .approachingPace: return .accentOchre
        case .withinPace: return .accentSage
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("OffRamp")
                    .font(.largeTitle.bold())

                VStack(alignment: .leading, spacing: 12) {
                    paceCard
                    insightSection
                    monitoredAppsCard
                    eveningReflectionButton
                }
            }
            .padding()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.canvasPrimary)
        .task(id: viewModel.todaySessions.count) {
            await briefViewModel.refreshBrief(
                sessions: viewModel.sevenDaySessions,
                reflections: viewModel.recentReflections,
                preferences: viewModel.preferences
            )
        }
        .sheet(isPresented: $viewModel.showHistory) {
            HistoryView(viewModel: viewModel.makeHistoryViewModel(), showsDismissButton: true)
        }
    }

    private var paceCard: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("TODAY'S PACE")
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(0.8)
                        .foregroundStyle(.inkSecondary)

                    Spacer()

                    AppBadge(
                        text: viewModel.paceStatus == .overPace
                            ? "Over Pace"
                            : "Within \(viewModel.preferences.dailyPaceBudgetMinutes)m Pace",
                        systemImage: viewModel.paceStatus == .overPace
                            ? "exclamationmark.circle"
                            : "checkmark.circle",
                        style: .custom(foreground: paceColor)
                    )
                }

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(viewModel.totalTodayMinutes)m")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.inkPrimary)

                    Text("across \(viewModel.todayOpenCount) opens")
                        .foregroundStyle(.inkSecondary)
                        .font(.subheadline)
                }

                ProgressView(value: min(viewModel.paceRatio, 1.0))
                    .progressViewStyle(
                        CustomBarProgressStyle(
                            activeColor: paceColor,
                            inactiveColor: Color(.surfaceSubtitle),
                            height: 9,
                            cornerRadius: 999
                        )
                    )
            }
        }
    }

    @ViewBuilder
    private var insightSection: some View {
        if let brief = briefViewModel.brief {
            BehavioralBriefCard(
                brief: brief,
                isApplied: briefViewModel.isApplied,
                onApplyAction: {
                    viewModel.applyBriefAction(briefViewModel)
                }
            )
        } else {
            AppCard(eyebrow: "PATTERN INSIGHT") {
                Text(
                    viewModel.todaySessions.isEmpty
                        ? "Open TikTok or Instagram via Shortcuts to log your first session."
                        : "\(viewModel.rapidReopenCount) rapid reopens (<3m) recorded today."
                )
                .font(.title3.weight(.semibold))
            }
        }
    }

    private var monitoredAppsCard: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("MONITORED APPS")
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(0.8)
                        .foregroundStyle(.inkSecondary)

                    Spacer()

                    Button("History") {
                        viewModel.showHistory = true
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.accentPrimary)
                }

                VStack(spacing: 0) {
                    ForEach(viewModel.appBreakdowns) { summary in
                        HStack {
                            Text(summary.displayName)
                                .font(.headline.weight(.semibold))

                            Spacer()

                            Text("\(summary.minutes)m · \(summary.openCount) opens")
                                .foregroundStyle(.inkSecondary)
                                .font(.subheadline.monospacedDigit())
                        }
                        .padding(.vertical, 10)

                        if summary.id != viewModel.appBreakdowns.last?.id {
                            Divider()
                        }
                    }
                }
            }
        }
    }

    private var eveningReflectionButton: some View {
        Button {
            viewModel.showReflection = true
        } label: {
            Text("Evening Reflection")
                .font(.system(size: 16, weight: .semibold))
                .frame(maxWidth: .infinity, minHeight: 52)
        }
        .buttonStyle(.primary)
        .clipShape(.capsule)
        .padding(.top, 4)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: ScrollSession.self, UserPreferences.self, DailyReflection.self, configurations: config)
    let viewModel = HomeViewModel(modelContext: container.mainContext)

    return DashboardView(viewModel: viewModel)
        .modelContainer(container)
}
