import Foundation

struct PendingSessionRecord: Codable, Sendable {
    let id: UUID
    let bundleID: String
    let appDisplayName: String
    let startedAt: Date
    let endedAt: Date
    let sourceRaw: String // "nativeShortcuts", "safariWeb", "scheduledFocus"
    let clipsCount: Int
    let intentTag: String?
}

struct LaunchPassStore {
    static let appGroupID = "group.com.yourteam.offramp"
    private static let passPrefix = "launchPass."
    private static let activeSessionStartKey = "activeSession.startTimestamp"
    private static let activeSessionBundleKey = "activeSession.bundleID"
    private static let activeSessionNameKey = "activeSession.displayName"
    private static let activeSessionIntentKey = "activeSession.intentTag"
    private static let pendingSessionsKey = "pendingSessions.queue"
    private static let dailyOpenDateKey = "dailyOpen.dateString"
    private static let dailyOpenCountKey = "dailyOpen.count"

    private let defaults: UserDefaults

    init(defaults: UserDefaults? = UserDefaults(suiteName: LaunchPassStore.appGroupID)) {
        guard let defaults else {
            fatalError("App Group '\(LaunchPassStore.appGroupID)' is not configured.")
        }
        self.defaults = defaults
    }

    // MARK: - Launch Pass (Loop Breaker)

    func issueLaunchPass(for bundleID: String, ttlSeconds: TimeInterval = 15) {
        let expiresAt = Date().addingTimeInterval(ttlSeconds).timeIntervalSince1970
        defaults.set(expiresAt, forKey: Self.passPrefix + bundleID)
    }

    func consumeLaunchPassIfValid(for bundleID: String) -> Bool {
        let key = Self.passPrefix + bundleID
        let expiresAt = defaults.double(forKey: key)
        guard expiresAt > 0 else { return false }
        defaults.removeObject(forKey: key)
        return Date().timeIntervalSince1970 <= expiresAt
    }

    // MARK: - Daily Open Counter

    @discardableResult
    func incrementDailyOpenCount(on date: Date = .now) -> Int {
        let todayKey = Self.dayKey(for: date)
        let storedDay = defaults.string(forKey: Self.dailyOpenDateKey)
        let nextCount = (storedDay == todayKey) ? (defaults.integer(forKey: Self.dailyOpenCountKey) + 1) : 1
        defaults.set(todayKey, forKey: Self.dailyOpenDateKey)
        defaults.set(nextCount, forKey: Self.dailyOpenCountKey)
        return nextCount
    }

    func currentDailyOpenCount(on date: Date = .now) -> Int {
        let todayKey = Self.dayKey(for: date)
        guard defaults.string(forKey: Self.dailyOpenDateKey) == todayKey else { return 0 }
        return defaults.integer(forKey: Self.dailyOpenCountKey)
    }

    private static func dayKey(for date: Date) -> String {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return "\(comps.year ?? 0)-\(comps.month ?? 0)-\(comps.day ?? 0)"
    }

    // MARK: - Active Session & Pending Queue

    func recordSessionStart(
        bundleID: String,
        displayName: String,
        intentTag: String? = nil,
        at date: Date = .now
    ) {
        defaults.set(date.timeIntervalSince1970, forKey: Self.activeSessionStartKey)
        defaults.set(bundleID, forKey: Self.activeSessionBundleKey)
        defaults.set(displayName, forKey: Self.activeSessionNameKey)
        defaults.set(intentTag, forKey: Self.activeSessionIntentKey)
    }

    func clearAndEnqueueActiveSession(endedAt: Date = .now) -> PendingSessionRecord? {
        defer {
            defaults.removeObject(forKey: Self.activeSessionStartKey)
            defaults.removeObject(forKey: Self.activeSessionBundleKey)
            defaults.removeObject(forKey: Self.activeSessionNameKey)
            defaults.removeObject(forKey: Self.activeSessionIntentKey)
        }
        let timestamp = defaults.double(forKey: Self.activeSessionStartKey)
        guard timestamp > 0,
              let bundleID = defaults.string(forKey: Self.activeSessionBundleKey) else {
            return nil
        }

        let startedAt = Date(timeIntervalSince1970: timestamp)
        // Ignore sub-2-second accidental blips
        guard endedAt.timeIntervalSince(startedAt) >= 2 else { return nil }

        let displayName = defaults.string(forKey: Self.activeSessionNameKey) ?? bundleID
        let intentTag = defaults.string(forKey: Self.activeSessionIntentKey)

        let record = PendingSessionRecord(
            id: UUID(),
            bundleID: bundleID,
            appDisplayName: displayName,
            startedAt: startedAt,
            endedAt: endedAt,
            sourceRaw: "nativeShortcuts",
            clipsCount: 0,
            intentTag: intentTag
        )
        enqueuePendingSession(record)
        return record
    }

    func enqueuePendingSession(_ record: PendingSessionRecord) {
        var existing = loadPendingSessions()
        existing.append(record)
        if let data = try? JSONEncoder().encode(existing) {
            defaults.set(data, forKey: Self.pendingSessionsKey)
        }
    }

    func drainPendingSessions() -> [PendingSessionRecord] {
        let records = loadPendingSessions()
        defaults.removeObject(forKey: Self.pendingSessionsKey)
        return records
    }

    private func loadPendingSessions() -> [PendingSessionRecord] {
        guard let data = defaults.data(forKey: Self.pendingSessionsKey),
              let decoded = try? JSONDecoder().decode([PendingSessionRecord].self, from: data) else {
            return []
        }
        return decoded
    }
}
