import ActivityKit
import Foundation

@MainActor
struct ScheduledFocusManager {
    func scheduleEveningWindDownActivity(at startDate: Date, budgetMinutes: Int = 15) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = TrackerActivityAttributes(
            appDisplayName: "Evening Wind-Down",
            bundleID: "scheduled.winddown"
        )
        let state = TrackerActivityAttributes.ContentState(
            sessionStart: startDate,
            softBudgetEnd: startDate.addingTimeInterval(TimeInterval(budgetMinutes * 60)),
            dailyOpenCount: 1,
            intentLabel: "Wind-Down Window"
        )
        let content = ActivityContent(state: state, staleDate: startDate.addingTimeInterval(4 * 3600))
        _ = try? Activity.request(attributes: attributes, content: content, pushType: nil, style: .standard)
    }
}
