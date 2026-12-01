//
//  OnboardingView.swift
//  OffRamp
//
//  Created by Dafa Riski on 01/12/26.
//

import SwiftUI

struct OnboardingView: View {
    @State private var currentIndex: Int = 0
    var onComplete: () -> Void = {}
    
    private let slides = ["Slide 1", "Slide 2", "Slide 3"]
    
    private var isLastSlide: Bool {
        currentIndex == slides.count - 1
    }
    
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                HStack {
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            currentIndex -= 1
                        }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.inkSecondary)
                            .frame(width: 32, height: 32)
                    }
                    .padding(6)
                    .background(.surfaceSubtitle)
                    .clipShape(.circle)
                    .opacity(currentIndex > 0 ? 1 : 0)
                    .disabled(currentIndex == 0)
                    
                    Spacer()
                    
                    Text("\(currentIndex + 1)/\(slides.count)")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.inkSecondary)
                }
                
                HStack(spacing: 6) {
                    ForEach(slides.indices, id: \.self) { index in
                        Capsule()
                            .fill(currentIndex == index ? Color.accentPrimary : Color.surfaceSubtitle)
                            .frame(width: 56, height: 4)
                    }
                }
                .animation(.easeInOut(duration: 0.25), value: currentIndex)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            
            TabView(selection: $currentIndex) {
                OnboardingPeripheralView()
                    .tag(0)
                
                OnboardingBaselineView()
                    .tag(1)
                
               OnboardingConnectView()
                    .tag(2)
                
                
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            Spacer()
            
            Button(action: handleButtonTap) {
                Text(isLastSlide ? "Start Tracking" : "Continue")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.accentPrimary, in: Capsule())
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .background(.canvasPrimary)
    }
    
    private func handleButtonTap() {
        if isLastSlide {
            onComplete()
        } else {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                currentIndex += 1
            }
        }
    }
}

#Preview {
    OnboardingView()
}

