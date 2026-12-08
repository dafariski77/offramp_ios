import SwiftUI
import SwiftData

struct SummaryView: View {
    @Bindable var viewModel: SummaryViewModel

    private var bedtimeText: String {
        String(format: "%02d:%02d", viewModel.preferences.targetBedtimeHour, viewModel.preferences.targetBedtimeMinute)
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text("7-Day Summary")
                .font(.largeTitle.bold())

            HorizontalDayStrip(selectedDate: $viewModel.selectedDate)

            ScrollView {
                VStack(spacing: 14) {
                    aiSummaryCard
                    rhythmCard
                    reflectionCard
                }
                .padding(.bottom, 20)
            }
        }
        .padding()
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .background(.canvasPrimary)
        .task(id: viewModel.selectedDate) {
            await viewModel.refreshAISummary()
        }
    }

    private var aiSummaryCard: some View {
        AppCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("AI BEHAVIORAL SUMMARY")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.inkSecondary)

                    Spacer()

                    AppBadge(
                        text: viewModel.isSleepProtected ? "Sleep Protected" : "Late-Night Drift",
                        systemImage: viewModel.isSleepProtected ? "checkmark" : "moon.stars",
                        style: viewModel.isSleepProtected ? .success : .warning
                    )
                }

                if let brief = viewModel.briefViewModel.brief {
                    Text(brief.headline)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.inkPrimary)

                    Text(brief.supportingDetail)
                        .font(.subheadline)
                        .foregroundStyle(.inkSecondary)
                } else {
                    Text("\(viewModel.dayTotalMinutes)m across \(viewModel.dayOpenCount) sessions — target wind-down \(bedtimeText).")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.inkPrimary)

                    Text(
                        viewModel.daySessions.isEmpty
                            ? "No short-form sessions logged for this day."
                            : "All sessions wrapped within your selected day window."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.inkSecondary)
                }
            }
        }
    }

    private var rhythmCard: some View {
        AppCard(eyebrow: "24-HOUR RHYTHM & APPS") {
            HourlyScrollingChartView(data: viewModel.hourlyEntries)
        }
    }

    private var reflectionCard: some View {
        AppCard(eyebrow: "LOGGED REFLECTION") {
            VStack(alignment: .leading, spacing: 14) {
                if let reflection = viewModel.dayReflection {
                    Text("\(reflection.moodRaw)  ·  \(reflection.dominantDriverRaw)")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.inkPrimary)

                    if !reflection.tomorrowIntention.isEmpty {
                        Text(reflection.tomorrowIntention)
                            .font(.subheadline)
                            .foregroundStyle(.inkSecondary)
                    }
                } else {
                    Text("No evening reflection logged for this date.")
                        .font(.subheadline)
                        .foregroundStyle(.inkSecondary)
                }

                AppBadge(
                    text: "\(viewModel.preferences.dailyPaceBudgetMinutes)m Daily Pace Budget",
                    systemImage: "gauge.with.dots.needle.33percent",
                    style: .custom(foreground: .accentPrimary),
                    size: .large
                )
            }
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: ScrollSession.self, UserPreferences.self, DailyReflection.self, configurations: config)
    let vm = SummaryViewModel(modelContext: container.mainContext)
    return SummaryView(viewModel: vm)
        .modelContainer(container)
}
