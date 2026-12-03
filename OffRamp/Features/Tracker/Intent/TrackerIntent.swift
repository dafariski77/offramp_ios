import AppIntents
import ActivityKit
import Foundation

enum MonitoredSocialApp: String, AppEnum {
    case tiktok = "TikTok"
    case instagram = "Instagram"

    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Social App")
    static var caseDisplayRepresentations: [MonitoredSocialApp: DisplayRepresentation] = [
        .tiktok: "TikTok",
        .instagram: "Instagram"
    ]
}

struct TrackerIntent: AppIntent {
    static var title: LocalizedStringResource = "Start Scroll Countdown"
    static var description = IntentDescription("Starts a Dynamic Island countdown when opening TikTok or Instagram.")
    static var openAppWhenRun: Bool = false // Runs silently without pulling user out of TikTok/Instagram

    @Parameter(title: "App")
    var app: MonitoredSocialApp

    @Parameter(title: "Minutes", default: 15)
    var minutes: Int

    func perform() async throws -> some IntentResult {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            return .result()
        }

        // End any existing scroll timer before starting a new one
        for activity in Activity<TrackerActivityAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }

        let duration = max(minutes, 1) * 60
        let endTime = Date.now.addingTimeInterval(TimeInterval(duration))

        let attributes = TrackerActivityAttributes(
            appName: app.rawValue,
            durationSeconds: duration
        )
        let state = TrackerActivityAttributes.ContentState(
            endTime: endTime,
            isPaused: false
        )

        let content = ActivityContent(state: state, staleDate: endTime)
        _ = try Activity.request(attributes: attributes, content: content, pushType: nil)

        return .result()
    }
}
