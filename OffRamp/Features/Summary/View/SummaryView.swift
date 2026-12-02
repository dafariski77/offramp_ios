//
//  SummaryView.swift
//  OffRamp
//
//  Created by Dafa Riski on 03/12/26.
//

import SwiftUI

struct SummaryView: View {
    @State private var selectedDate: Date = Calendar.current.startOfDay(for: Date())
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("DailySummary")
                .font(.largeTitle.bold())
            
            HorizontalDayStrip(selectedDate: $selectedDate)
            
            ScrollView {
                VStack {
                    AppCard {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("DAILY AI SUMMARY")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.inkSecondary)
                                
                                Spacer()
                                
                                AppBadge(text: "Sleep Protected", systemImage: "checkmark", style: .success)
                            }
                            
                            Text("31m across 3 sessions—all wrapped up before 22:30.")
                                .font(.headline.weight(.semibold))
                            
                            Text("Most scrolling happened at 17:40 after work (19m on TikTok). You checked in feeling Rested.")
                                .font(.subheadline.weight(.regular))
                                .foregroundStyle(.inkSecondary)
                            
                            
                        }
                        .padding(.bottom, 12)
                    }
                    
                    AppCard {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("24-HOUR RHYTHM & APPS")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.inkSecondary)
                            
                            HourlyScrollingChartView()
                        }
                        .padding(.bottom, 12)
                    }
                    
                    AppCard {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("LOGGED REFLECTION")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.inkSecondary)
                            
                            Text("Rested  ·  Unwinding after work")
                                .font(.headline.weight(.semibold))
                            
                            Button {
                                
                            } label: {
                                Text("45m Daily Pace Maintained")
                            }
                            .buttonStyle(.primary)
                            .disabled(true)
                        }
                        .padding(.bottom, 12)
                    }
                }
                .padding(.bottom, 20)
            }
        }
        .padding()
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .background(.canvasPrimary)
    }
}

#Preview {
    SummaryView()
}
