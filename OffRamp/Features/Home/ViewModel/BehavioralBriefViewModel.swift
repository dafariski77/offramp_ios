import Foundation
import Observation
import SwiftData

@Observable
@MainActor
final class BehavioralBriefViewModel {
    private let engine: OnnxHabitEngine?
    private let coach: DualEngineCoach

    private(set) var brief: BehavioralBriefModel?
    private(set) var isLoading = false
    private(set) var isApplied = false

    init(
        engine: OnnxHabitEngine? = try? OnnxHabitEngine(),
        coach: DualEngineCoach = DualEngineCoach()
    ) {
        self.engine = engine
        self.coach = coach
    }

    func refreshBrief(
        sessions: [ScrollSession],
        reflections: [DailyReflection],
        preferences: UserPreferences
    ) async {
        guard let engine else { return }
        isLoading = true
        defer { isLoading = false }

        let summary = FeatureVectorBuilder.build(
            sessions: sessions,
            reflections: reflections,
            preferences: preferences
        )

        guard let prediction = try? engine.predict(rawFeatures: summary.rawVector) else {
            return
        }

        let generated = await coach.generateBrief(
            summary: summary,
            prediction: prediction,
            currentBudgetMinutes: preferences.dailyPaceBudgetMinutes
        )
        self.brief = generated
        self.isApplied = false
    }

    func applySuggestedAction(to preferences: UserPreferences, in context: ModelContext) {
        guard let brief, !isApplied else { return }
        preferences.dailyPaceBudgetMinutes = brief.suggestedBudgetMinutes
        try? context.save()
        isApplied = true
    }
}
