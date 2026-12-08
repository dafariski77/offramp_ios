import Foundation
import SwiftData
#if canImport(WidgetKit)
import WidgetKit
#endif

@MainActor
final class SessionIngestionService {
    private let store: LaunchPassStore

    init(store: LaunchPassStore = LaunchPassStore()) {
        self.store = store
    }

    @discardableResult
    func ingestPendingSessions(into context: ModelContext) -> Int {
        let pending = store.drainPendingSessions()
        guard !pending.isEmpty else { return 0 }

        // Fetch most recent persisted session to detect <3 min rapid reopens
        var descriptor = FetchDescriptor<ScrollSession>(
            sortBy: [SortDescriptor(\.endedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        var lastEndedAt = (try? context.fetch(descriptor).first?.endedAt)

        let sorted = pending.sorted { $0.startedAt < $1.startedAt }
        for item in sorted {
            let isRapid: Bool
            if let prevEnd = lastEndedAt {
                isRapid = item.startedAt.timeIntervalSince(prevEnd) < 180
            } else {
                isRapid = false
            }

            let session = ScrollSession(
                id: item.id,
                bundleID: item.bundleID,
                appDisplayName: item.appDisplayName,
                startedAt: item.startedAt,
                endedAt: item.endedAt,
                sourceRaw: item.sourceRaw,
                clipsCount: item.clipsCount,
                intentTag: item.intentTag,
                isRapidReopen: isRapid
            )
            context.insert(session)
            lastEndedAt = max(lastEndedAt ?? item.endedAt, item.endedAt)
        }

        try? context.save()
        return sorted.count
    }

    func ensureDefaultPreferences(in context: ModelContext) -> UserPreferences {
        let descriptor = FetchDescriptor<UserPreferences>()
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let created = UserPreferences()
        context.insert(created)
        try? context.save()
        return created
    }

    func fetchSessions(since cutoff: Date, in context: ModelContext) -> [ScrollSession] {
        let predicate = #Predicate<ScrollSession> { $0.startedAt >= cutoff }
        let descriptor = FetchDescriptor<ScrollSession>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    func fetchReflections(since cutoff: Date, in context: ModelContext) -> [DailyReflection] {
        let predicate = #Predicate<DailyReflection> { $0.date >= cutoff }
        let descriptor = FetchDescriptor<DailyReflection>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    func savePreferences(
        dailyPaceBudgetMinutes: Int,
        targetBedtimeHour: Int,
        targetBedtimeMinute: Int,
        monitoredBundleIDs: [String]? = nil,
        preOpenCheckInEnabled: Bool? = nil,
        eveningAutoCounterEnabled: Bool? = nil,
        shortcutsConfigured: Bool? = nil,
        cooldownMinutes: Int? = nil,
        in context: ModelContext
    ) {
        let prefs = ensureDefaultPreferences(in: context)
        prefs.dailyPaceBudgetMinutes = dailyPaceBudgetMinutes
        prefs.targetBedtimeHour = targetBedtimeHour
        prefs.targetBedtimeMinute = targetBedtimeMinute
        if let monitoredBundleIDs {
            prefs.monitoredBundleIDs = monitoredBundleIDs
        }
        if let preOpenCheckInEnabled {
            prefs.preOpenCheckInEnabled = preOpenCheckInEnabled
        }
        if let eveningAutoCounterEnabled {
            prefs.eveningAutoCounterEnabled = eveningAutoCounterEnabled
        }
        if let shortcutsConfigured {
            prefs.shortcutsConfigured = shortcutsConfigured
        }
        if let cooldownMinutes {
            prefs.cooldownMinutes = cooldownMinutes
        }
        try? context.save()
    }

    func saveReflection(
        mood: ReflectionMood,
        driver: ScrollDriver,
        intention: String,
        date: Date = .now,
        in context: ModelContext
    ) {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        let key = String(format: "%04d-%02d-%02d", comps.year ?? 0, comps.month ?? 0, comps.day ?? 0)
        let entry = DailyReflection(
            dayKey: key,
            date: date,
            mood: mood,
            dominantDriver: driver,
            tomorrowIntention: intention
        )
        context.insert(entry)
        try? context.save()
    }

    func syncTodayPaceSnapshot(
        sessions: [ScrollSession],
        dailyBudgetMinutes: Int,
        date: Date = .now
    ) {
        let totalSeconds = sessions.reduce(0.0) { $0 + $1.durationSeconds }
        store.saveTodayPaceSnapshot(
            totalSeconds: totalSeconds,
            openCount: sessions.count,
            dailyBudgetMinutes: dailyBudgetMinutes,
            lastAppName: sessions.first?.appDisplayName,
            on: date
        )
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
    }
}
