import SwiftUI

struct ImportHeading: View {
    let titleKey: LocalizedStringKey
    let accentKey: LocalizedStringKey
    let subtitleKey: LocalizedStringKey

    var body: some View {
        VStack(alignment: .leading, spacing: ImportMetrics.Spacing.subtitleTop) {
            SetupTitle(titleKey: titleKey, accentKey: accentKey)
                .lineLimit(1)
                .minimumScaleFactor(ImportMetrics.titleScale)

            Text(subtitleKey)
                .font(.elmsSans(.regular, ImportMetrics.FontSize.subtitle))
                .foregroundStyle(SetupPalette.text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, ImportMetrics.Spacing.titleTop)
    }
}

#if DEBUG
#Preview {
    ImportHeading(
        titleKey: "setup.import.title",
        accentKey: "setup.import.accent",
        subtitleKey: "setup.import.subtitle"
    )
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
