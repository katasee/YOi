import SwiftUI

private struct BookingClosedDimming: ViewModifier {
    let isClosed: Bool

    func body(content: Content) -> some View {
        content
            .disabled(isClosed)
            .opacity(isClosed ? OnlineBookingMetrics.Opacity.disabled : 1)
            .animation(.default, value: isClosed)
    }
}

struct OnlineBookingForm: View {
    @Bindable var viewModel: OnlineBookingViewModel
    let onOpenServices: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.sectionSpacing) {
            if viewModel.lacksOfferedService {
                BookingNoServicesCard(onAddService: onOpenServices)
            }

            BookingToggleCard(isEnabled: $viewModel.page.isEnabled)

            BookingPushCard()

            link
                .id(BookingPageField.slug)

            settings
                .modifier(BookingClosedDimming(isClosed: viewModel.page.isEnabled == false))
        }
    }

    @ViewBuilder
    private var link: some View {
        if viewModel.isLinkLocked {
            BookingLockedAddress(address: viewModel.address, isLive: viewModel.link != nil)
        } else {
            BookingAddressField(
                slug: $viewModel.page.slug,
                problem: viewModel.slugProblem,
                isFree: viewModel.isSlugFree
            )
                .modifier(BookingClosedDimming(isClosed: viewModel.page.isEnabled == false))
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.sectionSpacing) {
            ProfileActionRow(
                titleKey: "onlineBooking.services",
                systemImage: "list.bullet.rectangle",
                showsChevron: true,
                action: onOpenServices
            )
            .padding(.horizontal, OnlineBookingMetrics.Spacing.cardPadding)
            .padding(.vertical, OnlineBookingMetrics.Spacing.toggleVerticalPadding)
            .cardSurface(padding: 0, cornerRadius: OnlineBookingMetrics.Size.cardCornerRadius)

            BookingProfileFields(page: $viewModel.page, hasProblem: viewModel.problem)

            BookingSocialsSection(
                socials: $viewModel.page.socials,
                availableNetworks: viewModel.availableNetworks,
                hasProblem: viewModel.problem,
                onAdd: viewModel.add,
                onRemove: viewModel.remove
            )
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var viewModel = OnlineBookingViewModel(
        displayName: "Анна",
        pageRepository: FakeBookingPageRepository(page: OnlineBookingPreviewData.page),
        serviceRepository: FakeServiceRepository(),
        toastCenter: ToastCenter()
    )

    ScrollView {
        OnlineBookingForm(viewModel: viewModel, onOpenServices: {})
            .padding()
    }
    .background(Color.background)
    .environment(OnlineBookingPreviewData.pushSetting())
    .task { await viewModel.observePage() }
    .task { await viewModel.observeServices() }
}
#endif
