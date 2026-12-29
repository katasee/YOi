import SwiftUI

struct CabinetIcon: View {
    let systemImage: String
    let isActive: Bool

    var body: some View {
        Image(systemName: systemImage)
            .font(.elmsSans(.medium, CabinetMetrics.Size.icon))
            .foregroundStyle(isActive ? Color.iconActive : Color.iconTint)
            .frame(
                minWidth: CabinetMetrics.Size.iconFrame,
                minHeight: CabinetMetrics.Size.iconFrame,
                alignment: .leading
            )
    }
}

#if DEBUG
#Preview {
    HStack {
        CabinetIcon(systemImage: "link", isActive: true)
        CabinetIcon(systemImage: "link", isActive: false)
    }
    .padding()
    .background(Color.background)
}
#endif
