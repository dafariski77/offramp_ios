//
//  ReflectionModel.swift
//  OffRamp
//
//  Created by Dafa Riski on 06/12/26.
//

import Foundation
import SwiftData

enum ReflectionMood: String, Codable, CaseIterable {
    case rested = "Rested"
    case neutral = "Neutral"
    case drained = "Drained"
}

@Model
final class DailyReflection {
    @Attribute(.unique) var dayKey: String // "YYYY-MM-DD"
    var date: Date
    var moodRaw: String
    var dominantDriverRaw: String
    var tomorrowIntention: String

    init(
        dayKey: String,
        date: Date,
        mood: ReflectionMood,
        dominantDriver: ScrollDriver,
        tomorrowIntention: String = ""
    ) {
        self.dayKey = dayKey
        self.date = date
        self.moodRaw = mood.rawValue
        self.dominantDriverRaw = dominantDriver.rawValue
        self.tomorrowIntention = tomorrowIntention
    }
}
