import ActivityKit
import AppIntents
import WidgetKit

struct TrackerWrapUpIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Drift Wrap-Up"
    static var description = IntentDescription("Ends the active session timer when closing a tracked app.")
    static var supportedModes: IntentModes = [.background]

    @MainActor
    func perform() async throws -> some IntentResult {
        let store = LaunchPassStore()
        _ = store.clearAndEnqueueActiveSession(endedAt: .now)

        for existing in Activity<TrackerActivityAttributes>.activities {
            await existing.end(nil, dismissalPolicy: .immediate)
        }
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct ExtendSessionIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Extend Session (+5m)"
    static var description = IntentDescription("Adds 5 minutes to the active session's soft goal.")
    static var supportedModes: IntentModes = [.background]

    @MainActor
    func perform() async throws -> some IntentResult {
        let extensionSeconds: TimeInterval = 5 * 60
        for existing in Activity<TrackerActivityAttributes>.activities {
            var state = existing.content.state
            state.softBudgetEnd = state.softBudgetEnd.addingTimeInterval(extensionSeconds)
            let updatedContent = ActivityContent(
                state: state,
                staleDate: state.softBudgetEnd.addingTimeInterval(3600)
            )
            await existing.update(updatedContent)
        }
        return .result()
    }
}
