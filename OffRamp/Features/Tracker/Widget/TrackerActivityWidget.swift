// SessionLiveActivityView.swift (Widget Extension)
import ActivityKit
import SwiftUI
import WidgetKit
import AppIntents

struct TrackerActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TrackerActivityAttributes.self) { context in
            // Lock Screen & StandBy Banner
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label(context.state.intentLabel ?? context.attributes.appDisplayName,
                          systemImage: "timer")
                        .font(.subheadline.weight(.medium))
                    Spacer()
                    Text("Open #\(context.state.dailyOpenCount)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }

                HStack(alignment: .firstTextBaseline) {
                    Text(
                        timerInterval: context.state.sessionStart...Date.distantFuture,
                        countsDown: false
                    )
                    .font(.title2.weight(.semibold).monospacedDigit())
                    Spacer()
                    Text("Soft goal")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
            .activityBackgroundTint(Color(red: 0.07, green: 0.08, blue: 0.09)) // #121417
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(context.attributes.appDisplayName)
                        .font(.caption.weight(.semibold))
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Open #\(context.state.dailyOpenCount)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack(spacing: 8) {
                        Text(
                            timerInterval: context.state.sessionStart...Date.distantFuture,
                            countsDown: false
                        )
                        .font(.title3.weight(.semibold).monospacedDigit())

                        Spacer()

                        // 1. Silent background End button
                        Button(intent: TrackerWrapUpIntent()) {
                            Label("End", systemImage: "stop.fill")
                                .font(.caption.weight(.semibold))
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.red.opacity(0.85))

                        // 2. Deep link to open OffRamp main app
                        if let appURL = URL(string: "offramp://session") {
                            Link(destination: appURL) {
                                Label("App", systemImage: "arrow.up.forward.app.fill")
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(.white.opacity(0.18), in: Capsule())
                                    .foregroundStyle(.white)
                            }
                        }
                    }
                    .padding(.top, 4)
                }
            } compactLeading: {
                Image(systemName: "timer")
                    .foregroundStyle(Color(red: 0.36, green: 0.64, blue: 0.64)) // Muted sage/teal
            } compactTrailing: {
                Text(
                    timerInterval: context.state.sessionStart...Date.distantFuture,
                    countsDown: false
                )
                .font(.caption.weight(.medium).monospacedDigit())
                .frame(maxWidth: 48)
            } minimal: {
                Image(systemName: "timer")
            }
        }
    }
}
