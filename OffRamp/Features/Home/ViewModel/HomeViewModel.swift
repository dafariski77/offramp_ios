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
        TrackedSocialApp.allCases.map { app in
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
        todaySessions = service.fetchSessions(since: startOfDay, in: modelContext)
        service.syncTodayPaceSnapshot(
            sessions: todaySessions,
            dailyBudgetMinutes: preferences.dailyPaceBudgetMinutes
        )
    }

    func makeHistoryViewModel() -> HistoryViewModel {
        HistoryViewModel(modelContext: modelContext, service: service)
    }

    func makeReflectionViewModel() -> ReflectionViewModel {
        ReflectionViewModel(modelContext: modelContext, service: service)
    }
}
