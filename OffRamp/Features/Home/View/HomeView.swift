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
                
            }

            Tab("History", systemImage: "clock.arrow.trianglehead.counterclockwise.rotate.90") {
                
            }
            
            Tab("Setting", systemImage: "gearshape") {
                
            }
            
        }
    }
}

#Preview {
    HomeView()
}
