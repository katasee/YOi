import SwiftUI

struct EntryFormPopup: View {
    enum Outcome {
        case saved(ImportedEntry)
        case deleted(ImportedEntry.ID)
        case closed
    }

    let entry: ImportedEntry
    let currency: Currency
    let onFinish: (Outcome) -> Void

    @State private var form: EntryForm
    @State private var outcome = Outcome.closed

    init(
        entry: ImportedEntry,
        currency: Currency,
        onFinish: @escaping (Outcome) -> Void
    ) {
        self.entry = entry
        self.currency = currency
        self.onFinish = onFinish
        _form = State(initialValue: EntryForm(entry))
    }

    var body: some View {
        PopupContainer(onDismiss: finish) { dismiss in
            HStack {
                Text("setup.entry.title")
                    .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.formTitle))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(ReviewMetrics.textScale)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Button("setup.entry.delete") { close(.deleted(entry.id), dismiss) }
                    .buttonStyle(.plain)
                    .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.formLabel))
                    .foregroundStyle(Color.destructive)
                    .frame(minHeight: ReviewMetrics.Size.choiceHeight)
                    .contentShape(.rect)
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
        .onChange(of: form.time) {
            form.time = EntryForm.maskedTime(form.time)
        }
        .onChange(of: form.price) {
            form.price = EntryForm.maskedPrice(form.price)
        }
    }

    private var saved: ImportedEntry? {
        form.applied(to: entry)
    }

    private var fields: some View {
        VStack(spacing: ReviewMetrics.Spacing.form) {
            EntryFieldRow(label: Text("setup.entry.client"), text: $form.name)

            EntryDayPicker(date: $form.date)

            EntryFieldRow(
                label: Text("setup.entry.time"),
                text: $form.time,
                placeholder: "00:00",
                keyboard: .numberPad
            )

            EntryFieldRow(label: Text("setup.entry.service"), text: $form.service)

            EntryFieldRow(
                label: Text("setup.entry.price \(currency.rawValue)"),
                text: $form.price,
                placeholder: "0",
                keyboard: .numberPad
            )
        }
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
                currency: .pln,
                onFinish: { _ in }
            )
        }
        .preferredColorScheme(.dark)
}
#endif
