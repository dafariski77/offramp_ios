import SwiftUI

struct SelectionChip: View {
    let title: String
    let isSelected: Bool
    var showCheckmark: Bool = true
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                
                if isSelected && showCheckmark {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.bold))
                }
            }
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .foregroundStyle(isSelected ? .white : .primary)
            .background(
                Capsule()
                    .fill(isSelected ? Color.accentPrimary : Color(.secondarySystemBackground))
            )
            .overlay(
                Capsule()
                    .strokeBorder(isSelected ? Color.accentPrimary : Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
