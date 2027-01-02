import SwiftUI

extension View {
    func entryField() -> some View {
        padding(.horizontal, ReviewMetrics.Spacing.formField)
            .frame(minHeight: ReviewMetrics.Size.formField)
            .background(SetupPalette.choice, in: .rect(cornerRadius: ReviewMetrics.Size.formFieldCorner))
            .contentShape(.rect)
    }
}

struct EntryFieldRow: View {
    let titleKey: LocalizedStringKey
    @Binding var text: String
    let isFocused: FocusState<Bool>.Binding

    var body: some View {
        HStack(spacing: ReviewMetrics.Spacing.rowItems) {
            Text(titleKey)
                .font(.elmsSans(.regular, ReviewMetrics.FontSize.formLabel))
                .foregroundStyle(SetupPalette.note)

            TextField("", text: $text)
                .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.formValue))
                .foregroundStyle(Color.ink)
                .multilineTextAlignment(.trailing)
                .submitLabel(.done)
                .focused(isFocused)
                .accessibilityLabel(Text(titleKey))
        }
        .entryField()
        .onTapGesture(perform: focus)
    }

    private func focus() {
        isFocused.wrappedValue = true
    }
}

#if DEBUG
#Preview {
    @Previewable @State var name = "Катя"
    @Previewable @FocusState var isFocused: Bool

    EntryFieldRow(titleKey: "setup.entry.client", text: $name, isFocused: $isFocused)
        .padding()
        .background(Color.card)
        .preferredColorScheme(.dark)
}
#endif
