//
//  HistoryView.swift
//  OffRamp
//
//  Created by Dafa Riski on 03/12/26.
//

import SwiftUI

enum TimeRange: String, CaseIterable, Identifiable {
    case today = "Today"
    case past7Days = "7 Days"

    var id: Self { self }
}

struct HistoryView: View {
    @State private var selectedRange: TimeRange = .today
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Session History")
                .font(.largeTitle.bold())
            
            Picker("Time Range", selection: $selectedRange.animation(.snappy)) {
                ForEach(TimeRange.allCases) { range in
                    Text(range.rawValue).tag(range)
                }
            }
            .pickerStyle(.segmented)

            switch selectedRange {
            case .today:
                TodayHistoryView()
                    .transition(.opacity)
            case .past7Days:
                SevenDayHistoryView()
                    .transition(.opacity)
            }
            
        }
        .padding()
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .background(.canvasPrimary)
    }
}

#Preview {
    HistoryView()
}
