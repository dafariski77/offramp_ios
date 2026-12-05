import Foundation

struct LaunchPassStore {
    static let appGroupID = "group.com.straysheepdev.offramp"
    private static let passPrefix = "launchPass."
    private static let activeSessionStartKey = "activeSession.startTimestamp"
    private static let activeSessionBundleKey = "activeSession.bundleID"
    
    private let defaults: UserDefaults
    
    init(defaults: UserDefaults? = UserDefaults(suiteName: LaunchPassStore.appGroupID)) {
        guard let defaults else {
            fatalError("App Group '\(LaunchPassStore.appGroupID)' is not configured.")
        }
        self.defaults = defaults
    }
    
    /// Writes a short-lived pass (default 15 seconds) so the next Shortcuts trigger
    /// knows the app was already checked in and exits silently.
    func issueLaunchPass(for bundleID: String, ttlSeconds: TimeInterval = 15) {
        let expiresAt = Date().addingTimeInterval(ttlSeconds).timeIntervalSince1970
        defaults.set(expiresAt, forKey: Self.passPrefix + bundleID)
    }
    
    /// Returns `true` and consumes the pass if an unexpired pass exists for `bundleID`.
    func consumeLaunchPassIfValid(for bundleID: String) -> Bool {
        let key = Self.passPrefix + bundleID
        let expiresAt = defaults.double(forKey: key)
        guard expiresAt > 0 else { return false }
        
        // Always consume immediately so it is strictly single-use.
        defaults.removeObject(forKey: key)
        return Date().timeIntervalSince1970 <= expiresAt
    }
    
    func recordSessionStart(bundleID: String, at date: Date = .now) {
        defaults.set(date.timeIntervalSince1970, forKey: Self.activeSessionStartKey)
        defaults.set(bundleID, forKey: Self.activeSessionBundleKey)
    }
    
    func clearActiveSession() -> (bundleID: String, startedAt: Date)? {
        defer {
            defaults.removeObject(forKey: Self.activeSessionStartKey)
            defaults.removeObject(forKey: Self.activeSessionBundleKey)
        }
        let timestamp = defaults.double(forKey: Self.activeSessionStartKey)
        guard timestamp > 0,
              let bundleID = defaults.string(forKey: Self.activeSessionBundleKey) else {
            return nil
        }
        return (bundleID, Date(timeIntervalSince1970: timestamp))
    }
}
