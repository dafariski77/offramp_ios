// HomeViewModel.swift (Main App)
import Foundation
import Observation
import SwiftData

enum PaceStatus {
    case withinPace
    case approachingPace
    case overPace
}

struct AppUsageSummary: Identifiable {
    let id: String
    let displayName: String
    let minutes: Int
    let openCount: Int
}

@Observable
@MainActor
final class HomeViewModel {
    private let modelContext: ModelContext
    private let service: SessionIngestionService

    private(set) var todaySessions: [ScrollSession] = []
    private(set) var sevenDaySessions: [ScrollSession] = []
    private(set) var recentReflections: [DailyReflection] = []
    private(set) var preferences: UserPreferences = UserPreferences()
    var showHistory = false
    var showReflection = false

    init(modelContext: ModelContext, service: SessionIngestionService? = nil) {
        self.modelContext = modelContext
        self.service = service ?? SessionIngestionService()
        refresh()
    }

    var totalTodayMinutes: Int {
        Int(todaySessions.reduce(0.0) { $0 + $1.durationMinutes }.rounded())
    }

    var todayOpenCount: Int {
        todaySessions.count
    }

    var rapidReopenCount: Int {
        todaySessions.filter(\.isRapidReopen).count
    }

    var paceRatio: Double {
        guard preferences.dailyPaceBudgetMinutes > 0 else { return 0 }
        return Double(totalTodayMinutes) / Double(preferences.dailyPaceBudgetMinutes)
    }

    var paceStatus: PaceStatus {
        if paceRatio > 1.0 { return .overPace }
        if paceRatio >= 0.75 { return .approachingPace }
        return .withinPace
    }

    var appBreakdowns: [AppUsageSummary] {
        let monitored = preferences.monitoredBundleIDs
        let apps = monitored.isEmpty
            ? TrackedSocialApp.allCases
            : TrackedSocialApp.allCases.filter { monitored.contains($0.rawValue) }

        return apps.map { app in
            let appSessions = todaySessions.filter { $0.bundleID == app.rawValue }
            let mins = Int(appSessions.reduce(0.0) { $0 + $1.durationMinutes }.rounded())
            return AppUsageSummary(
                id: app.rawValue,
                displayName: app.displayName,
                minutes: mins,
                openCount: appSessions.count
            )
        }
    }

    func onSceneActive() {
        _ = service.ingestPendingSessions(into: modelContext)
        refresh()
    }

    func refresh() {
        preferences = service.ensureDefaultPreferences(in: modelContext)
        let startOfDay = Calendar.current.startOfDay(for: .now)
        let sevenDaysAgo = Calendar.current.date(byAdding: .day, value: -7, to: startOfDay) ?? startOfDay
        todaySessions = service.fetchSessions(since: startOfDay, in: modelContext)
        sevenDaySessions = service.fetchSessions(since: sevenDaysAgo, in: modelContext)
        recentReflections = service.fetchReflections(since: sevenDaysAgo, in: modelContext)
        service.syncTodayPaceSnapshot(
            sessions: todaySessions,
            dailyBudgetMinutes: preferences.dailyPaceBudgetMinutes
        )
    }

    func applyBriefAction(_ briefViewModel: BehavioralBriefViewModel) {
        briefViewModel.applySuggestedAction(to: preferences, in: modelContext)
        refresh()
    }

    func updatePreferences(
        dailyPaceBudgetMinutes: Int,
        targetBedtimeHour: Int,
        targetBedtimeMinute: Int
    ) {
        service.savePreferences(
            dailyPaceBudgetMinutes: dailyPaceBudgetMinutes,
            targetBedtimeHour: targetBedtimeHour,
            targetBedtimeMinute: targetBedtimeMinute,
            in: modelContext
        )
        refresh()
    }

    func makeSummaryViewModel() -> SummaryViewModel {
        SummaryViewModel(modelContext: modelContext, service: service)
    }

    func makeHistoryViewModel() -> HistoryViewModel {
        HistoryViewModel(modelContext: modelContext, service: service)
    }

    func makeReflectionViewModel() -> ReflectionViewModel {
        ReflectionViewModel(modelContext: modelContext, service: service)
    }

    func makeSettingViewModel() -> SettingViewModel {
        SettingViewModel(
            modelContext: modelContext,
            service: service,
            onPreferencesSaved: { [weak self] in
                self?.refresh()
            }
        )
    }
}
