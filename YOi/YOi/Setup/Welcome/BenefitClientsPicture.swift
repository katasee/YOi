import SwiftUI

struct BenefitClientsPicture: View {
    private let initials = Array(String(localized: "setup.benefits.clients.initials"))

    var body: some View {
        HStack(spacing: WelcomeMetrics.Spacing.avatarOverlap) {
            ForEach(SetupPalette.avatars.indices, id: \.self) { index in
                Text(verbatim: index < initials.count ? String(initials[index]) : "")
                    .font(.elmsSans(.semiBold, WelcomeMetrics.FontSize.initial))
                    .foregroundStyle(Color.ink)
                    .frame(width: WelcomeMetrics.Size.avatar, height: WelcomeMetrics.Size.avatar)
                    .background {
                        Circle()
                            .fill(SetupPalette.avatars[index])
                            .strokeBorder(SetupPalette.avatarOutline, lineWidth: WelcomeMetrics.Size.avatarOutline)
                    }
            }
        }
    }
}

#if DEBUG
#Preview {
    BenefitClientsPicture()
        .padding()
        .background(Color.background)
        .preferredColorScheme(.dark)
}
#endif
