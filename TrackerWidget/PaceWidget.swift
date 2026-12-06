import SwiftUI
import WidgetKit

struct PaceEntry: TimelineEntry {
    let date: Date
    let snapshot: DailyPaceSnapshot
}

struct PaceTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> PaceEntry {
        PaceEntry(
            date: .now,
            snapshot: DailyPaceSnapshot(
                dateKey: "2026-12-07",
                totalSeconds: 22 * 60,
                openCount: 3,
                dailyBudgetMinutes: 45,
                lastAppName: "TikTok"
            )
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (PaceEntry) -> Void) {
        let snapshot = LaunchPassStore().loadTodayPaceSnapshot()
        completion(PaceEntry(date: .now, snapshot: snapshot))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PaceEntry>) -> Void) {
        let now = Date.now
        let snapshot = LaunchPassStore().loadTodayPaceSnapshot(on: now)
        let entry = PaceEntry(date: now, snapshot: snapshot)

        // Refresh at start of next day (or every 30 minutes) so daily counters roll over cleanly.
        let startOfTomorrow = Calendar.current.startOfDay(
            for: Calendar.current.date(byAdding: .day, value: 1, to: now) ?? now.addingTimeInterval(3600)
        )
        let thirtyMinsLater = now.addingTimeInterval(30 * 60)
        let nextRefresh = min(startOfTomorrow, thirtyMinsLater)

        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

private enum PaceWidgetPalette {
    static func canvas(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.043, green: 0.047, blue: 0.055) : Color(red: 0.965, green: 0.961, blue: 0.945)
    }

    static func surfaceSubtle(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.118, green: 0.129, blue: 0.153) : Color(red: 0.925, green: 0.918, blue: 0.890)
    }

    static func inkPrimary(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.957, green: 0.961, blue: 0.969) : Color(red: 0.071, green: 0.075, blue: 0.086)
    }

    static func inkSecondary(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.557, green: 0.584, blue: 0.635) : Color(red: 0.369, green: 0.384, blue: 0.416)
    }

    static func verdigris(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.271, green: 0.635, blue: 0.576) : Color(red: 0.180, green: 0.435, blue: 0.396)
    }

    static func amber(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.898, green: 0.663, blue: 0.231) : Color(red: 0.769, green: 0.518, blue: 0.114)
    }

    static func signal(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 1.0, green: 0.420, blue: 0.208) : Color(red: 0.910, green: 0.365, blue: 0.165)
    }
}

struct PaceWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var colorScheme
    let entry: PaceEntry

    private var paceColor: Color {
        if entry.snapshot.paceRatio > 1.0 { return PaceWidgetPalette.signal(for: colorScheme) }
        if entry.snapshot.paceRatio >= 0.75 { return PaceWidgetPalette.amber(for: colorScheme) }
        return PaceWidgetPalette.verdigris(for: colorScheme)
    }

    private var statusText: String {
        if entry.snapshot.paceRatio > 1.0 { return "Over Pace" }
        if entry.snapshot.paceRatio >= 0.75 { return "Approaching" }
        return "Within \(entry.snapshot.dailyBudgetMinutes)m"
    }

    private var statusIcon: String {
        entry.snapshot.paceRatio > 1.0 ? "exclamationmark.circle" : "checkmark.circle"
    }

    var body: some View {
        switch family {
        case .accessoryCircular:
            Gauge(value: min(entry.snapshot.paceRatio, 1.0)) {
                Image(systemName: "timer")
            } currentValueLabel: {
                Text("\(entry.snapshot.totalMinutes)m")
                    .font(.caption.weight(.bold).monospacedDigit())
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .containerBackground(for: .widget) { Color.clear }

        case .systemMedium:
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("TODAY'S PACE")
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(0.8)
                        .foregroundStyle(PaceWidgetPalette.inkSecondary(for: colorScheme))

                    Spacer()

                    Label(statusText, systemImage: statusIcon)
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(paceColor.opacity(0.14), in: Capsule())
                        .foregroundStyle(paceColor)
                }

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(entry.snapshot.totalMinutes)m")
                        .font(.system(size: 38, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(PaceWidgetPalette.inkPrimary(for: colorScheme))

                    Text("across \(entry.snapshot.openCount) opens")
                        .font(.subheadline)
                        .foregroundStyle(PaceWidgetPalette.inkSecondary(for: colorScheme))

                    Spacer()

                    if let lastApp = entry.snapshot.lastAppName {
                        Text("Last: \(lastApp)")
                            .font(.caption)
                            .foregroundStyle(PaceWidgetPalette.inkSecondary(for: colorScheme))
                    }
                }

                ProgressView(value: min(entry.snapshot.paceRatio, 1.0))
                    .tint(paceColor)
            }
            .containerBackground(for: .widget) {
                PaceWidgetPalette.canvas(for: colorScheme)
            }

        default:
            VStack(alignment: .leading, spacing: 8) {
                Text("TODAY'S PACE")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(0.8)
                    .foregroundStyle(PaceWidgetPalette.inkSecondary(for: colorScheme))

                Text("\(entry.snapshot.totalMinutes)m")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(PaceWidgetPalette.inkPrimary(for: colorScheme))

                Text("\(entry.snapshot.openCount) opens")
                    .font(.caption)
                    .foregroundStyle(PaceWidgetPalette.inkSecondary(for: colorScheme))

                Spacer(minLength: 0)

                ProgressView(value: min(entry.snapshot.paceRatio, 1.0))
                    .tint(paceColor)

                Label(statusText, systemImage: statusIcon)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(paceColor)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .containerBackground(for: .widget) {
                PaceWidgetPalette.canvas(for: colorScheme)
            }
        }
    }
}

struct PaceWidget: Widget {
    let kind: String = "OffRampPaceWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PaceTimelineProvider()) { entry in
            PaceWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Today's Pace")
        .description("Check today's short-form scroll time and open count at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular])
    }
}
