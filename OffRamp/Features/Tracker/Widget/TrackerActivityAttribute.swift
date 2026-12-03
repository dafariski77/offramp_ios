//
//  TrackerActivityAttribute.swift
//  OffRamp
//
//  Created by Dafa Riski on 04/12/26.
//

import ActivityKit
import Foundation

struct TrackerActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var endTime: Date
        var isPaused: Bool
    }
    
    var appName: String      // "TikTok" or "Instagram"
    var durationSeconds: Int
}
