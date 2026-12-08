import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

nonisolated struct BehavioralBriefModel: Sendable, Equatable {
    let patternBadge: String
    let sfSymbol: String
    let headline: String
    let supportingDetail: String
    let ctaTitle: String
    let suggestedBudgetMinutes: Int
    let usedOnDeviceLLM: Bool
}

#if canImport(FoundationModels)
@available(iOS 26.0, *)
@Generable
struct GeneratedBehavioralBrief {
    @Guide(description: "One concise factual headline under 12 words, non-shaming, no exclamation marks.")
    var headline: String

    @Guide(description: "One factual supporting sentence citing session counts, timing, or sleep delay.")
    var supportingDetail: String

    @Guide(description: "Short 2-4 word action button title, e.g. 'Enforce 22:30 Wind-Down'.")
    var ctaTitle: String

    @Guide(description: "Suggested daily pace budget in minutes between 20 and 90.", .range(20...90))
    var suggestedBudgetMinutes: Int
}
#endif

actor DualEngineCoach {
    private let staticInstructions = """
    You are a calm, neutral digital-wellbeing telemetry summarizer.
    Never scold, moralize, use exclamation marks, or mention streaks.
    Output only factual observations grounded in the provided numbers.
    """

    func generateBrief(
        summary: BehavioralFeatureSummary,
        prediction: OnnxPrediction,
        currentBudgetMinutes: Int
    ) async -> BehavioralBriefModel {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *),
           SystemLanguageModel.default.availability == .available {
            if let llmBrief = await runFoundationModel(
                summary: summary,
                prediction: prediction,
                currentBudgetMinutes: currentBudgetMinutes
            ) {
                return llmBrief
            }
        }
        #endif

        return deterministicFallback(
            summary: summary,
            prediction: prediction,
            currentBudgetMinutes: currentBudgetMinutes
        )
    }

    #if canImport(FoundationModels)
    @available(iOS 26.0, *)
    private func runFoundationModel(
        summary: BehavioralFeatureSummary,
        prediction: OnnxPrediction,
        currentBudgetMinutes: Int
    ) async -> BehavioralBriefModel? {
        let prompt = """
        Pattern: \(prediction.patternClass.badgeLabel)
        Today minutes: \(summary.todayMinutes), Opens: \(summary.todayOpenCount), Rapid reopens (<3m): \(summary.rapidReopenCount)
        Late-night opens (after 22:30): \(summary.lateNightOpenCount)
        Estimated bedtime delay: \(Int(max(0, prediction.estimatedBedtimeDelayMinutes.rounded())))m
        Current daily budget: \(currentBudgetMinutes)m
        """

        do {
            let session = LanguageModelSession(instructions: staticInstructions)
            let response = try await session.respond(
                to: prompt,
                generating: GeneratedBehavioralBrief.self
            )
            let out = response.content
            return BehavioralBriefModel(
                patternBadge: prediction.patternClass.badgeLabel,
                sfSymbol: prediction.patternClass.sfSymbol,
                headline: out.headline,
                supportingDetail: out.supportingDetail,
                ctaTitle: out.ctaTitle,
                suggestedBudgetMinutes: out.suggestedBudgetMinutes,
                usedOnDeviceLLM: true
            )
        } catch {
            return nil
        }
    }
    #endif

    private func deterministicFallback(
        summary: BehavioralFeatureSummary,
        prediction: OnnxPrediction,
        currentBudgetMinutes: Int
    ) -> BehavioralBriefModel {
        switch prediction.patternClass {
        case .lateNightDrift:
            let delay = max(10, Int(prediction.estimatedBedtimeDelayMinutes.rounded()))
            return BehavioralBriefModel(
                patternBadge: prediction.patternClass.badgeLabel,
                sfSymbol: prediction.patternClass.sfSymbol,
                headline: "\(summary.lateNightOpenCount) of your \(max(1, summary.todayOpenCount)) sessions opened after 22:30.",
                supportingDetail: "Evening sessions are projected to push rest back ~\(delay)m.",
                ctaTitle: "Enforce 22:30 Wind-Down",
                suggestedBudgetMinutes: max(25, currentBudgetMinutes - 5),
                usedOnDeviceLLM: false
            )
        case .daytimeAutopilot:
            return BehavioralBriefModel(
                patternBadge: prediction.patternClass.badgeLabel,
                sfSymbol: prediction.patternClass.sfSymbol,
                headline: "\(summary.rapidReopenCount) quick reopens happened within 3 minutes.",
                supportingDetail: "Short-form feeds often fill brief pauses between tasks.",
                ctaTitle: "Enable 5m Cooldown",
                suggestedBudgetMinutes: currentBudgetMinutes,
                usedOnDeviceLLM: false
            )
        case .intentionalSteady:
            return BehavioralBriefModel(
                patternBadge: prediction.patternClass.badgeLabel,
                sfSymbol: prediction.patternClass.sfSymbol,
                headline: "Short-form sessions stayed bounded today.",
                supportingDetail: "\(summary.todayMinutes)m across \(summary.todayOpenCount) opens—your 22:30 sleep window is clear.",
                ctaTitle: "Keep \(currentBudgetMinutes)m Daily Pace",
                suggestedBudgetMinutes: currentBudgetMinutes,
                usedOnDeviceLLM: false
            )
        }
    }
}
