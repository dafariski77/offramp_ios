import Foundation
import SwiftData
import Testing
@testable import OffRamp

@MainActor
struct OffRampTests {
    @Test
    func launchPassLoopBreakerAndIngestion() throws {
        let suiteName = "test.offramp.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = LaunchPassStore(defaults: defaults)
        store.issueLaunchPass(for: "com.zhiliaoapp.musically", ttlSeconds: 15)
        #expect(store.consumeLaunchPassIfValid(for: "com.zhiliaoapp.musically") == true)
        #expect(store.consumeLaunchPassIfValid(for: "com.zhiliaoapp.musically") == false)

        let now = Date()
        let r1 = PendingSessionRecord(
            id: UUID(),
            bundleID: TrackedSocialApp.tiktok.rawValue,
            appDisplayName: "TikTok",
            startedAt: now.addingTimeInterval(-300),
            endedAt: now.addingTimeInterval(-240),
            sourceRaw: "nativeShortcuts",
            clipsCount: 0,
            intentTag: nil
        )
        let r2 = PendingSessionRecord(
            id: UUID(),
            bundleID: TrackedSocialApp.instagram.rawValue,
            appDisplayName: "Instagram",
            startedAt: now.addingTimeInterval(-150), // 90s gap -> rapid reopen
            endedAt: now.addingTimeInterval(-60),
            sourceRaw: "nativeShortcuts",
            clipsCount: 0,
            intentTag: nil
        )
        store.enqueuePendingSession(r1)
        store.enqueuePendingSession(r2)

        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: ScrollSession.self, UserPreferences.self, DailyReflection.self,
            configurations: config
        )
        let service = SessionIngestionService(store: store)
        let homeVM = HomeViewModel(modelContext: container.mainContext, service: service)
        homeVM.onSceneActive()

        #expect(homeVM.todayOpenCount == 2)
        #expect(homeVM.rapidReopenCount == 1)
        #expect(store.drainPendingSessions().isEmpty)

        let reflectionVM = homeVM.makeReflectionViewModel()
        reflectionVM.mood = .rested
        reflectionVM.driver = .unwinding
        reflectionVM.intention = "Keep phone outside bedroom"
        reflectionVM.saveReflection()

        let reflections = service.fetchReflections(
            since: Calendar.current.startOfDay(for: .now),
            in: container.mainContext
        )
        #expect(reflections.count == 1)
        #expect(reflections.first?.moodRaw == ReflectionMood.rested.rawValue)
    }

    @Test
    func featureVectorCoachAndBriefAction() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: ScrollSession.self, UserPreferences.self, DailyReflection.self,
            configurations: config
        )
        let prefs = UserPreferences(dailyPaceBudgetMinutes: 45, targetBedtimeHour: 22, targetBedtimeMinute: 30)
        container.mainContext.insert(prefs)

        let now = Date()
        let session = ScrollSession(
            bundleID: TrackedSocialApp.tiktok.rawValue,
            appDisplayName: "TikTok",
            startedAt: now.addingTimeInterval(-600),
            endedAt: now,
            isRapidReopen: false
        )
        container.mainContext.insert(session)
        try container.mainContext.save()

        let summary = FeatureVectorBuilder.build(
            sessions: [session],
            reflections: [],
            preferences: prefs,
            referenceDate: now
        )
        #expect(summary.rawVector.count == 12)

        let briefVM = BehavioralBriefViewModel()
        await briefVM.refreshBrief(sessions: [session], reflections: [], preferences: prefs)
        let brief = try #require(briefVM.brief)
        #expect(!brief.headline.isEmpty)
        #expect(!brief.supportingDetail.isEmpty)

        briefVM.applySuggestedAction(to: prefs, in: container.mainContext)
        #expect(briefVM.isApplied == true)
        #expect(prefs.dailyPaceBudgetMinutes == brief.suggestedBudgetMinutes)
    }

    @Test
    func shieldThresholdGuardAndClear() {
        let suiteName = "test.offramp.shield.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = LaunchPassStore(defaults: defaults)
        let start = Date()
        let idx = store.markShieldScheduleStarted(at: start)
        #expect(idx == 1)
        #expect(store.shouldApplyShieldOnThreshold(minimumElapsedSeconds: 60, now: start.addingTimeInterval(10)) == false)
        #expect(store.shouldApplyShieldOnThreshold(minimumElapsedSeconds: 60, now: start.addingTimeInterval(90)) == true)

        store.clearShieldFlags()
        #expect(store.shouldApplyShieldOnThreshold(minimumElapsedSeconds: 60, now: start.addingTimeInterval(90)) == false)
    }

    @Test
    func settingViewModelPersistsToSwiftDataAndFiltersDashboard() throws {
        let suiteName = "test.offramp.settings.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: ScrollSession.self, UserPreferences.self, DailyReflection.self,
            configurations: config
        )
        let service = SessionIngestionService(store: LaunchPassStore(defaults: defaults))
        let homeVM = HomeViewModel(modelContext: container.mainContext, service: service)
        let settingVM = homeVM.makeSettingViewModel()

        #expect(settingVM.selectedApps.count == TrackedSocialApp.allCases.count)

        settingVM.toggleApp(.youtube)
        settingVM.selectedPace = 30
        settingVM.eveningAutoCounterEnabled = false
        settingVM.preOpenCheckInEnabled = true
        settingVM.savePreferences()

        #expect(settingVM.savedConfirmation == true)
        #expect(homeVM.preferences.dailyPaceBudgetMinutes == 30)
        #expect(homeVM.preferences.eveningAutoCounterEnabled == false)
        #expect(homeVM.preferences.preOpenCheckInEnabled == true)
        #expect(homeVM.appBreakdowns.map(\.id) == [
            TrackedSocialApp.tiktok.rawValue,
            TrackedSocialApp.instagram.rawValue
        ])

        let reloadedSettingVM = SettingViewModel(modelContext: container.mainContext, service: service)
        #expect(reloadedSettingVM.selectedPace == 30)
        #expect(reloadedSettingVM.selectedApps == [.tiktok, .instagram])
        #expect(reloadedSettingVM.eveningAutoCounterEnabled == false)
        #expect(reloadedSettingVM.preOpenCheckInEnabled == true)
    }
}
