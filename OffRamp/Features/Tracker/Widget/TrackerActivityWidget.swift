//
//  TrackerActivityWidget.swift
//  OffRamp
//
//  Created by Dafa Riski on 03/12/26.
//

import SwiftUI
import ActivityKit
import Foundation
import WidgetKit

struct TrackerActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TrackerActivityAttributes.self) { context in
            // Lock Screen / Banner fallback
            HStack {
                Label(context.attributes.appName, systemImage: "hourglass")
                    .font(.headline)
                Spacer()
                Text(timerInterval: Date.now...context.state.endTime, countsDown: true)
                    .font(.title2.monospacedDigit().bold())
            }
            .padding()
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded Dynamic Island (long-press)
                DynamicIslandExpandedRegion(.leading) {
                    Label(context.attributes.appName, systemImage: "flame.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.orange)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(timerInterval: Date.now...context.state.endTime, countsDown: true)
                        .font(.title3.monospacedDigit().bold())
                        .foregroundStyle(.orange)
                        .multilineTextAlignment(.trailing)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressView(
                        timerInterval: Date.now...context.state.endTime,
                        countsDown: true
                    )
                    .tint(.orange)
                }
            } compactLeading: {
                // Compact left pill
                Image(systemName: "hourglass")
                    .foregroundStyle(.orange)
            } compactTrailing: {
                // Compact right pill live countdown
                Text(timerInterval: Date.now...context.state.endTime, countsDown: true)
                    .font(.caption.monospacedDigit().bold())
                    .foregroundStyle(.orange)
                    .frame(width: 48)
            } minimal: {
                // Minimal circular pill when another Live Activity is active
                Image(systemName: "hourglass")
                    .foregroundStyle(.orange)
            }
        }
    }
}
