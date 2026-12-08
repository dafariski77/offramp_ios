//
//  UserModel.swift
//  OffRamp
//
//  Created by Dafa Riski on 06/12/26.
//

import Foundation
import SwiftData

@Model
final class UserPreferences {
    var dailyPaceBudgetMinutes: Int
    var targetBedtimeHour: Int
    var targetBedtimeMinute: Int
    var preOpenCheckInEnabled: Bool
    var eveningAutoCounterEnabled: Bool
    var shortcutsConfigured: Bool
    var cooldownMinutes: Int
    var monitoredBundleIDs: [String] = TrackedSocialApp.allCases.map(\.rawValue)

    init(
        dailyPaceBudgetMinutes: Int = 45,
        targetBedtimeHour: Int = 22,
        targetBedtimeMinute: Int = 30,
        preOpenCheckInEnabled: Bool = false,
        eveningAutoCounterEnabled: Bool = true,
        shortcutsConfigured: Bool = false,
        cooldownMinutes: Int = 0,
        monitoredBundleIDs: [String] = TrackedSocialApp.allCases.map(\.rawValue)
    ) {
        self.dailyPaceBudgetMinutes = dailyPaceBudgetMinutes
        self.targetBedtimeHour = targetBedtimeHour
        self.targetBedtimeMinute = targetBedtimeMinute
        self.preOpenCheckInEnabled = preOpenCheckInEnabled
        self.eveningAutoCounterEnabled = eveningAutoCounterEnabled
        self.shortcutsConfigured = shortcutsConfigured
        self.cooldownMinutes = cooldownMinutes
        self.monitoredBundleIDs = monitoredBundleIDs
    }
}
