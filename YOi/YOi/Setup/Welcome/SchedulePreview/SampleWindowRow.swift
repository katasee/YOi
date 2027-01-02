import SwiftUI

struct SampleWindowRow: View {
    let time: String

    var body: some View {
        HStack(spacing: 0) {
            SampleTime(time: time)

            Text("schedule.slot.free")
                .font(.elmsSans(.medium, SamplePreviewMetrics.rowFont))
                .foregroundStyle(Color.textSecondary)

            Spacer()

            Text("schedule.book.submit")
                .font(.elmsSans(.semiBold, SamplePreviewMetrics.rowFont))
                .foregroundStyle(Color.wine)
        }
        .padding(.horizontal, SamplePreviewMetrics.rowPadding)
        .frame(height: SamplePreviewMetrics.windowHeight)
        .overlay {
            RoundedRectangle(cornerRadius: SamplePreviewMetrics.rowCornerRadius)
                .strokeBorder(Color.stroke, style: StrokeStyle(lineWidth: SamplePreviewMetrics.dashWidth, dash: SamplePreviewMetrics.dash))
        }
    }
}

#if DEBUG
#Preview {
    SampleWindowRow(time: "12:00")
        .foregroundStyle(Color.ink)
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
