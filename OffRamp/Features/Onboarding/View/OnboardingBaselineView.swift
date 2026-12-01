//
//  OnboardingBaselineView.swift
//  OffRamp
//
//  Created by Dafa Riski on 01/12/26.
//

import SwiftUI

struct OnboardingBaselineView: View {
    @State var selectedMedias: [String] = []
    @State var selectedPace: Int = 30
    @State private var sleepTime = Date()
    
    private let socialMedias: [String] = [
        "TikTok",
        "Instagram Reels",
        "Youtube Shorts"
    ]
    
    private let dailyPaces: [Int] = [
        30,
        45,
        60
    ]
    
    private func toggleSelection(for media: String) {
        if let index = selectedMedias.firstIndex(of: media) {
            selectedMedias.remove(at: index)
        } else {
            selectedMedias.append(media)
        }
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            VStack(alignment: .leading, spacing: 12)  {
                Text("YOUR BASELINE")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.accentPrimary)
                
                Text("Set your daily baseline.")
                    .font(.largeTitle.bold())
            }
            
            VStack(spacing: 16) {
                AppCard {
                    VStack(alignment: .leading) {
                        Text("APPS TO MONITOR")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.inkSecondary)
                        
                        
                        VStack(alignment: .center) {
                            ForEach(socialMedias, id: \.self) { media in
                                let isSelected = selectedMedias.contains(media)
                                
                                HStack {
                                    Text(media)
                                    
                                    Spacer()
                                    
                                    if isSelected {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.accentPrimary)
                                    }
                                }
                                .font(.headline.weight(.semibold))
                                .padding(.vertical, 10)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    toggleSelection(for: media)
                                }
                                
                                if media != socialMedias.last {
                                    Divider()
                                }
                            }
                        }
                        .padding(.top, 10)
                        
                    }
                }
                
                AppCard {
                    VStack(alignment: .leading) {
                        Text("DAILY SHORT-FORM PACE")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.inkSecondary)

                        HStack(alignment: .center, spacing: 14) {
                            ForEach(dailyPaces, id: \.self) { pace in
                                SelectionChip(
                                    title: "\(pace)m",
                                    isSelected: selectedPace == pace,
                                    action: {
                                        selectedPace = pace
                                    }
                                )
                            }
                        }
                        .padding(.top, 10)
                    }
                }
                
                AppCard {
                    VStack(alignment: .leading) {
                        Text("PROTECT SLEEP AFTER")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.inkSecondary)

                        HStack(alignment: .center) {
                            Text("Evening Wind-Down")
                                .font(.headline.weight(.semibold))
                            
                            DatePicker(
                                "",
                                selection: $sleepTime,
                                displayedComponents: [.hourAndMinute]
                            )
                        }
                        .padding(.top, 10)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

#Preview {
    OnboardingBaselineView()
}
