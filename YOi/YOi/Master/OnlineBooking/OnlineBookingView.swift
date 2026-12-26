import SwiftUI

struct OnlineBookingView: View {
    private enum Popup: Identifiable {
        case ready(URL)
        case close

        var id: String {
            switch self {
            case .ready: "ready"
            case .close: "close"
            }
        }
    }

    @State private var viewModel: OnlineBookingViewModel
    @State private var popup: Popup?
    @Environment(ToastCenter.self) private var toastCenter: ToastCenter?

    private let onOpenServices: () -> Void

    init(viewModel: OnlineBookingViewModel, onOpenServices: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onOpenServices = onOpenServices
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                if showsForm {
                    OnlineBookingForm(viewModel: viewModel, onOpenServices: onOpenServices)
                        .disabled(viewModel.isSaving)
                        .padding(.horizontal, OnlineBookingMetrics.Spacing.horizontalPadding)
                        .padding(.top, OnlineBookingMetrics.Spacing.contentTopPadding)
                        .padding(.bottom, OnlineBookingMetrics.Spacing.contentBottomPadding)
                }
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: viewModel.refusedField) { _, field in
                scroll(proxy, to: field)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay {
            if showsForm == false {
                ListStatusOverlay(
                    hasLoaded: viewModel.hasFailed,
                    isEmpty: true,
                    titleKey: "onlineBooking.loadFailed.title",
                    messageKey: "onlineBooking.loadFailed.message",
                    hasFailed: true
                )
            }
        }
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
                if viewModel.isSaving {
                    ProgressView()
                        .tint(Color.ink)
                } else {
                    Button("onlineBooking.action.save", systemImage: "checkmark", action: save)
                        .disabled(viewModel.canSave == false)
                }
            }
        }
        .onChange(of: viewModel.page.slug, viewModel.normalizeSlug)
        .onChange(of: viewModel.page.isEnabled, confirmClosing)
        .fullScreenCover(item: $popup) { popup in
            popupContent(popup)
                .presentationBackground(.clear)
        }
        .task {
            await viewModel.observePage()
        }
        .task {
            await viewModel.observeServices()
        }
    }

    private var showsForm: Bool {
        viewModel.hasLoaded && viewModel.hasFailed == false
    }

    @ViewBuilder
    private func popupContent(_ popup: Popup) -> some View {
        switch popup {
        case .ready(let link):
            BookingReadyPopup(
                link: link,
                onCopied: showCopied,
                onDismiss: hidePopup
            )
        case .close:
            BookingClosePopup(
                onKeepOpen: viewModel.keepOpen,
                onClose: close,
                onDismiss: hidePopup
            )
        }
    }

    private func save() {
        Task { @MainActor in
            guard let link = await viewModel.save() else { return }

            show(.ready(link))
        }
    }

    private func scroll(_ proxy: ScrollViewProxy, to field: BookingPageField?) {
        guard let field else { return }

        withAnimation {
            proxy.scrollTo(field, anchor: .center)
        }
    }

    private func showCopied() {
        toastCenter?.show(.linkCopied)
    }

    private func confirmClosing() {
        guard viewModel.needsCloseConfirmation else { return }

        show(.close)
    }

    private func close() {
        Task { @MainActor in
            await viewModel.close()
        }
    }

    private func show(_ popup: Popup) {
        withoutPresentationAnimation {
            self.popup = popup
        }
    }

    private func hidePopup() {
        withoutPresentationAnimation {
            popup = nil
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        OnlineBookingView(
            viewModel: OnlineBookingViewModel(
                displayName: "Анна",
                pageRepository: FakeBookingPageRepository(page: OnlineBookingPreviewData.page),
                serviceRepository: FakeServiceRepository(),
                toastCenter: ToastCenter()
            ),
            onOpenServices: {}
        )
    }
}
#endif
