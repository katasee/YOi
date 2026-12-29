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
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("profile.digest.toggle")
                    .font(.elmsSans(.semiBold, 17))
                    .foregroundStyle(Color.ink)
            }
        }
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
