import SwiftUI

struct ProfessionWheel: View {
    let names: [String]
    @Binding var selection: Int
    @Binding var isScrolling: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var position = ScrollPosition()
    @State private var height: CGFloat = 0

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(geometry.rows, id: \.self) { row in
                    Button {
                        select(row)
                    } label: {
                        Text(verbatim: names[row % names.count])
                            .font(.elmsSans(.semiBold, ProfessionMetrics.font))
                            .tracking(ProfessionMetrics.tracking)
                            .lineLimit(1)
                            .minimumScaleFactor(ProfessionMetrics.textScale)
                            .foregroundStyle(Color.ink)
                            .padding(.horizontal, ProfessionMetrics.textInset)
                            .frame(maxWidth: .infinity)
                            .frame(height: WheelGeometry.rowHeight)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .visualEffect { content, proxy in
                        let center = proxy.bounds(of: .scrollView)?.midY ?? 0
                        let look = WheelGeometry.look(at: proxy.size.height / 2 - center)

                        return content
                            .scaleEffect(look.scale)
                            .offset(y: look.shift)
                            .opacity(look.opacity)
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
        .scrollPosition($position)
        .scrollTargetBehavior(WheelSnapping())
        .onScrollGeometryChange(for: Int.self) { scroll in
            WheelGeometry.row(at: scroll.contentOffset.y, in: scroll.containerSize.height)
        } action: { _, row in
            guard isScrolling, geometry.rows.contains(row) else { return }

            selection = row % names.count
        }
        .onScrollPhaseChange { _, phase in
            isScrolling = phase.isScrolling

            if phase == .idle {
                returnToMiddle()
            }
        }
        .onGeometryChange(for: CGFloat.self, of: \.size.height) { newHeight in
            height = newHeight
            returnToMiddle()
        }
        .background {
            RoundedRectangle(cornerRadius: ProfessionMetrics.bandCorner)
                .fill(Color.raised)
                .strokeBorder(
                    .white.opacity(SetupMetrics.outlineOpacity),
                    lineWidth: SetupMetrics.Size.outline
                )
                .frame(height: ProfessionMetrics.bandHeight)
        }
    }

    private var geometry: WheelGeometry {
        WheelGeometry(count: names.count)
    }

    private func select(_ row: Int) {
        withAnimation(reduceMotion ? nil : .smooth) {
            selection = row % names.count
            position.scrollTo(y: WheelGeometry.offset(centering: row, in: height))
        }
    }

    private func returnToMiddle() {
        position.scrollTo(
            y: WheelGeometry.offset(centering: geometry.middleRow(for: selection), in: height)
        )
    }
}

#if DEBUG
#Preview {
    @Previewable @State var selection = 0
    @Previewable @State var isScrolling = false

    ProfessionWheel(
        names: SetupPreviewData.professions.map(\.name),
        selection: $selection,
        isScrolling: $isScrolling
    )
    .frame(height: ProfessionMetrics.wheelHeight)
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
