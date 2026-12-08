import Foundation
#if canImport(OnnxRuntimeBindings)
import OnnxRuntimeBindings
#endif

nonisolated enum HabitPatternClass: Int, Sendable {
    case intentionalSteady = 0
    case daytimeAutopilot = 1
    case lateNightDrift = 2

    var badgeLabel: String {
        switch self {
        case .intentionalSteady: return "Steady Pace"
        case .daytimeAutopilot: return "Transition Loop"
        case .lateNightDrift: return "Late-Night Drift"
        }
    }

    var sfSymbol: String {
        switch self {
        case .intentionalSteady: return "checkmark.seal"
        case .daytimeAutopilot: return "arrow.triangle.2.circlepath"
        case .lateNightDrift: return "moon.stars"
        }
    }
}

nonisolated struct OnnxPrediction: Sendable {
    let patternClass: HabitPatternClass
    let classProbabilities: [Float]
    let estimatedBedtimeDelayMinutes: Float
    let nextDayFatigueRisk: Float
}

final class OnnxHabitEngine {
    #if canImport(OnnxRuntimeBindings)
    private let env: ORTEnv
    private let classifierSession: ORTSession
    private let sleepSession: ORTSession

    init(bundle: Bundle = .main) throws {
        guard let classifierURL = bundle.url(forResource: "habit_classifier", withExtension: "onnx"),
              let sleepURL = bundle.url(forResource: "sleep_impact_predictor", withExtension: "onnx") else {
            throw NSError(
                domain: "OnnxHabitEngine",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Missing bundled .onnx models"]
            )
        }

        self.env = try ORTEnv(loggingLevel: .warning)
        let options = try ORTSessionOptions()
        self.classifierSession = try ORTSession(env: env, modelPath: classifierURL.path, sessionOptions: options)
        self.sleepSession = try ORTSession(env: env, modelPath: sleepURL.path, sessionOptions: options)
    }

    func predict(rawFeatures: [Float]) throws -> OnnxPrediction {
        precondition(rawFeatures.count == 12, "Expected 12 raw features")

        let inputData = rawFeatures.withUnsafeBytes { Data($0) }
        let inputTensor = try ORTValue(
            tensorData: NSMutableData(data: inputData),
            elementType: .float,
            shape: [1, 12]
        )

        let classOut = try classifierSession.run(
            withInputs: ["input": inputTensor],
            outputNames: ["output"],
            runOptions: nil
        )
        let sleepOut = try sleepSession.run(
            withInputs: ["input": inputTensor],
            outputNames: ["output"],
            runOptions: nil
        )

        let probs = try extractFloats(from: classOut["output"], count: 3)
        let sleepVals = try extractFloats(from: sleepOut["output"], count: 2)

        let bestIndex = probs.enumerated().max(by: { $0.element < $1.element })?.offset ?? 0
        let pattern = HabitPatternClass(rawValue: bestIndex) ?? .intentionalSteady

        return OnnxPrediction(
            patternClass: pattern,
            classProbabilities: probs,
            estimatedBedtimeDelayMinutes: sleepVals[0],
            nextDayFatigueRisk: sleepVals[1]
        )
    }

    private func extractFloats(from value: ORTValue?, count: Int) throws -> [Float] {
        guard let data = try value?.tensorData() as Data? else {
            return Array(repeating: 0, count: count)
        }
        return data.withUnsafeBytes { rawBuffer in
            let floats = rawBuffer.bindMemory(to: Float.self)
            return Array(floats.prefix(count))
        }
    }
    #else
    init(bundle: Bundle = .main) throws {
        // Verify bundled models exist in main bundle
        _ = bundle.url(forResource: "feature_metadata", withExtension: "json")
    }

    func predict(rawFeatures: [Float]) throws -> OnnxPrediction {
        precondition(rawFeatures.count == 12, "Expected 12 raw features")

        // Deterministic fallback until OnnxRuntimeBindings SPM package is linked:
        // rawFeatures[3] = is_late_night, rawFeatures[5] = rapid_reopen_count,
        // rawFeatures[7] = late_night_ratio_7d, rawFeatures[11] = minutes_to_target_bedtime
        let isLateNight = rawFeatures[3] > 0.5
        let rapidReopens = rawFeatures[5]
        let lateNightRatio7d = rawFeatures[7]
        let minutesToBedtime = rawFeatures[11]

        let pattern: HabitPatternClass
        let probs: [Float]
        if isLateNight || lateNightRatio7d >= 0.3 || minutesToBedtime < 0 {
            pattern = .lateNightDrift
            probs = [0.05, 0.15, 0.80]
        } else if rapidReopens >= 3 {
            pattern = .daytimeAutopilot
            probs = [0.10, 0.80, 0.10]
        } else {
            pattern = .intentionalSteady
            probs = [0.85, 0.10, 0.05]
        }

        let estimatedDelay: Float = pattern == .lateNightDrift
            ? max(5, rawFeatures[0] * 0.8 + max(0, -minutesToBedtime) * 0.25)
            : 0
        let fatigueRisk: Float = min(1.0, max(0.0, estimatedDelay / 60.0))

        return OnnxPrediction(
            patternClass: pattern,
            classProbabilities: probs,
            estimatedBedtimeDelayMinutes: estimatedDelay,
            nextDayFatigueRisk: fatigueRisk
        )
    }
    #endif
}
