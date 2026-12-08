import Foundation
import Observation
import SwiftData

@Observable
@MainActor
final class SummaryViewModel {
    private let modelContext: ModelContext
    private let service: SessionIngestionService

    var selectedDate: Date = Calendar.current.startOfDay(for: .now) {
        didSet { loadDayData() }
    }

    private(set) var daySessions: [ScrollSession] = []
    private(set) var sevenDaySessions: [ScrollSession] = []
    private(set) var recentReflections: [DailyReflection] = []
    private(set) var dayReflection: DailyReflection?
    private(set) var preferences: UserPreferences = UserPreferences()
    let briefViewModel = BehavioralBriefViewModel()

    init(modelContext: ModelContext, service: SessionIngestionService? = nil) {
        self.modelContext = modelContext
        self.service = service ?? SessionIngestionService()
        loadDayData()
    }

    var dayTotalMinutes: Int {
        Int(daySessions.reduce(0.0) { $0 + $1.durationMinutes }.rounded())
    }

    var dayOpenCount: Int {
        daySessions.count
    }

    var isSleepProtected: Bool {
        let cal = Calendar.current
        let targetMinutes = preferences.targetBedtimeHour * 60 + preferences.targetBedtimeMinute
        return !daySessions.contains { session in
            let comps = cal.dateComponents([.hour, .minute], from: session.startedAt)
            let mins = (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
            return mins >= targetMinutes || mins < 240
        }
    }

    var hourlyEntries: [HourlyScrollEntry] {
        let cal = Calendar.current
        var grouped: [String: (hour: Int, platform: ScrollPlatform, minutes: Double)] = [:]

        for session in daySessions {
            let hour = cal.component(.hour, from: session.startedAt)
            let platform: ScrollPlatform
            switch session.bundleID {
            case TrackedSocialApp.tiktok.rawValue: platform = .tiktok
            case TrackedSocialApp.instagram.rawValue: platform = .reels
            default: platform = .ytShorts
            }
            let key = "\(hour)-\(platform.rawValue)"
            let current = grouped[key]?.minutes ?? 0
            grouped[key] = (hour, platform, current + max(1.0, session.durationMinutes))
        }

        return grouped.values
            .sorted {
                if $0.hour != $1.hour { return $0.hour < $1.hour }
                return $0.platform.rawValue < $1.platform.rawValue
            }
            .map { HourlyScrollEntry(hour: $0.hour, platform: $0.platform, minutes: $0.minutes) }
    }

    func loadDayData() {
        preferences = service.ensureDefaultPreferences(in: modelContext)
        let cal = Calendar.current
        let dayStart = cal.startOfDay(for: selectedDate)
        let dayEnd = cal.date(byAdding: .day, value: 1, to: dayStart) ?? dayStart.addingTimeInterval(86400)
        let sevenDaysAgo = cal.date(byAdding: .day, value: -7, to: cal.startOfDay(for: .now)) ?? dayStart

        sevenDaySessions = service.fetchSessions(since: sevenDaysAgo, in: modelContext)
        daySessions = sevenDaySessions.filter { $0.startedAt >= dayStart && $0.startedAt < dayEnd }
        recentReflections = service.fetchReflections(since: sevenDaysAgo, in: modelContext)
        dayReflection = recentReflections.first { cal.isDate($0.date, inSameDayAs: dayStart) }
    }

    func refreshAISummary() async {
        loadDayData()
        await briefViewModel.refreshBrief(
            sessions: sevenDaySessions,
            reflections: recentReflections,
            preferences: preferences
        )
    }
}
