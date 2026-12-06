//
//  DashboardView.swift
//  OffRamp
//
//  Created by Dafa Riski on 03/12/26.
//

import SwiftUI
import SwiftData

struct DashboardView: View {
    @Bindable var viewModel: HomeViewModel

    private var paceColor: Color {
        switch viewModel.paceStatus {
        case .overPace: return .accentPrimary
        case .approachingPace: return .accentOchre
        case .withinPace: return .accentSage
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("OffRamp")
                    .font(.largeTitle.bold())
                
                VStack(alignment: .leading, spacing: 12) {
                    AppCard {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                Text("TODAY'S PACE")
                                    .font(.system(size: 11, weight: .semibold))
                                    .tracking(0.8)
                                    .foregroundStyle(.inkSecondary)
                                
                                Spacer()
                                
                                HStack(spacing: 4) {
                                    Image(systemName: viewModel.paceStatus == .overPace
                                          ? "exclamationmark.circle"
                                          : "checkmark.circle")
                                    
                                    Text(viewModel.paceStatus == .overPace
                                         ? "Over Pace"
                                         : "Within \(viewModel.preferences.dailyPaceBudgetMinutes)m Pace")
                                }
                                .padding(.vertical, 6)
                                .padding(.horizontal, 10)
                                .background(paceColor.opacity(0.12), in: Capsule())
                                .foregroundStyle(paceColor)
                                .font(.caption.weight(.semibold))
                            }
                            
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Text("\(viewModel.totalTodayMinutes)m")
                                    .font(.system(size: 42, weight: .bold, design: .rounded))
                                    .monospacedDigit()
                                    .foregroundStyle(.inkPrimary)
                                
                                Text("across \(viewModel.todayOpenCount) opens")
                                    .foregroundStyle(.inkSecondary)
                                    .font(.subheadline)
                            }
                            
                            ProgressView(value: min(viewModel.paceRatio, 1.0))
                                .progressViewStyle(
                                    CustomBarProgressStyle(
                                        activeColor: paceColor,
                                        inactiveColor: Color(.surfaceSubtitle),
                                        height: 9,
                                        cornerRadius: 999
                                    )
                                )
                        }
                    }
                    
                    AppCard {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                Text("PATTERN INSIGHT")
                                    .font(.system(size: 11, weight: .semibold))
                                    .tracking(0.8)
                                    .foregroundStyle(.inkSecondary)
                                
                                Spacer()
                                
                                if !viewModel.todaySessions.isEmpty {
                                    HStack(spacing: 4) {
                                        Image(systemName: "checkmark")
                                        
                                        Text("Steady pace")
                                    }
                                    .padding(.vertical, 6)
                                    .padding(.horizontal, 10)
                                    .background(.accentSage.opacity(0.12), in: Capsule())
                                    .foregroundStyle(.accentSage)
                                    .font(.caption.weight(.semibold))
                                }
                            }
                            
                            Text(viewModel.todaySessions.isEmpty
                                 ? "Open TikTok or Instagram via Shortcuts to log your first session."
                                 : "\(viewModel.rapidReopenCount) rapid reopens (<3m) recorded today.")
                            .font(.title3.weight(.semibold))
                            
                            if !viewModel.todaySessions.isEmpty {
                                Button {
                                    viewModel.showReflection = true
                                } label: {
                                    Text("View Daily AI Summary & Reflect")
                                        .bold()
                                }
                                .buttonStyle(.custom(
                                    background: .accentPrimary.opacity(0.1),
                                    foreground: .accentPrimary
                                ))
                                .padding(.top, 4)
                            }
                        }
                    }
                    
                    AppCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("MONITORED APPS")
                                    .font(.system(size: 11, weight: .semibold))
                                    .tracking(0.8)
                                    .foregroundStyle(.inkSecondary)
                                
                                Spacer()
                                
                                Button("History") {
                                    viewModel.showHistory = true
                                }
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.accentPrimary)
                            }
                            
                            VStack(spacing: 0) {
                                ForEach(viewModel.appBreakdowns) { summary in
                                    HStack {
                                        Text(summary.displayName)
                                            .font(.headline.weight(.semibold))
                                        
                                        Spacer()
                                        
                                        Text("\(summary.minutes)m · \(summary.openCount) opens")
                                            .foregroundStyle(.inkSecondary)
                                            .font(.subheadline.monospacedDigit())
                                    }
                                    .padding(.vertical, 10)
                                    
                                    if summary.id != viewModel.appBreakdowns.last?.id {
                                        Divider()
                                    }
                                }
                            }
                        }
                    }

                    Button {
                        viewModel.showReflection = true
                    } label: {
                        Text("Evening Reflection")
                    }
                    .buttonStyle(.primary)
                    .clipShape(.capsule)
                    .padding(.top, 8)
                }
            }
            .padding()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.canvasPrimary)
//        .sheet(isPresented: $viewModel.showHistory) {
//            HistoryView(viewModel: viewModel.makeHistoryViewModel(), showsDismissButton: true)
//        }
//        .sheet(isPresented: $viewModel.showReflection) {
//            ReflectionView(viewModel: viewModel.makeReflectionViewModel())
//        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: ScrollSession.self, UserPreferences.self, DailyReflection.self, configurations: config)
    let viewModel = HomeViewModel(modelContext: container.mainContext)

    return DashboardView(viewModel: viewModel)
        .modelContainer(container)
}
