import SwiftUI

struct DayCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool

    var body: some View {
        VStack(spacing: 6) {
            Text(date.formatted(.dateTime.weekday(.abbreviated)))
                .font(.caption2.weight(.medium))
                .foregroundStyle(isSelected ? .white.opacity(0.85) : .secondary)

            Text(date.formatted(.dateTime.day()))
                .font(.callout.weight(.bold))
                .foregroundStyle(isSelected ? .white : .primary)

            Circle()
                .fill(isToday && !isSelected ? Color.accentColor : .clear)
                .frame(width: 6, height: 6)
        }
        .frame(width: 62, height: 72)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(isSelected ? Color.inkPrimary : Color.white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(
                    isToday && !isSelected ? Color.surfaceSubtitle : Color.clear,
                    lineWidth: 1.5
                )
        )
        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
