import SwiftUI

struct EntryFieldRow: View {
    let label: Text
    @Binding var text: String
    var placeholder = ""
    var keyboard = UIKeyboardType.default

    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: ReviewMetrics.Spacing.rowItems) {
            label
                .font(.elmsSans(.regular, ReviewMetrics.FontSize.formLabel))
                .foregroundStyle(SetupPalette.note)

            TextField(text: $text, prompt: Text(verbatim: placeholder)) {
                label
            }
            .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.formValue))
            .foregroundStyle(Color.ink)
            .multilineTextAlignment(.trailing)
            .keyboardType(keyboard)
            .submitLabel(.done)
            .focused($isFocused)
            .accessibilityLabel(label)
        }
        .padding(.horizontal, ReviewMetrics.Spacing.formField)
        .frame(minHeight: ReviewMetrics.Size.formField)
        .background(SetupPalette.choice, in: .rect(cornerRadius: ReviewMetrics.Size.formFieldCorner))
        .contentShape(.rect)
        .onTapGesture(perform: focus)
    }

    private func focus() {
        isFocused = true
    }
}

#if DEBUG
#Preview {
    @Previewable @State var name = "Катя"

    EntryFieldRow(label: Text("setup.entry.client"), text: $name)
        .padding()
        .background(Color.card)
        .preferredColorScheme(.dark)
}
#endif
