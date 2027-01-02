import SwiftUI

struct SetupTitle: View {
    let titleKey: LocalizedStringKey
    let accentKey: LocalizedStringKey
    var alignment = HorizontalAlignment.leading

    var body: some View {
        VStack(alignment: alignment, spacing: 0) {
            Text(titleKey)
                .foregroundStyle(Color.ink)

            Text(accentKey)
                .foregroundStyle(SetupPalette.accent)
        }
        .font(.elmsSans(.semiBold, SetupMetrics.FontSize.title))
        .tracking(SetupMetrics.FontSize.titleTracking)
        .multilineTextAlignment(alignment == .center ? .center : .leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

#if DEBUG
#Preview {
    SetupTitle(titleKey: "setup.welcome.title", accentKey: "setup.welcome.accent")
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
