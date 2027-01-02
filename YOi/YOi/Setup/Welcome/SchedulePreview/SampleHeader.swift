import SwiftUI

struct SampleHeader: View {
    let month: String

    var body: some View {
        HStack(spacing: SamplePreviewMetrics.headerSpacing) {
            HStack(spacing: SamplePreviewMetrics.monthSpacing) {
                Text(verbatim: month)
                    .font(.elmsSans(.medium, SamplePreviewMetrics.monthFont))

                Image(systemName: "chevron.down")
                    .font(.elmsSans(.semiBold, SamplePreviewMetrics.chevronFont))
                    .foregroundStyle(Color.textSecondary)
            }

            Spacer(minLength: 0)

            ForEach(["bell", "paperplane", "calendar.badge.plus"], id: \.self) { icon in
                Image(systemName: icon)
                    .font(.elmsSans(.medium, SamplePreviewMetrics.iconFont))
                    .frame(width: SamplePreviewMetrics.icon, height: SamplePreviewMetrics.icon)
                    .raisedSurface(.circle)
            }
        }
    }
}

#if DEBUG
#Preview {
    SampleHeader(month: DateFormat.monthYear.string(from: .now).capitalized)
        .foregroundStyle(Color.ink)
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
