import ActivityKit
import AppIntents
import UIKit

struct TrackerWrapUpIntent: AppIntent {
    static var title: LocalizedStringResource = "Drift Wrap-Up"
    static var description = IntentDescription("Ends the active session timer when closing a tracked app.")
    static var supportedModes: IntentModes = [.background]

    @MainActor
    func perform() async throws -> some IntentResult {
        let store = LaunchPassStore()
        _ = store.clearActiveSession()

        for existing in Activity<TrackerActivityAttributes>.activities {
            await existing.end(nil, dismissalPolicy: .immediate)
        }
        return .result()
    }
}
