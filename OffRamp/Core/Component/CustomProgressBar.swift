import SwiftUI

struct CustomBarProgressStyle: ProgressViewStyle {
    var activeColor: Color = .blue
    var inactiveColor: Color = Color.gray.opacity(0.25)
    var height: CGFloat = 10
    var cornerRadius: CGFloat? = nil

    func makeBody(configuration: Configuration) -> some View {
        let fraction = min(max(configuration.fractionCompleted ?? 0, 0), 1)
        let radius = cornerRadius ?? (height / 2)

        VStack(alignment: .leading, spacing: 6) {
            if let label = configuration.label {
                label
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Inactive track
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(inactiveColor)

                    // Active fill
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(activeColor)
                        .frame(width: geometry.size.width * fraction)
                        .animation(.snappy(duration: 0.25), value: fraction)
                }
            }
            .frame(height: height)
        }
    }
}
