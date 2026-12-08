import Foundation
import Observation
import SwiftData

@Observable
@MainActor
final class SettingViewModel {
    private let modelContext: ModelContext
    private let service: SessionIngestionService
    private let shieldService: FocusShieldService
    private let focusManager: ScheduledFocusManager
    private let onPreferencesSaved: (() -> Void)?

    let availableApps: [TrackedSocialApp] = TrackedSocialApp.allCases
    let dailyPaces: [Int] = [30, 45, 60]

    var selectedApps: Set<TrackedSocialApp> = Set(TrackedSocialApp.allCases) {
        didSet { savedConfirmation = false }
    }
    var selectedPace: Int = 45 {
        didSet { savedConfirmation = false }
    }
    var sleepTime: Date = .now {
        didSet { savedConfirmation = false }
    }
    var preOpenCheckInEnabled: Bool = false {
        didSet { savedConfirmation = false }
    }
    var eveningAutoCounterEnabled: Bool = true {
        didSet { savedConfirmation = false }
    }

    private(set) var savedConfirmation = false
    private(set) var shieldStatusText: String?

    init(
        modelContext: ModelContext,
        service: SessionIngestionService? = nil,
        shieldService: FocusShieldService? = nil,
        focusManager: ScheduledFocusManager? = nil,
        onPreferencesSaved: (() -> Void)? = nil
    ) {
        self.modelContext = modelContext
        self.service = service ?? SessionIngestionService()
        self.shieldService = shieldService ?? FocusShieldService()
        self.focusManager = focusManager ?? ScheduledFocusManager()
        self.onPreferencesSaved = onPreferencesSaved
        loadPreferences()
    }

    func loadPreferences() {
        let prefs = service.ensureDefaultPreferences(in: modelContext)
        let mappedApps = prefs.monitoredBundleIDs.compactMap(TrackedSocialApp.init(rawValue:))
        selectedApps = mappedApps.isEmpty ? Set(TrackedSocialApp.allCases) : Set(mappedApps)
        selectedPace = prefs.dailyPaceBudgetMinutes
        preOpenCheckInEnabled = prefs.preOpenCheckInEnabled
        eveningAutoCounterEnabled = prefs.eveningAutoCounterEnabled

        var comps = Calendar.current.dateComponents([.year, .month, .day], from: .now)
        comps.hour = prefs.targetBedtimeHour
        comps.minute = prefs.targetBedtimeMinute
        if let date = Calendar.current.date(from: comps) {
            sleepTime = date
        }
        savedConfirmation = false
    }

    func toggleApp(_ app: TrackedSocialApp) {
        if selectedApps.contains(app) {
            guard selectedApps.count > 1 else { return }
            selectedApps.remove(app)
        } else {
            selectedApps.insert(app)
        }
    }

    func savePreferences() {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: sleepTime)
        let orderedBundleIDs = availableApps
            .filter { selectedApps.contains($0) }
            .map(\.rawValue)

        service.savePreferences(
            dailyPaceBudgetMinutes: selectedPace,
            targetBedtimeHour: comps.hour ?? 22,
            targetBedtimeMinute: comps.minute ?? 30,
            monitoredBundleIDs: orderedBundleIDs,
            preOpenCheckInEnabled: preOpenCheckInEnabled,
            eveningAutoCounterEnabled: eveningAutoCounterEnabled,
            in: modelContext
        )
        savedConfirmation = true
        onPreferencesSaved?()
    }

    func scheduleEveningWindDown() {
        focusManager.scheduleEveningWindDownActivity(at: sleepTime, budgetMinutes: 15)
        shieldStatusText = "Evening wind-down Live Activity scheduled."
    }

    func startDefensiveFocusBlock(durationMinutes: Int = 30) async {
        let granted = await shieldService.requestFamilyControlsAuthorization()
        guard granted else {
            shieldStatusText = "Family Controls authorization required on device."
            return
        }

        do {
            try shieldService.startDefensiveFocusBlock(durationMinutes: durationMinutes)
            shieldStatusText = "\(durationMinutes)m defensive focus block started."
        } catch {
            shieldStatusText = "Unable to start focus block: \(error.localizedDescription)"
        }
    }
}
