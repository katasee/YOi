import SwiftUI

struct SampleModes: View {
    var body: some View {
        HStack(spacing: 0) {
            Text("schedule.mode.week")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .raisedSurface(.capsule)

            Text("schedule.mode.month")
                .foregroundStyle(Color.textSecondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .font(.elmsSans(.semiBold, SamplePreviewMetrics.rowFont))
        .padding(SamplePreviewMetrics.modesInset)
        .frame(height: SamplePreviewMetrics.modesHeight)
        .raisedSurface(.capsule)
    }
}

#if DEBUG
#Preview {
    SampleModes()
        .foregroundStyle(Color.ink)
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
