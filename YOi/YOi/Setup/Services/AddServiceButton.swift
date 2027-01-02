import SwiftUI

struct AddServiceButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label("setup.services.add", systemImage: "plus")
                .font(.elmsSans(.semiBold, SetupServicesMetrics.FontSize.add))
                .foregroundStyle(Color.wine)
                .frame(maxWidth: .infinity, minHeight: SetupServicesMetrics.Size.addHeight)
                .background {
                    RoundedRectangle(cornerRadius: SetupServicesMetrics.Size.corner)
                        .strokeBorder(
                            SetupPalette.dash,
                            style: StrokeStyle(
                                lineWidth: SetupServicesMetrics.Size.outline,
                                dash: SetupServicesMetrics.dash
                            )
                        )
                }
                .contentShape(.rect(cornerRadius: SetupServicesMetrics.Size.corner))
        }
        .buttonStyle(PressableButtonStyle())
    }
}

#if DEBUG
#Preview {
    AddServiceButton(action: {})
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
