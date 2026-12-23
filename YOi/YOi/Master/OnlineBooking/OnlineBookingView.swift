import SwiftUI

struct OnlineBookingView: View {
    @State private var viewModel: OnlineBookingViewModel
    @State private var isReadyPopupShown = false
    @Environment(ToastCenter.self) private var toastCenter: ToastCenter?

    private let onSaved: (BookingPage?) -> Void
    private let onOpenServices: () -> Void

    init(
        viewModel: OnlineBookingViewModel,
        onSaved: @escaping (BookingPage?) -> Void,
        onOpenServices: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: viewModel)
        self.onSaved = onSaved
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
        .fullScreenCover(isPresented: $isReadyPopupShown) {
            if let link = viewModel.link {
                BookingReadyPopup(
                    link: link,
                    onCopied: showCopied,
                    onDismiss: hideReadyPopup
                )
                .presentationBackground(.clear)
            }
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.sectionSpacing) {
            BookingLinkSection(
                slug: $viewModel.page.slug,
                problem: viewModel.slugProblem,
                link: viewModel.link
            )

            ProfileActionRow(
                titleKey: "onlineBooking.services",
                systemImage: "list.bullet.rectangle",
                showsChevron: true,
                action: onOpenServices
            )
            .padding(.horizontal, OnlineBookingMetrics.Spacing.cardPadding)
            .padding(.vertical, OnlineBookingMetrics.Spacing.toggleVerticalPadding)
            .cardSurface(padding: 0, cornerRadius: OnlineBookingMetrics.Size.cardCornerRadius)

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
        guard let result = viewModel.save() else { return }

        onSaved(viewModel.savedPage)

        switch result {
        case .published:
            withoutPresentationAnimation {
                isReadyPopupShown = true
            }
        case .updated:
            toastCenter?.show(ToastMessage(text: String(localized: "onlineBooking.saved"), style: .success))
        }
    }

    private func showCopied() {
        toastCenter?.show(.linkCopied)
    }

    private func hideReadyPopup() {
        withoutPresentationAnimation {
            isReadyPopupShown = false
        }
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
            onSaved: { _ in },
            onOpenServices: {}
        )
    }
}
#endif
