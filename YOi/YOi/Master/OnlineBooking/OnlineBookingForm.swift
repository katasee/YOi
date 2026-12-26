import SwiftUI

struct OnlineBookingForm: View {
    @Bindable var viewModel: OnlineBookingViewModel
    let onOpenServices: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.sectionSpacing) {
            if viewModel.lacksOfferedService {
                BookingNoServicesCard(onAddService: onOpenServices)
            }

            BookingToggleCard(isEnabled: $viewModel.page.isEnabled)

            settings
                .disabled(viewModel.page.isEnabled == false)
                .opacity(viewModel.page.isEnabled ? 1 : OnlineBookingMetrics.Opacity.disabled)
                .animation(.default, value: viewModel.page.isEnabled)
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.sectionSpacing) {
            BookingLinkSection(
                slug: $viewModel.page.slug,
                problem: viewModel.slugProblem,
                link: viewModel.link
            )
            .id(BookingPageField.slug)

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
    .task { await viewModel.observePage() }
    .task { await viewModel.observeServices() }
}
#endif
