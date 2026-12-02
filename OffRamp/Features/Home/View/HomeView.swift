//
//  HomeView.swift
//  OffRamp
//
//  Created by Dafa Riski on 01/12/26.
//

import SwiftUI

struct HomeView: View {
    var body: some View {
        TabView {
            Tab("Dashboard", systemImage: "house") {
                DashboardView()
            }

            Tab("Summary", systemImage: "calendar") {
                SummaryView()
            }

            Tab("History", systemImage: "clock.arrow.trianglehead.counterclockwise.rotate.90") {
                HistoryView()
            }
            
            Tab("Setting", systemImage: "gearshape") {
                SettingView()
            }
        }
        .tint(.accentPrimary)
    }
}

#Preview {
    HomeView()
}
