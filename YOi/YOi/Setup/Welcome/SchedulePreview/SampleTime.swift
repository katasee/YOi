import SwiftUI

struct SampleTime: View {
    let time: String

    var body: some View {
        Text(verbatim: time)
            .font(.elmsSans(.semiBold, SamplePreviewMetrics.rowFont))
            .frame(width: SamplePreviewMetrics.timeWidth, alignment: .leading)
    }
}

#if DEBUG
#Preview {
    SampleTime(time: "10:00")
        .foregroundStyle(Color.ink)
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
