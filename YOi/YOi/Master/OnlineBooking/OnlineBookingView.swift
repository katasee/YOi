import SwiftUI

struct OnlineBookingView: View {
    @State private var viewModel: OnlineBookingViewModel
    @Environment(ToastCenter.self) private var toastCenter: ToastCenter?

    private let onOpenServices: () -> Void

    init(viewModel: OnlineBookingViewModel, onOpenServices: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onOpenServices = onOpenServices
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.sectionSpacing) {
                if viewModel.hasOfferedService == false {
                    BookingNoServicesCard(onAddService: onOpenServices)
                }

                BookingToggleCard(isEnabled: $viewModel.page.isEnabled)

                settings
                    .disabled(viewModel.page.isEnabled == false)
                    .opacity(viewModel.page.isEnabled ? 1 : OnlineBookingMetrics.Opacity.disabled)
                    .animation(.default, value: viewModel.page.isEnabled)
            }
            .padding(.horizontal, OnlineBookingMetrics.Spacing.horizontalPadding)
            .padding(.top, OnlineBookingMetrics.Spacing.contentTopPadding)
            .padding(.bottom, OnlineBookingMetrics.Spacing.contentBottomPadding)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("onlineBooking.title")
                    .font(.elmsSans(.semiBold, 17))
                    .foregroundStyle(Color.ink)
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button("onlineBooking.action.save", systemImage: "checkmark", action: save)
                    .disabled(viewModel.canSave == false)
            }
        }
        .onChange(of: viewModel.page.slug, viewModel.normalizeSlug)
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.sectionSpacing) {
            BookingLinkSection(
                slug: $viewModel.page.slug,
                problem: viewModel.slugProblem,
                link: viewModel.link,
                onCopy: copy
            )

            BookingProfileFields(page: $viewModel.page)

            BookingSocialsSection(
                socials: $viewModel.page.socials,
                availableNetworks: viewModel.availableNetworks,
                onAdd: viewModel.add,
                onRemove: viewModel.remove
            )
        }
    }

    private func save() {
        guard viewModel.save() else { return }

        toastCenter?.show(ToastMessage(text: String(localized: "onlineBooking.saved"), style: .success))
    }

    private func copy(_ link: URL) {
        UIPasteboard.general.url = link
        toastCenter?.show(ToastMessage(text: String(localized: "onlineBooking.copied"), style: .success))
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        OnlineBookingView(
            viewModel: OnlineBookingViewModel(
                displayName: "Анна",
                savedPage: OnlineBookingPreviewData.page,
                hasOfferedService: false
            ),
            onOpenServices: {}
        )
    }
}
#endif
