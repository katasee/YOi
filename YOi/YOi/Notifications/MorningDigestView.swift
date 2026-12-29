import SwiftUI

struct MorningDigestView: View {
    var body: some View {
        ScrollView {
            MorningDigestSection()
                .padding(.horizontal, ProfileMetrics.Spacing.horizontalPadding)
                .padding(.top, ProfileMetrics.Spacing.contentTopPadding)
                .padding(.bottom, ProfileMetrics.Spacing.contentBottomPadding)
        }
        .scrollIndicators(.hidden)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.background)
        .inlineTitle(Text("profile.digest.toggle"))
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        MorningDigestView()
    }
    .environment(
        MorningDigest(
            scheduler: FakeNotificationScheduler(access: .granted),
            slotRepository: FakeSlotRepository(),
            eventRepository: FakeEventRepository(),
            clientRepository: FakeClientRepository()
        )
    )
}
#endif
