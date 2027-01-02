import SwiftUI

private struct ConsentRow: View {
    let textKey: LocalizedStringKey
    let systemImage: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: ImportMetrics.Spacing.consentIcon) {
            Image(systemName: systemImage)
                .foregroundStyle(SetupPalette.rose)
                .frame(width: ImportMetrics.Size.consentIconWidth)

            Text(textKey)
                .foregroundStyle(Color.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.elmsSans(.medium, ImportMetrics.FontSize.consentText))
    }
}

struct ImportConsentPopup: View {
    let providerName: String
    let onAgree: () -> Void
    let onDecline: () -> Void

    @State private var hasAgreed = false

    var body: some View {
        PopupContainer(onDismiss: finish) { dismiss in
            Text("setup.consent.title \(providerName)")
                .font(.elmsSans(.bold, ImportMetrics.FontSize.consentTitle))
                .foregroundStyle(Color.ink)
                .fixedSize(horizontal: false, vertical: true)

            Text("setup.consent.message \(providerName)")
                .font(.elmsSans(.regular, ImportMetrics.FontSize.consentText))
                .foregroundStyle(SetupPalette.note)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: ImportMetrics.Spacing.consentRows) {
                ConsentRow(textKey: "setup.consent.notes", systemImage: "doc.text.image")

                ConsentRow(textKey: "setup.consent.events", systemImage: "calendar")
            }

            HStack {
                PopupDismissButton(titleKey: "setup.consent.decline", action: dismiss)

                Spacer()

                CapsuleButton(
                    titleKey: "setup.consent.agree",
                    role: .primary,
                    action: { agree(then: dismiss) }
                )
            }
        }
    }

    private func agree(then dismiss: () -> Void) {
        hasAgreed = true
        dismiss()
    }

    private func finish() {
        if hasAgreed {
            onAgree()
        } else {
            onDecline()
        }
    }
}

#if DEBUG
#Preview {
    Color.background
        .overlay {
            ImportConsentPopup(
                providerName: "Claude",
                onAgree: {},
                onDecline: {}
            )
        }
        .preferredColorScheme(.dark)
}
#endif
