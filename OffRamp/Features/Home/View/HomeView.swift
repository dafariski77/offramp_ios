//
//  HomeView.swift
//  OffRamp
//
//  Created by Dafa Riski on 01/12/26.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Bindable var viewModel: HomeViewModel
    @State private var historyViewModel: HistoryViewModel
    @State private var summaryViewModel: SummaryViewModel
    @State private var settingViewModel: SettingViewModel
    
    init(viewModel: HomeViewModel) {
        self.viewModel = viewModel
        _historyViewModel = State(initialValue: viewModel.makeHistoryViewModel())
        _summaryViewModel = State(initialValue: viewModel.makeSummaryViewModel())
        _settingViewModel = State(initialValue: viewModel.makeSettingViewModel())
    }
    
    var body: some View {
        TabView {
            Tab("Dashboard", systemImage: "house") {
                DashboardView(viewModel: viewModel)
            }
            
            Tab("Summary", systemImage: "calendar") {
                SummaryView(viewModel: summaryViewModel)
            }
            
            Tab("History", systemImage: "clock.arrow.trianglehead.counterclockwise.rotate.90") {
                HistoryView(viewModel: historyViewModel)
            }
            
            Tab("Setting", systemImage: "gearshape") {
                SettingView(viewModel: settingViewModel)
            }
        }
        .tint(.accentPrimary)
        .sheet(isPresented: $viewModel.showReflection) {
            // Created once when the sheet opens, not on every parent redraw
            ReflectionView(viewModel: viewModel.makeReflectionViewModel())
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: ScrollSession.self, UserPreferences.self, DailyReflection.self, configurations: config)
    let viewModel = HomeViewModel(modelContext: container.mainContext)
    
    return HomeView(viewModel: viewModel)
        .modelContainer(container)
}
