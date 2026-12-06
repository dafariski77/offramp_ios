import ActivityKit
import AppIntents
import UIKit
import WidgetKit

enum TrackedSocialApp: String, AppEnum {
    case tiktok = "com.zhiliaoapp.musically"
    case instagram = "com.burbn.instagram"
    case youtube = "com.google.ios.youtube"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Tracked App"
    static var caseDisplayRepresentations: [TrackedSocialApp: DisplayRepresentation] = [
        .tiktok: "TikTok",
        .instagram: "Instagram",
        .youtube: "YouTube"
    ]

    var urlScheme: URL? {
        switch self {
        case .tiktok: return URL(string: "snssdk1233://")
        case .instagram: return URL(string: "instagram://")
        case .youtube: return URL(string: "youtube://")
        }
    }

    var displayName: String {
        switch self {
        case .tiktok: return "TikTok"
        case .instagram: return "Instagram"
        case .youtube: return "YouTube"
        }
    }
}

struct TrackerIntent: AppIntent {
    static var title: LocalizedStringResource = "Drift Check-In"
    static var description = IntentDescription("Starts an offline Live Activity session timer.")
    static var supportedModes: IntentModes = [.background, .foreground(.dynamic)]

    @Parameter(title: "App")
    var app: TrackedSocialApp

    @Parameter(title: "Soft Budget (Minutes)", default: 15)
    var softBudgetMinutes: Int

    @MainActor
    func perform() async throws -> some IntentResult {
        let store = LaunchPassStore()

        // 1. Break the Shortcuts redirect loop if we just handed off to the target app.
        if store.consumeLaunchPassIfValid(for: app.rawValue) {
            return .result()
        }

        // 2. Otherwise, surface briefly so Activity.request() is allowed in foreground.
        try await continueInForeground(alwaysConfirm: false)

        let now = Date()
        // Flush any unclosed prior session so back-to-back app switches aren't lost
        _ = store.clearAndEnqueueActiveSession(endedAt: now)
        for existing in Activity<TrackerActivityAttributes>.activities {
            await existing.end(nil, dismissalPolicy: .immediate)
        }

        let budgetEnd = now.addingTimeInterval(TimeInterval(softBudgetMinutes * 60))
        let openCount = store.incrementDailyOpenCount(on: now)
        store.recordSessionStart(bundleID: app.rawValue, displayName: app.displayName, at: now)

        if ActivityAuthorizationInfo().areActivitiesEnabled {
            let attributes = TrackerActivityAttributes(
                appDisplayName: app.displayName,
                bundleID: app.rawValue
            )
            let state = TrackerActivityAttributes.ContentState(
                sessionStart: now,
                softBudgetEnd: budgetEnd,
                dailyOpenCount: openCount,
                intentLabel: nil
            )
            // Cap staleDate well before the 8-hour system limit.
            let content = ActivityContent(state: state, staleDate: budgetEnd.addingTimeInterval(3600))
            _ = try? Activity.request(attributes: attributes, content: content, pushType: nil)
        }

        WidgetCenter.shared.reloadAllTimelines()

        // 3. Issue single-use LaunchPass and hand back to the target app.
        store.issueLaunchPass(for: app.rawValue, ttlSeconds: 15)
        if let url = app.urlScheme {
            await UIApplication.shared.open(url)
        }

        return .result()
    }
}

