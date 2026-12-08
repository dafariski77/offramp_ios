//
//  OnboardingView.swift
//  OffRamp
//
//  Created by Dafa Riski on 01/12/26.
//

import SwiftData
import SwiftUI

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var currentIndex: Int = 0
    @State private var selectedApps: Set<TrackedSocialApp> = Set(TrackedSocialApp.allCases)
    @State private var selectedPace: Int = 45
    @State private var sleepTime: Date = Self.defaultSleepTime
    @State private var eveningAutoCounterEnabled: Bool = true
    @State private var shortcutsConfigured: Bool = false

    var onComplete: () -> Void = {}

    private let totalSlides = 3

    private var isLastSlide: Bool {
        currentIndex == totalSlides - 1
    }

    private static var defaultSleepTime: Date {
        var comps = Calendar.current.dateComponents([.year, .month, .day], from: .now)
        comps.hour = 22
        comps.minute = 30
        return Calendar.current.date(from: comps) ?? .now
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

                    Text("\(currentIndex + 1)/\(totalSlides)")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.inkSecondary)
                }

                HStack(spacing: 6) {
                    ForEach(0..<totalSlides, id: \.self) { index in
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

                OnboardingBaselineView(
                    selectedApps: $selectedApps,
                    selectedPace: $selectedPace,
                    sleepTime: $sleepTime
                )
                .tag(1)

                OnboardingConnectView(
                    isZeroSetup: $eveningAutoCounterEnabled,
                    shortcutsConfigured: $shortcutsConfigured
                )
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
            persistBaseline()
            onComplete()
        } else {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                currentIndex += 1
            }
        }
    }

    private func persistBaseline() {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: sleepTime)
        let bundleIDs = TrackedSocialApp.allCases
            .filter { selectedApps.contains($0) }
            .map(\.rawValue)

        SessionIngestionService().savePreferences(
            dailyPaceBudgetMinutes: selectedPace,
            targetBedtimeHour: comps.hour ?? 22,
            targetBedtimeMinute: comps.minute ?? 30,
            monitoredBundleIDs: bundleIDs,
            eveningAutoCounterEnabled: eveningAutoCounterEnabled,
            shortcutsConfigured: shortcutsConfigured,
            in: modelContext
        )
    }
}

#Preview {
    OnboardingView()
}
