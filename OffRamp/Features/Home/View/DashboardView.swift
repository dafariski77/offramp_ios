//
//  DashboardView.swift
//  OffRamp
//
//  Created by Dafa Riski on 03/12/26.
//

import SwiftUI

struct DashboardView: View {
    var body: some View {
        VStack(alignment: .leading) {
            Text("OffRamp")
                .font(.largeTitle.bold())
            
            VStack(alignment: .leading, spacing: 16) {
                AppCard {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("TODAY'S SHORT-FORM")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.inkSecondary)
                            
                            Spacer()
                            
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark")
                                
                                Text("With in 45m pace")
                            }
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(.accentSage.opacity(0.1), in: Capsule())
                            .foregroundStyle(.accentSage)
                            .font(.caption.weight(.semibold))
                        }
                        
                        HStack(alignment: .center, spacing: 12) {
                            Text("34m")
                                .font(.largeTitle.bold())
                            
                            Text("of 45m budget · 4 opens")
                                .foregroundStyle(.inkSecondary)
                                .font(.subheadline)
                        }
                        
                        ProgressView(value: 0.3)
                            .progressViewStyle(
                                CustomBarProgressStyle(
                                    activeColor: .accentPrimary,
                                    inactiveColor: Color(.surfaceSubtitle),
                                    height: 9,
                                    cornerRadius: 999
                                )
                            )
                    }
                    .padding(.bottom, 12)
                }
                
                AppCard {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("PATTERN INSIGHT")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.inkSecondary)
                            
                            Spacer()
                            
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark")
                                
                                Text("Steady pace")
                            }
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(.accentSage.opacity(0.1), in: Capsule())
                            .foregroundStyle(.accentSage)
                            .font(.caption.weight(.semibold))
                        }
                        
                        Text("Short-form sessions stayed bounded today.")
                            .font(.title3.weight(.semibold))
                        
                        Button {
                            
                        } label: {
                            Text("View Daily AI Summary & Reflect")
                                .bold()
                        }
                        .buttonStyle(.custom(
                            background: .accentPrimary.opacity(0.1),
                            foreground: .accentPrimary
                        ))
                        .padding(.top, 8)
                    }
                    .padding(.bottom, 12)
                }
                
                AppCard {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("MONITORED APPS")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.inkSecondary)
                        
                        VStack {
                            HStack {
                                Text("TikTok")
                                    .font(.headline.weight(.semibold))
                                
                                Spacer()
                                
                                Text("22m · 3 opens")
                                    .foregroundStyle(.inkSecondary)
                                    .font(.subheadline)
                            }
                            .padding(.vertical, 8)
                            
                            Divider()
                            
                            HStack {
                                Text("Instagram Reels")
                                    .font(.headline.weight(.semibold))
                                
                                Spacer()
                                
                                Text("12m · 1 open")
                                    .foregroundStyle(.inkSecondary)
                                    .font(.subheadline)
                            }
                            .padding(.vertical, 8)
                        }
                    }
                    .padding(.bottom, 12)
                }
            }
        }
        .padding()
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .background(.canvasPrimary)
    }
}

#Preview {
    DashboardView()
}
