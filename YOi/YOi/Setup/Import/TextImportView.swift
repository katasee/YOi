import SwiftUI

struct TextImportView: View {
    @Bindable var model: ImportViewModel
    let onBack: (() -> Void)?
    let onContinue: () -> Void

    @FocusState private var isEditing: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SetupHeader(progress: SetupScreen.text.progress, onBack: onBack)

            Text("setup.text.title")
                .font(.elmsSans(.semiBold, SetupMetrics.FontSize.title))
                .tracking(SetupMetrics.FontSize.titleTracking)
                .foregroundStyle(Color.ink)
                .padding(.top, ImportMetrics.Spacing.compactTitleTop)

            Text("setup.text.subtitle")
                .font(.elmsSans(.regular, ImportMetrics.FontSize.subtitle))
                .foregroundStyle(SetupPalette.note)
                .padding(.top, ImportMetrics.Spacing.subtitleTop)

            editor
                .padding(.top, ImportMetrics.Spacing.editorTop)

            if isEditing == false {
                ImportNote(textKey: "setup.text.note")
                    .padding(.top, ImportMetrics.Spacing.noteTop)
            }

            SetupPrimaryButton(
                titleKey: "setup.action.next",
                systemImage: "arrow.right",
                isEnabled: model.canReadText,
                action: send
            )
            .padding(.top, SetupMetrics.Spacing.footerTop)
            .padding(.bottom, SetupMetrics.Spacing.footerBottom)
        }
        .padding(.horizontal, SetupMetrics.Spacing.horizontalPadding)
        .padding(.top, SetupMetrics.Spacing.contentTop)
        .setupBackground(.text)
    }

    private var editor: some View {
        TextEditor(text: $model.text)
            .focused($isEditing)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .autocorrectionDisabled()
            .foregroundStyle(Color.ink)
            .tint(SetupPalette.rose)
            .background(alignment: .topLeading) {
                if model.text.isEmpty {
                    Text("setup.text.placeholder")
                        .foregroundStyle(Color.textSecondary)
                        .padding(.leading, ImportMetrics.Spacing.placeholderLeading)
                        .padding(.top, ImportMetrics.Spacing.placeholderTop)
                }
            }
            .font(.elmsSans(.regular, ImportMetrics.FontSize.editor))
            .lineSpacing(ImportMetrics.Spacing.editorLine)
            .padding(ImportMetrics.Spacing.editorPadding)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background {
                RoundedRectangle(cornerRadius: ImportMetrics.Size.editorCorner)
                    .fill(SetupPalette.editor)
                    .strokeBorder(SetupPalette.editorRing, lineWidth: ImportMetrics.Size.ring)
            }
            .clipShape(.rect(cornerRadius: ImportMetrics.Size.editorCorner))
    }

    private func send() {
        isEditing = false
        onContinue()
    }
}

#if DEBUG
#Preview {
    TextImportView(model: .sample, onBack: {}, onContinue: {})
        .preferredColorScheme(.dark)
}
#endif
