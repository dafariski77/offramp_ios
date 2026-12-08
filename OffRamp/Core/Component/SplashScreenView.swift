import SwiftUI

struct SplashScreenView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var onFinished: () -> Void

    @State private var arcProgress: CGFloat = 0
    @State private var markScale: CGFloat = 0.88
    @State private var contentOpacity: Double = 0
    @State private var titleOffset: CGFloat = 10

    var body: some View {
        ZStack {
            AppTheme.canvasPrimary
                .ignoresSafeArea()

            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .stroke(AppTheme.hairlineBorder, lineWidth: 1.5)
                        .frame(width: 72, height: 72)

                    Circle()
                        .trim(from: 0, to: arcProgress)
                        .stroke(
                            AppTheme.accentSignal,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
                        )
                        .frame(width: 72, height: 72)
                        .rotationEffect(.degrees(-90))

                    Circle()
                        .fill(AppTheme.accentSignal)
                        .frame(width: 8, height: 8)
                }
                .scaleEffect(markScale)
                .opacity(contentOpacity)

                VStack(spacing: 6) {
                    Text("OffRamp")
                        .font(.system(.largeTitle, design: .serif).weight(.semibold))
                        .tracking(-0.5)
                        .foregroundStyle(AppTheme.inkPrimary)

                    Text("Quiet the feed")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.inkSecondary)
                }
                .opacity(contentOpacity)
                .offset(y: titleOffset)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("OffRamp")
        .task {
            if reduceMotion {
                arcProgress = 0.78
                markScale = 1.0
                titleOffset = 0
                withAnimation(.easeOut(duration: 0.25)) {
                    contentOpacity = 1
                }
            } else {
                withAnimation(.easeOut(duration: 0.45)) {
                    contentOpacity = 1
                    markScale = 1.0
                    titleOffset = 0
                }
                withAnimation(.timingCurve(0.22, 1.0, 0.36, 1.0, duration: 0.85).delay(0.1)) {
                    arcProgress = 0.78
                }
            }

            try? await Task.sleep(for: .seconds(1.25))
            onFinished()
        }
    }
}

#Preview {
    SplashScreenView(onFinished: {})
}
