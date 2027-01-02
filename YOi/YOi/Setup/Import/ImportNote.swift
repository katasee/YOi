import SwiftUI

struct ImportNote: View {
    let textKey: LocalizedStringKey

    var body: some View {
        Text(textKey)
            .font(.elmsSans(.regular, ImportMetrics.FontSize.note))
            .foregroundStyle(SetupPalette.note)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, ImportMetrics.Spacing.noteInset)
    }
}

#if DEBUG
#Preview {
    ImportNote(textKey: "setup.import.note")
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
