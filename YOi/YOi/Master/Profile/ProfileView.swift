import SwiftUI

struct ProfileView: View {
    private enum Popup: String, Identifiable {
        case changePassword
        case deleteAccount

        var id: String { rawValue }
    }

    @State private var viewModel: ProfileViewModel
    @State private var popup: Popup?
    #if DEBUG
    @State private var iPhoneCalendar = CalendarSourceViewModel(
        source: .iPhone,
        sampleAccount: nil,
        sampleCalendars: CalendarsPreviewData.calendars.filter { $0.source == .iPhone }
    )
    @State private var googleCalendar = CalendarSourceViewModel(
        source: .google,
        sampleAccount: CalendarsPreviewData.googleAccount,
        sampleCalendars: CalendarsPreviewData.calendars.filter { $0.source == .google }
    )
    @State private var openSource: CalendarSource?
    #endif
    @Environment(\.openURL) private var openURL
    @Environment(\.currency) private var currency
    @Environment(\.authorizationController) private var authorizationController

    private let profile: UserProfile
    private let onSelectCurrency: (Currency) -> Void
    private let onSignOut: () -> Void
    private let onAccountDeleted: () -> Void

    init(
        viewModel: ProfileViewModel,
        profile: UserProfile,
        onSelectCurrency: @escaping (Currency) -> Void,
        onSignOut: @escaping () -> Void,
        onAccountDeleted: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: viewModel)
        self.profile = profile
        self.onSelectCurrency = onSelectCurrency
        self.onSignOut = onSignOut
        self.onAccountDeleted = onAccountDeleted
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: ProfileMetrics.Spacing.sectionSpacing) {
                    profileCard
                    themeSection
                    currencySection
                    #if DEBUG
                    calendarsSection
                    #endif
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
        .navigationDestination(item: $openSource) { source in
            CalendarSourceView(viewModel: calendarViewModel(for: source))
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

    #if DEBUG
    private var calendarsSection: some View {
        VStack(alignment: .leading, spacing: ProfileMetrics.Spacing.sectionLabelSpacing) {
            SectionLabel(titleKey: "profile.section.calendars")

            VStack(spacing: 0) {
                calendarSourceRow(iPhoneCalendar)

                divider

                calendarSourceRow(googleCalendar)
            }
            .padding(.horizontal, ProfileMetrics.Spacing.cardPadding)
            .padding(.vertical, ProfileMetrics.Spacing.listVerticalPadding)
            .cardSurface(padding: 0, cornerRadius: ProfileMetrics.Size.cardCornerRadius)

            Text("profile.calendars.footer")
                .font(.elmsSans(.regular, 13))
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, ProfileMetrics.Spacing.cardPadding)
        }
    }

    private func calendarSourceRow(_ calendar: CalendarSourceViewModel) -> some View {
        Button {
            open(calendar)
        } label: {
            HStack(spacing: ProfileMetrics.Spacing.rowSpacing) {
                Image(systemName: "calendar")
                    .font(.elmsSans(.medium, ProfileMetrics.Size.rowIcon))
                    .frame(width: ProfileMetrics.Size.rowIconColumn)
                    .foregroundStyle(Color.ink)
                    .accessibilityHidden(true)

                Text(verbatim: calendar.source.name)
                    .font(.elmsSans(.semiBold, 15))
                    .foregroundStyle(Color.ink)

                Spacer(minLength: 0)

                Text(verbatim: calendar.statusText)
                    .font(.elmsSans(.regular, 14))
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(1)

                Image(systemName: "chevron.right")
                    .font(.elmsSans(.semiBold, 13))
                    .foregroundStyle(Color.textTertiary)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: ProfileMetrics.Size.rowMinHeight)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private func open(_ calendar: CalendarSourceViewModel) {
        if calendar.isConnected == false {
            calendar.connect()
        }

        openSource = calendar.source
    }

    private func calendarViewModel(for source: CalendarSource) -> CalendarSourceViewModel {
        switch source {
        case .iPhone: iPhoneCalendar
        case .google: googleCalendar
        }
    }
    #endif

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

            ProfileActionRow(
                titleKey: "profile.action.privacy",
                systemImage: "hand.raised",
                action: openPrivacyPolicy
            )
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
                )
            ),
            profile: ProfilePreviewData.profile,
            onSelectCurrency: { _ in },
            onSignOut: {},
            onAccountDeleted: {}
        )
    }
}
#endif
