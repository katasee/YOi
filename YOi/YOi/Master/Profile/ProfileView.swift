import SwiftUI

struct ProfileView: View {
    private enum Popup: String, Identifiable {
        case changePassword
        case deleteAccount

        var id: String { rawValue }
    }

    @State private var viewModel: ProfileViewModel
    @State private var popup: Popup?
    @Environment(\.openURL) private var openURL
    @Environment(ToastCenter.self) private var toastCenter: ToastCenter?
    @Environment(\.currency) private var currency
    @Environment(\.authorizationController) private var authorizationController

    private let profile: UserProfile
    private let onSelectCurrency: (Currency) -> Void
    private let onOpenOnlineBooking: () -> Void
    private let onSignOut: () -> Void
    private let onAccountDeleted: () -> Void

    init(
        viewModel: ProfileViewModel,
        profile: UserProfile,
        onSelectCurrency: @escaping (Currency) -> Void,
        onOpenOnlineBooking: @escaping () -> Void,
        onSignOut: @escaping () -> Void,
        onAccountDeleted: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: viewModel)
        self.profile = profile
        self.onSelectCurrency = onSelectCurrency
        self.onOpenOnlineBooking = onOpenOnlineBooking
        self.onSignOut = onSignOut
        self.onAccountDeleted = onAccountDeleted
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: ProfileMetrics.Spacing.sectionSpacing) {
                    profileCard
                    #if DEBUG
                    onlineBookingSection
                    #endif
                    themeSection
                    currencySection
                    CalendarsSection()
                    MorningDigestSection()
                    accountSection
                    aboutSection
                }
                .padding(.horizontal, ProfileMetrics.Spacing.horizontalPadding)
                .padding(.top, ProfileMetrics.Spacing.contentTopPadding)
                .padding(.bottom, ProfileMetrics.Spacing.contentBottomPadding)
            }
            .scrollIndicators(.hidden)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("profile.title")
                    .font(.elmsSans(.semiBold, 17))
                    .foregroundStyle(Color.ink)
            }
        }
        .fullScreenCover(item: $popup) { popup in
            popupContent(popup)
                .presentationBackground(.clear)
        }
        #if DEBUG
        .task {
            await viewModel.observeBookingPage()
        }
        #endif
    }

    private var profileCard: some View {
        HStack(spacing: ProfileMetrics.Spacing.profileSpacing) {
            IconBadge(systemName: "person")

            VStack(alignment: .leading, spacing: ProfileMetrics.Spacing.nameEmailSpacing) {
                Text(profile.name)
                    .font(.elmsSans(.semiBold, 17))
                    .foregroundStyle(Color.ink)

                Text(profile.email)
                    .font(.elmsSans(.regular, 14))
                    .foregroundStyle(Color.textSecondary)
            }

            Spacer(minLength: 0)
        }
        .cardSurface(
            padding: ProfileMetrics.Spacing.cardPadding,
            cornerRadius: ProfileMetrics.Size.cardCornerRadius
        )
    }

    private var onlineBookingSection: some View {
        VStack(spacing: 0) {
            ProfileActionRow(
                titleKey: "onlineBooking.title",
                systemImage: "calendar.badge.plus",
                showsChevron: true,
                action: onOpenOnlineBooking
            )

            if let bookingLink = viewModel.bookingLink {
                divider

                BookingLinkRow(link: bookingLink)
                    .padding(.vertical, ProfileMetrics.Spacing.listVerticalPadding)
            }
        }
        .padding(.horizontal, ProfileMetrics.Spacing.cardPadding)
        .padding(.vertical, ProfileMetrics.Spacing.listVerticalPadding)
        .cardSurface(padding: 0, cornerRadius: ProfileMetrics.Size.cardCornerRadius)
    }

    private var themeSection: some View {
        VStack(alignment: .leading, spacing: ProfileMetrics.Spacing.sectionLabelSpacing) {
            SectionLabel(titleKey: "profile.section.theme")

            AppearancePicker()
                .padding(.horizontal, ProfileMetrics.Spacing.cardPadding)
                .padding(.vertical, ProfileMetrics.Spacing.listVerticalPadding)
                .cardSurface(padding: 0, cornerRadius: ProfileMetrics.Size.cardCornerRadius)
        }
    }

    private var currencySection: some View {
        HStack(spacing: ProfileMetrics.Spacing.rowSpacing) {
            Text("profile.currency.title")
                .font(.elmsSans(.semiBold, 15))
                .foregroundStyle(Color.ink)

            Spacer(minLength: 0)

            CurrencyPicker(selected: currency, onSelect: onSelectCurrency)
        }
        .padding(.horizontal, ProfileMetrics.Spacing.cardPadding)
        .cardSurface(padding: 0, cornerRadius: ProfileMetrics.Size.cardCornerRadius)
    }

    private var accountSection: some View {
        VStack(alignment: .leading, spacing: ProfileMetrics.Spacing.sectionLabelSpacing) {
            SectionLabel(titleKey: "profile.section.account")

            VStack(spacing: 0) {
                if viewModel.showsChangePassword {
                    ProfileActionRow(
                        titleKey: "account.action.changePassword",
                        systemImage: "key",
                        action: showChangePassword
                    )

                    divider
                }

                ProfileActionRow(
                    titleKey: "common.action.signOut",
                    systemImage: "rectangle.portrait.and.arrow.right",
                    action: onSignOut
                )

                divider

                ProfileActionRow(
                    titleKey: "account.action.delete",
                    systemImage: "trash",
                    tint: .destructive,
                    action: showDeleteAccount
                )
            }
            .padding(.horizontal, ProfileMetrics.Spacing.cardPadding)
            .padding(.vertical, ProfileMetrics.Spacing.listVerticalPadding)
            .cardSurface(padding: 0, cornerRadius: ProfileMetrics.Size.cardCornerRadius)
        }
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: ProfileMetrics.Spacing.sectionLabelSpacing) {
            SectionLabel(titleKey: "profile.section.about")

            VStack(spacing: 0) {
                ProfileActionRow(
                    titleKey: "profile.action.support",
                    systemImage: "questionmark.circle",
                    action: writeToSupport
                )

                divider

                ProfileActionRow(
                    titleKey: "profile.action.privacy",
                    systemImage: "hand.raised",
                    action: openPrivacyPolicy
                )
            }
            .padding(.horizontal, ProfileMetrics.Spacing.cardPadding)
            .padding(.vertical, ProfileMetrics.Spacing.listVerticalPadding)
            .cardSurface(padding: 0, cornerRadius: ProfileMetrics.Size.cardCornerRadius)
        }
    }

    private var divider: some View {
        Color.hairline
            .frame(height: ProfileMetrics.Size.dividerHeight)
    }

    @ViewBuilder
    private func popupContent(_ popup: Popup) -> some View {
        switch popup {
        case .changePassword:
            ChangePasswordPopup(viewModel: ChangePasswordViewModel(), onDismiss: hidePopup)
        case .deleteAccount:
            DeleteAccountPopup(
                viewModel: DeleteAccountViewModel(
                    appleProvider: AppleSignInRequest(controller: authorizationController)
                ),
                onDeleted: onAccountDeleted,
                onDismiss: hidePopup
            )
        }
    }

    private func writeToSupport() {
        openURL.writeToSupport(toastCenter: toastCenter)
    }

    private func openPrivacyPolicy() {
        openURL(AppLinks.privacyPolicy)
    }

    private func showChangePassword() {
        show(.changePassword)
    }

    private func showDeleteAccount() {
        show(.deleteAccount)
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
#Preview("Профіль") {
    NavigationStack {
        ProfileView(
            viewModel: ProfileViewModel(
                accountRepository: FakeAccountRepository(
                    password: ProfilePreviewData.password,
                    signInMethod: .apple
                ),
                bookingPageRepository: FakeBookingPageRepository(page: OnlineBookingPreviewData.page)
            ),
            profile: ProfilePreviewData.profile,
            onSelectCurrency: { _ in },
            onOpenOnlineBooking: {},
            onSignOut: {},
            onAccountDeleted: {}
        )
    }
    .environment(DeviceCalendar(repository: FakeDeviceCalendarRepository()))
    .environment(GoogleCalendar(repository: FakeGoogleCalendarRepository(), toastCenter: ToastCenter()))
    .environment(
        MorningDigest(
            scheduler: FakeNotificationScheduler(),
            slotRepository: FakeSlotRepository(),
            eventRepository: FakeEventRepository(),
            clientRepository: FakeClientRepository()
        )
    )
}
#endif
