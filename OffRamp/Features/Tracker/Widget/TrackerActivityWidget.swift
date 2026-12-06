// TrackerActivityWidget.swift (Widget Extension)
import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit

struct TrackerActivityWidget: Widget {
    private let verdigris = Color(red: 0.271, green: 0.635, blue: 0.576)     // #45A293
    private let signalVermilion = Color(red: 1.0, green: 0.420, blue: 0.208) // #FF6B35
    private let obsidianBg = Color(red: 0.082, green: 0.090, blue: 0.106)    // #15171B

    private func softGoalMinutes(for state: TrackerActivityAttributes.ContentState) -> Int {
        max(1, Int((state.softBudgetEnd.timeIntervalSince(state.sessionStart) / 60.0).rounded()))
    }

    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TrackerActivityAttributes.self) { context in
            let goalMinutes = softGoalMinutes(for: context.state)
            let interval = context.state.sessionStart...max(context.state.softBudgetEnd, context.state.sessionStart.addingTimeInterval(60))

            // Lock Screen & StandBy Banner
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label(
                        context.state.intentLabel ?? context.attributes.appDisplayName,
                        systemImage: "timer"
                    )
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)

                    Spacer()

                    Text("Open #\(context.state.dailyOpenCount)")
                        .font(.caption.weight(.medium).monospacedDigit())
                        .foregroundStyle(.white.opacity(0.68))
                }

                HStack(alignment: .firstTextBaseline) {
                    Text(
                        timerInterval: context.state.sessionStart...Date.distantFuture,
                        countsDown: false
                    )
                    .font(.title2.weight(.bold).monospacedDigit())
                    .foregroundStyle(.white)

                    Spacer()

                    Text("Soft goal \(goalMinutes)m")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.white.opacity(0.68))
                }

                ProgressView(timerInterval: interval, countsDown: false) {
                    EmptyView()
                } currentValueLabel: {
                    EmptyView()
                }
                .tint(verdigris)
                .scaleEffect(x: 1, y: 0.85, anchor: .center)

                HStack(spacing: 8) {
                    Button(intent: TrackerWrapUpIntent()) {
                        Label("Wrap Up", systemImage: "stop.fill")
                            .font(.caption.weight(.semibold))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(signalVermilion)

                    Button(intent: ExtendSessionIntent()) {
                        Text("+5m")
                            .font(.caption.weight(.semibold).monospacedDigit())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.white.opacity(0.14), in: Capsule())
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    if let appURL = URL(string: "offramp://session") {
                        Link(destination: appURL) {
                            Label("App", systemImage: "arrow.up.forward.app.fill")
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(.white.opacity(0.14), in: Capsule())
                                .foregroundStyle(.white)
                        }
                    }
                }
            }
            .padding()
            .activityBackgroundTint(obsidianBg)
        } dynamicIsland: { context in
            let interval = context.state.sessionStart...max(context.state.softBudgetEnd, context.state.sessionStart.addingTimeInterval(60))

            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(context.attributes.appDisplayName)
                        .font(.subheadline.weight(.semibold))
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Open #\(context.state.dailyOpenCount)")
                        .font(.caption.weight(.medium).monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(
                                timerInterval: context.state.sessionStart...Date.distantFuture,
                                countsDown: false
                            )
                            .font(.title3.weight(.bold).monospacedDigit())

                            Spacer()

                            Text(context.state.intentLabel ?? "Soft goal \(softGoalMinutes(for: context.state))m")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }

                        ProgressView(timerInterval: interval, countsDown: false) {
                            EmptyView()
                        } currentValueLabel: {
                            EmptyView()
                        }
                        .tint(verdigris)
                        .scaleEffect(x: 1, y: 0.8, anchor: .center)

                        HStack(spacing: 8) {
                            Button(intent: TrackerWrapUpIntent()) {
                                Label("Wrap Up", systemImage: "stop.fill")
                                    .font(.caption.weight(.semibold))
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(signalVermilion)

                            Button(intent: ExtendSessionIntent()) {
                                Text("+5m")
                                    .font(.caption.weight(.semibold).monospacedDigit())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(.white.opacity(0.14), in: Capsule())
                                    .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)

                            Spacer()

                            if let appURL = URL(string: "offramp://session") {
                                Link(destination: appURL) {
                                    Label("App", systemImage: "arrow.up.forward.app.fill")
                                        .font(.caption.weight(.semibold))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(.white.opacity(0.14), in: Capsule())
                                        .foregroundStyle(.white)
                                }
                            }
                        }
                    }
                    .padding(.top, 4)
                }
            } compactLeading: {
                ProgressView(timerInterval: interval, countsDown: false) {
                    EmptyView()
                } currentValueLabel: {
                    EmptyView()
                }
                .progressViewStyle(.circular)
                .tint(verdigris)
                .frame(width: 14, height: 14)
            } compactTrailing: {
                Text(
                    timerInterval: context.state.sessionStart...Date.distantFuture,
                    countsDown: false
                )
                .font(.caption.weight(.semibold).monospacedDigit())
                .frame(maxWidth: 48)
            } minimal: {
                ProgressView(timerInterval: interval, countsDown: false) {
                    EmptyView()
                } currentValueLabel: {
                    EmptyView()
                }
                .progressViewStyle(.circular)
                .tint(verdigris)
                .frame(width: 14, height: 14)
            }
        }
    }
}
