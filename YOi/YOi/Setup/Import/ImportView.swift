import SwiftUI

struct ImportView: View {
    let model: ImportViewModel
    let onBack: (() -> Void)?
    let onOpen: (ImportViewModel.Source) -> Void
    let onContinue: () -> Void

    var body: some View {
        SetupScreenLayout(glow: .importing) {
            VStack(alignment: .leading, spacing: 0) {
                SetupHeader(progress: SetupScreen.importing.progress, onBack: onBack)

                SetupTitle(titleKey: "setup.import.title", accentKey: "setup.import.accent")
                    .lineLimit(1)
                    .minimumScaleFactor(ImportMetrics.titleScale)
                    .padding(.top, ImportMetrics.Spacing.titleTop)

                Text("setup.import.subtitle")
                    .font(.elmsSans(.regular, ImportMetrics.FontSize.subtitle))
                    .foregroundStyle(SetupPalette.text)
                    .padding(.top, ImportMetrics.Spacing.subtitleTop)

                sectionTitle("setup.import.calendars")

                calendarButtons

                sectionTitle("setup.import.notebook")

                notebookCards

                ImportNote(textKey: "setup.import.note")
                    .padding(.top, ImportMetrics.Spacing.noteTop)
            }
        } footer: {
            if model.hasImport {
                SetupPrimaryButton(
                    titleKey: "setup.action.next",
                    systemImage: "arrow.right",
                    action: onContinue
                )
            } else {
                SetupSecondaryButton(titleKey: "setup.import.skip", action: onContinue)
            }
        }
    }

    private var calendarButtons: some View {
        HStack(spacing: ImportMetrics.Spacing.sources) {
            ForEach(CalendarSource.allCases) { source in
                CalendarConnectButton(
                    source: source,
                    isConnected: model.connectedCalendars.contains(source),
                    action: { onOpen(.calendars(source)) }
                )
            }
        }
    }

    private var notebookCards: some View {
        VStack(spacing: ImportMetrics.Spacing.cards) {
            ImportSourceCard(
                titleKey: "setup.import.photo.title",
                subtitleKey: "setup.import.photo.subtitle",
                systemImage: "camera",
                action: { onOpen(.photo) }
            )

            ImportSourceCard(
                titleKey: "setup.import.text.title",
                subtitleKey: "setup.import.text.subtitle",
                systemImage: "list.clipboard",
                action: { onOpen(.text) }
            )
        }
    }

    private func sectionTitle(_ titleKey: LocalizedStringKey) -> some View {
        Text(titleKey)
            .font(.elmsSans(.semiBold, ImportMetrics.FontSize.section))
            .foregroundStyle(Color.ink)
            .padding(.top, ImportMetrics.Spacing.sectionTop)
            .padding(.bottom, ImportMetrics.Spacing.sectionBottom)
    }
}

#if DEBUG
#Preview {
    ImportView(
        model: .sample,
        onBack: {},
        onOpen: { _ in },
        onContinue: {}
    )
    .preferredColorScheme(.dark)
}
#endif
