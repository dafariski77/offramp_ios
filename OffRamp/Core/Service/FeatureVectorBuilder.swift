import Foundation

nonisolated struct BehavioralFeatureSummary: Sendable {
    let rawVector: [Float] // Exactly 12 elements
    let todayMinutes: Int
    let todayOpenCount: Int
    let rapidReopenCount: Int
    let lateNightOpenCount: Int
    let post2230Share: Double
}

struct FeatureVectorBuilder {
    static func build(
        sessions: [ScrollSession],
        reflections: [DailyReflection],
        preferences: UserPreferences,
        referenceDate: Date = .now
    ) -> BehavioralFeatureSummary {
        let cal = Calendar.current
        let startOfToday = cal.startOfDay(for: referenceDate)
        let threeDaysAgo = cal.date(byAdding: .day, value: -3, to: startOfToday) ?? startOfToday
        let sevenDaysAgo = cal.date(byAdding: .day, value: -7, to: startOfToday) ?? startOfToday

        let todaySessions = sessions.filter { $0.startedAt >= startOfToday }
        let last3d = sessions.filter { $0.startedAt >= threeDaysAgo }
        let last7d = sessions.filter { $0.startedAt >= sevenDaysAgo }

        let latestSession = todaySessions.sorted(by: { $0.startedAt < $1.startedAt }).last
        let sessionDurationMin = Float(latestSession?.durationMinutes ?? 0.0)

        let refTime = latestSession?.startedAt ?? referenceDate
        let comps = cal.dateComponents([.hour, .minute, .weekday], from: refTime)
        let hourFloat = Double(comps.hour ?? 12) + Double(comps.minute ?? 0) / 60.0
        let angle = 2.0 * Double.pi * (hourFloat / 24.0)
        let hourSin = Float(sin(angle))
        let hourCos = Float(cos(angle))

        let isLateNightFlag: Float = isLateNight(date: refTime) ? 1.0 : 0.0
        let dailyOpenCount = todaySessions.count
        let rapidReopenCount = todaySessions.filter(\.isRapidReopen).count

        let rolling3dTotalMin = last3d.reduce(0.0) { $0 + $1.durationMinutes }
        let rolling3dAvgMin = Float(rolling3dTotalMin / 3.0)

        let lateNight7dCount = last7d.filter { isLateNight(date: $0.startedAt) }.count
        let lateNightRatio7d = last7d.isEmpty ? 0.0 : Float(lateNight7dCount) / Float(last7d.count)

        let totalClips = todaySessions.reduce(0) { $0 + $1.clipsCount }
        let totalTodayMin = todaySessions.reduce(0.0) { $0 + $1.durationMinutes }
        let clipsPerMin = totalTodayMin > 0.1 ? Float(totalClips) / Float(totalTodayMin) : 5.0

        // Calendar weekday: 1 = Sunday, 7 = Saturday
        let weekday = comps.weekday ?? 2
        let isWeekday: Float = (2...6).contains(weekday) ? 1.0 : 0.0

        let recentReflections = reflections.filter { $0.date >= sevenDaysAgo }
        let avoidanceCount = recentReflections.filter { $0.dominantDriverRaw == ScrollDriver.avoidingTask.rawValue }.count
        let taskAvoidanceRate = recentReflections.isEmpty ? 0.0 : Float(avoidanceCount) / Float(recentReflections.count)

        // Signed minutes to target bedtime (negative means past bedtime)
        var bedtimeComps = cal.dateComponents([.year, .month, .day], from: refTime)
        bedtimeComps.hour = preferences.targetBedtimeHour
        bedtimeComps.minute = preferences.targetBedtimeMinute
        let targetBedtime = cal.date(from: bedtimeComps) ?? refTime
        let minutesToBedtime = Float(targetBedtime.timeIntervalSince(refTime) / 60.0)

        let vector: [Float] = [
            sessionDurationMin,
            hourSin,
            hourCos,
            isLateNightFlag,
            Float(dailyOpenCount),
            Float(rapidReopenCount),
            rolling3dAvgMin,
            lateNightRatio7d,
            clipsPerMin,
            isWeekday,
            taskAvoidanceRate,
            minutesToBedtime
        ]

        let lateNightToday = todaySessions.filter { isLateNight(date: $0.startedAt) }.count
        let post2230Share = todaySessions.isEmpty ? 0.0 : Double(lateNightToday) / Double(todaySessions.count)

        return BehavioralFeatureSummary(
            rawVector: vector,
            todayMinutes: Int(totalTodayMin.rounded()),
            todayOpenCount: dailyOpenCount,
            rapidReopenCount: rapidReopenCount,
            lateNightOpenCount: lateNightToday,
            post2230Share: post2230Share
        )
    }

    private static func isLateNight(date: Date) -> Bool {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
        let mins = (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
        // 22:30 (1350) to 04:00 (240)
        return mins >= 1350 || mins < 240
    }
}
