import SwiftUI

struct CalendarConnectButton: View {
    let source: CalendarSource
    let isConnected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: ImportMetrics.Spacing.sourceIcon) {
                icon

                title
                    .font(.elmsSans(.semiBold, ImportMetrics.FontSize.source))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, minHeight: ImportMetrics.Size.sourceHeight)
            .importCard(cornerRadius: ImportMetrics.Size.sourceCorner, isConnected: isConnected)
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var title: Text {
        isConnected ? Text("setup.import.connected") : Text(verbatim: source.brand)
    }

    @ViewBuilder
    private var icon: some View {
        switch source {
        case .iPhone:
            Image(systemName: "apple.logo")
                .font(.elmsSans(.regular, ImportMetrics.Size.sourceIcon))
                .foregroundStyle(Color.ink)
        case .google:
            Image(.googleLogo)
                .resizable()
                .frame(width: ImportMetrics.Size.sourceIcon, height: ImportMetrics.Size.sourceIcon)
        }
    }
}

#if DEBUG
#Preview {
    HStack {
        CalendarConnectButton(source: .iPhone, isConnected: true, action: {})

        CalendarConnectButton(source: .google, isConnected: false, action: {})
    }
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
