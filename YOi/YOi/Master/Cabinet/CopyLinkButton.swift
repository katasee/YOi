import SwiftUI

struct CopyLinkButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: CabinetMetrics.Spacing.copySpacing) {
                Image(systemName: "doc.on.doc")
                    .font(.elmsSans(.semiBold, CabinetMetrics.Size.copyIcon))

                Text("cabinet.action.copy")
                    .font(.elmsSans(.semiBold, CabinetMetrics.Size.copyTitle))
            }
            .foregroundStyle(Color.wine)
            .padding(.horizontal, CabinetMetrics.Spacing.copyPadding)
            .frame(minHeight: CabinetMetrics.Size.copyMinHeight)
            .background(Color.wineSoft, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(PressableButtonStyle())
        .fixedSize()
    }
}

#if DEBUG
#Preview {
    CopyLinkButton(action: {})
        .padding()
        .background(Color.background)
}
#endif
