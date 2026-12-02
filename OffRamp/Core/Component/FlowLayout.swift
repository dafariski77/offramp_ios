import SwiftUI

struct FlowLayout: Layout {
    var horizontalSpacing: CGFloat = 8
    var verticalSpacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrangeSubviews(proposal: proposal, subviews: subviews)
        let width = proposal.width ?? rows.map(\.width).max() ?? 0
        let height = rows.reduce(0) { partialResult, row in
            partialResult + row.height
        } + max(0, CGFloat(rows.count - 1) * verticalSpacing)

        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = arrangeSubviews(proposal: proposal, subviews: subviews)
        var currentY = bounds.minY

        for row in rows {
            var currentX = bounds.minX

            for item in row.items {
                item.subview.place(
                    at: CGPoint(x: currentX, y: currentY),
                    proposal: ProposedViewSize(item.size)
                )
                currentX += item.size.width + horizontalSpacing
            }
            currentY += row.height + verticalSpacing
        }
    }

    private struct Row {
        var items: [(subview: LayoutSubview, size: CGSize)] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func arrangeSubviews(proposal: ProposedViewSize, subviews: Subviews) -> [Row] {
        let maxWidth = proposal.width ?? .infinity
        var rows: [Row] = [Row()]

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            let currentRowIndex = rows.count - 1
            let neededWidth = rows[currentRowIndex].items.isEmpty
                ? size.width
                : rows[currentRowIndex].width + horizontalSpacing + size.width

            // Wrap to a new row if this chip exceeds available width
            if neededWidth > maxWidth && !rows[currentRowIndex].items.isEmpty {
                rows.append(Row(
                    items: [(subview, size)],
                    width: size.width,
                    height: size.height
                ))
            } else {
                rows[currentRowIndex].items.append((subview, size))
                rows[currentRowIndex].width = neededWidth
                rows[currentRowIndex].height = max(rows[currentRowIndex].height, size.height)
            }
        }

        return rows
    }
}
