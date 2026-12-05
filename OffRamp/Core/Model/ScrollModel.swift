//
//  ScrollModel.swift
//  OffRamp
//
//  Created by Dafa Riski on 06/12/26.
//

import Foundation
import SwiftData

enum ScrollDriver: String, Codable, CaseIterable {
    case unwinding = "Unwinding after work/class"
    case avoidingTask = "Avoiding a task"
    case shortWait = "Filling a short wait"
    case checkingDMs = "Checking DMs"
}

@Model
final class ScrollSession {
    @Attribute(.unique) var id: UUID
    var bundleID: String
    var appDisplayName: String
    var startedAt: Date
    var endedAt: Date
    var sourceRaw: String
    var clipsCount: Int
    var intentTag: String?
    var driverTag: String?
    var isRapidReopen: Bool

    var durationSeconds: TimeInterval {
        max(0, endedAt.timeIntervalSince(startedAt))
    }

    var durationMinutes: Double {
        durationSeconds / 60.0
    }

    init(
        id: UUID = UUID(),
        bundleID: String,
        appDisplayName: String,
        startedAt: Date,
        endedAt: Date,
        sourceRaw: String = "nativeShortcuts",
        clipsCount: Int = 0,
        intentTag: String? = nil,
        driverTag: String? = nil,
        isRapidReopen: Bool = false
    ) {
        self.id = id
        self.bundleID = bundleID
        self.appDisplayName = appDisplayName
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.sourceRaw = sourceRaw
        self.clipsCount = clipsCount
        self.intentTag = intentTag
        self.driverTag = driverTag
        self.isRapidReopen = isRapidReopen
    }
}

