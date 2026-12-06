//
//  HistoryView.swift
//  OffRamp
//
//  Created by Dafa Riski on 03/12/26.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.dismiss) private var dismiss
    @State var viewModel: HistoryViewModel
    var showsDismissButton: Bool = false

    private func timeWindowLabel(for date: Date) -> String {
        let hour = Calendar.current.component(.hour, from: date)
        if hour < 12 { return "MORNING" }
        if hour < 18 { return "AFTERNOON" }
        return "EVENING WIND-DOWN"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Session Record")
                    .font(.largeTitle.bold())
                
                Spacer()
                
                if showsDismissButton {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.headline)
                    .foregroundStyle(.accentPrimary)
                }
            }
            
            Picker("Window", selection: $viewModel.scopeDays.animation(.snappy)) {
                Text("Today").tag(1)
                Text("7 Days").tag(7)
            }
            .pickerStyle(.segmented)
            
            if viewModel.filteredSessions.isEmpty {
                ContentUnavailableView(
                    "No Sessions Yet",
                    systemImage: "clock.arrow.circlepath",
                    description: Text("Tracked sessions for \(viewModel.scopeDays == 1 ? "today" : "the last 7 days") will appear here.")
                )
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 20) {
                        ForEach(viewModel.filteredSessions) { session in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(timeWindowLabel(for: session.startedAt))
                                    .font(.system(size: 11, weight: .semibold))
                                    .tracking(0.8)
                                    .foregroundStyle(.inkSecondary)
                                
                                AppCard {
                                    VStack(alignment: .leading, spacing: 10) {
                                        HStack(alignment: .top) {
                                            VStack(alignment: .leading, spacing: 6) {
                                                Text(session.appDisplayName)
                                                    .font(.title3.weight(.medium))
                                                
                                                Text(session.startedAt, style: .time)
                                                    .font(.subheadline)
                                                    .foregroundStyle(.inkSecondary)
                                            }
                                            
                                            Spacer()
                                            
                                            Text("\(Int(session.durationMinutes.rounded()))m")
                                                .padding(.horizontal, 14)
                                                .padding(.vertical, 7)
                                                .background(.surfaceSubtitle, in: Capsule())
                                                .fontWeight(.medium)
                                                .monospacedDigit()
                                                .foregroundStyle(.inkPrimary)
                                        }
                                        
                                        if session.isRapidReopen {
                                            AppBadge(
                                                text: "Rapid reopen",
                                                style: .custom(
                                                    foreground: .accentOchre,
                                                    background: .accentOchre.opacity(0.12),
                                                    border: .accentOchre.opacity(0.35)
                                                ),
                                                size: .regular
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.canvasPrimary)
        .onAppear {
            viewModel.loadSessions()
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: ScrollSession.self, UserPreferences.self, DailyReflection.self, configurations: config)
    let viewModel = HistoryViewModel(modelContext: container.mainContext)

    return HistoryView(viewModel: viewModel)
        .modelContainer(container)
}
