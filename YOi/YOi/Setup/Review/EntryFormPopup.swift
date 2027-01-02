import SwiftUI

struct EntryFormPopup: View {
    enum Outcome {
        case saved(ImportedEntry)
        case deleted(ImportedEntry.ID)
        case closed
    }

    let entry: ImportedEntry
    let isNew: Bool
    let onFinish: (Outcome) -> Void

    @State private var form: EntryForm
    @State private var outcome = Outcome.closed
    @FocusState private var isClientFocused: Bool
    @FocusState private var isServiceFocused: Bool

    init(
        entry: ImportedEntry,
        isNew: Bool,
        onFinish: @escaping (Outcome) -> Void
    ) {
        self.entry = entry
        self.isNew = isNew
        self.onFinish = onFinish
        _form = State(initialValue: EntryForm(entry))
    }

    var body: some View {
        PopupContainer(onDismiss: finish) { dismiss in
            HStack {
                Text(isNew ? "setup.entry.new" : "setup.entry.title")
                    .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.formTitle))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(ReviewMetrics.textScale)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if isNew == false {
                    Button("setup.entry.delete") { close(.deleted(entry.id), dismiss) }
                        .buttonStyle(.plain)
                        .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.formLabel))
                        .foregroundStyle(Color.destructive)
                        .frame(minHeight: ReviewMetrics.Size.choiceHeight)
                        .contentShape(.rect)
                }
            }

            PopupScrollContent {
                fields
            }

            HStack {
                PopupDismissButton(titleKey: "common.action.close", action: dismiss)

                Spacer()

                CapsuleButton(
                    titleKey: "setup.entry.save",
                    role: .primary,
                    isEnabled: saved != nil,
                    action: { save(dismiss) }
                )
            }
        }
    }

    private var saved: ImportedEntry? {
        form.applied(to: entry)
    }

    private var fields: some View {
        VStack(spacing: ReviewMetrics.Spacing.form) {
            EntryFieldRow(
                titleKey: "setup.entry.client",
                text: $form.name,
                isFocused: $isClientFocused
            )

            EntryDayPicker(date: $form.date)

            EntryTimeRow(time: $form.time, onOpen: hideKeyboard)

            EntryFieldRow(
                titleKey: "setup.entry.service",
                text: $form.service,
                isFocused: $isServiceFocused
            )
        }
    }

    private func hideKeyboard() {
        isClientFocused = false
        isServiceFocused = false
    }

    private func save(_ dismiss: () -> Void) {
        guard let saved else { return }

        close(.saved(saved), dismiss)
    }

    private func close(_ outcome: Outcome, _ dismiss: () -> Void) {
        self.outcome = outcome
        dismiss()
    }

    private func finish() {
        onFinish(outcome)
    }
}

#if DEBUG
#Preview {
    Color.background
        .overlay {
            EntryFormPopup(
                entry: ReviewPreviewData.entries()[0],
                isNew: false,
                onFinish: { _ in }
            )
        }
        .preferredColorScheme(.dark)
}
#endif
