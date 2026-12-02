//
//  ReflectionView.swift
//  OffRamp
//
//  Created by Dafa Riski on 03/12/26.
//

import SwiftUI

struct ReflectionView: View {
    @State private var selectedFeel: String?
    @State private var selectedReason: String?
    @State private var tommorowPlan: String = ""
    
    private let feels: [String] = [
        "Rested",
        "Neutral",
        "Drained"
    ]
    
    private let reasons: [String] = [
        "Unwinding",
        "Avoiding a task",
        "Short wait",
        "Checking DMs"
    ]
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("EVENING REFLECTION · TUE, DEC 1")
                .font(.caption.bold())
                .foregroundStyle(.accentPrimary)
            
            Text("Evening Reflection")
                .font(.largeTitle.bold())
            
            VStack {
                AppCard {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("HOW DO YOU FEEL TONIGHT?")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.inkSecondary)
                        
                        HStack(alignment: .center, spacing: 14) {
                            ForEach(feels, id: \.self) { feel in
                                SelectionChip(
                                    title: "\(feel)m",
                                    isSelected: selectedFeel == feel,
                                    showCheckmark: false,
                                    action: {
                                        selectedFeel = feel
                                    }
                                )
                            }
                        }
                        .padding(.top, 10)
                    }
                    .padding(.bottom, 12)
                }
                
                AppCard {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("WHAT PULLED YOU IN?")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.inkSecondary)
                        
                        FlowLayout(horizontalSpacing: 14, verticalSpacing: 12) {
                            ForEach(reasons, id: \.self) { reason in
                                SelectionChip(
                                    title: "\(reason)m",
                                    isSelected: selectedReason == reason,
                                    showCheckmark: false,
                                    action: {
                                        selectedReason = reason
                                    }
                                )
                            }
                        }
                        .padding(.top, 10)
                    }
                    .padding(.bottom, 12)
                }
                
                AppCard {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("TOMORROW'S INTENTION · OPTIONAL")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.inkSecondary)
                        
                        ZStack(alignment: .topLeading) {
                            if tommorowPlan.isEmpty {
                                Text("Write your plan for tomorrow...")
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 8)
                                    .allowsHitTesting(false)
                            }

                            TextEditor(text: $tommorowPlan)
                                .scrollContentBackground(.hidden)
                                .frame(minHeight: 40, maxHeight: 80)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(12)
                        .background(.canvasPrimary, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .padding(.bottom, 12)
                }
            }
            
            Spacer()
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                
            } label: {
                Text("Save & View Today's AI Summary")
            }
            .buttonStyle(.primary)
            .clipShape(.capsule)
        }
        .padding()
        .background(.canvasPrimary)
    }
}

#Preview {
    ReflectionView()
}
