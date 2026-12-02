import SwiftUI
import Charts

enum ScrollPlatform: String, CaseIterable, Identifiable {
    case tiktok = "TikTok"
    case reels = "Reels"
    case ytShorts = "YT Shorts"

    var id: Self { self }

    var color: Color {
        switch self {
        case .tiktok: Color(red: 0.17, green: 0.43, blue: 0.39) // Deep teal
        case .reels: Color.orange
        case .ytShorts: Color.red
        }
    }
}

struct HourlyScrollEntry: Identifiable {
    let id = UUID()
    let hour: Int
    let platform: ScrollPlatform
    let minutes: Double

    var hourLabel: String {
        String(format: "%02d:00", hour)
    }
}

struct HourlyScrollingChartView: View {
    let data: [HourlyScrollEntry] = [
        HourlyScrollEntry(hour: 8, platform: .tiktok, minutes: 12),
        HourlyScrollEntry(hour: 12, platform: .reels, minutes: 14),
        HourlyScrollEntry(hour: 12, platform: .ytShorts, minutes: 10),
        HourlyScrollEntry(hour: 18, platform: .tiktok, minutes: 15),
        HourlyScrollEntry(hour: 21, platform: .tiktok, minutes: 25),
        HourlyScrollEntry(hour: 21, platform: .reels, minutes: 17),
        HourlyScrollEntry(hour: 22, platform: .tiktok, minutes: 35),
        HourlyScrollEntry(hour: 22, platform: .reels, minutes: 20),
        HourlyScrollEntry(hour: 23, platform: .ytShorts, minutes: 31)
    ]

    // Total minutes per hour for the top annotation label
    private var hourlyTotals: [String: Double] {
        Dictionary(grouping: data, by: \.hourLabel)
            .mapValues { entries in
                entries.reduce(0) { $0 + $1.minutes }
            }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Chart(data) { entry in
                BarMark(
                    x: .value("Hour", entry.hourLabel),
                    y: .value("Minutes", entry.minutes),
                    width: .ratio(0.55)
                )
                .foregroundStyle(by: .value("Platform", entry.platform.rawValue))
                .cornerRadius(4)
                .annotation(position: .top, spacing: 4) {
                    // Show total minutes once on the top segment of each stacked hour
                    if isTopSegment(entry), let total = hourlyTotals[entry.hourLabel] {
                        Text("\(Int(total))m")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .chartForegroundStyleScale([
                ScrollPlatform.tiktok.rawValue: ScrollPlatform.tiktok.color,
                ScrollPlatform.reels.rawValue: ScrollPlatform.reels.color,
                ScrollPlatform.ytShorts.rawValue: ScrollPlatform.ytShorts.color
            ])
            .chartLegend(position: .bottom, alignment: .leading, spacing: 16)
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                        .foregroundStyle(Color.gray.opacity(0.3))
                    AxisValueLabel {
                        if let mins = value.as(Double.self) {
                            Text("\(Int(mins))m")
                                .font(.caption2)
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel()
                        .font(.caption2.weight(.medium))
                }
            }
            .frame(height: 220)
        }
        .padding()
    }

    private func isTopSegment(_ entry: HourlyScrollEntry) -> Bool {
        data.last { $0.hourLabel == entry.hourLabel }?.id == entry.id
    }
}
