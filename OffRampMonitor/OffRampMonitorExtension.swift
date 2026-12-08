import DeviceActivity
import Foundation
import ManagedSettings

/// Defensive DeviceActivityMonitor extension (never imports SwiftData).
/// Guards against phantom threshold callbacks via LaunchPassStore elapsed-time check.
final class OffRampMonitorExtension: DeviceActivityMonitor {
    private let store = LaunchPassStore()
    private let managedSettings = ManagedSettingsStore()

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        store.clearShieldFlags()
        managedSettings.clearAllSettings()
    }

    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, activity: activity)
        // Guard against iOS 26.x phantom threshold callbacks
        guard store.shouldApplyShieldOnThreshold(minimumElapsedSeconds: 60) else {
            return
        }
        managedSettings.shield.applicationCategories = .all(except: [])
    }
}
