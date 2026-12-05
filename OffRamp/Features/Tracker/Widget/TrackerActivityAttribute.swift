//
//  TrackerActivityAttribute.swift
//  OffRamp
//
//  Created by Dafa Riski on 04/12/26.
//

import ActivityKit
import Foundation

nonisolated struct TrackerActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var sessionStart: Date
        var softBudgetEnd: Date
        var dailyOpenCount: Int
        var intentLabel: String? // e.g., "DM Reply", "5m Break"
    }
    
    var appDisplayName: String
    var bundleID: String
}
