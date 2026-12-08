import Foundation
#if canImport(DeviceActivity) && canImport(FamilyControls) && canImport(ManagedSettings)
import DeviceActivity
import FamilyControls
import ManagedSettings
#endif

@MainActor
final class FocusShieldService {
    private let store: LaunchPassStore

    init(store: LaunchPassStore = LaunchPassStore()) {
        self.store = store
    }

    func requestFamilyControlsAuthorization() async -> Bool {
        #if canImport(FamilyControls)
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            return true
        } catch {
            return false
        }
        #else
        return false
        #endif
    }

    /// Schedules a defensive DeviceActivity monitoring block:
    /// - Clamped to 15..44 minutes (never <15 or >45).
    /// - Backdates intervalStart by 15 minutes so iOS does not defer activation by 24 hours.
    /// - Rotates DeviceActivityName keys via LaunchPassStore.
    func startDefensiveFocusBlock(durationMinutes: Int, now: Date = .now) throws {
        #if canImport(DeviceActivity)
        let clampedMinutes = min(44, max(15, durationMinutes))
        let blockIndex = store.markShieldScheduleStarted(at: now)
        let activityName = DeviceActivityName("offramp.focus.block.\(blockIndex)")

        let cal = Calendar.current
        let backdatedStart = now.addingTimeInterval(-15 * 60)
        let endDate = now.addingTimeInterval(TimeInterval(clampedMinutes * 60))

        let startComps = cal.dateComponents([.hour, .minute, .second], from: backdatedStart)
        let endComps = cal.dateComponents([.hour, .minute, .second], from: endDate)

        let schedule = DeviceActivitySchedule(
            intervalStart: startComps,
            intervalEnd: endComps,
            repeats: false
        )

        let center = DeviceActivityCenter()
        try center.startMonitoring(activityName, during: schedule)
        #endif
    }

    /// Clears stored shield flags in LaunchPassStore BEFORE calling stopMonitoring()
    /// so background audio (e.g., Spotify) does not flash-pause.
    func stopDefensiveFocus() {
        store.clearShieldFlags()
        #if canImport(ManagedSettings)
        ManagedSettingsStore().clearAllSettings()
        #endif
        #if canImport(DeviceActivity)
        DeviceActivityCenter().stopMonitoring()
        #endif
    }
}
