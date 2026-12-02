import SwiftUI

struct HorizontalDayStrip: View {
    @Binding var selectedDate: Date
    var daysRange: ClosedRange<Int> = -14...14

    private let calendar = Calendar.current

    private var dates: [Date] {
        let today = calendar.startOfDay(for: Date())
        return daysRange.compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: today)
        }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 10) {
                    ForEach(dates, id: \.self) { date in
                        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
                        let isToday = calendar.isDateInToday(date)

                        DayCell(
                            date: date,
                            isSelected: isSelected,
                            isToday: isToday
                        )
                        .id(date)
                        .onTapGesture {
                            withAnimation(.snappy(duration: 0.2)) {
                                selectedDate = date
                                proxy.scrollTo(date, anchor: .center)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 4)
            }
            .fixedSize(horizontal: false, vertical: true)
            .onAppear {
                let today = calendar.startOfDay(for: selectedDate)
                proxy.scrollTo(today, anchor: .center)
            }
        }
    }
}
