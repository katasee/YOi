import SwiftUI

struct MasterRootView: View {
    let profile: UserProfile
    let repositories: AppRepositories
    let notificationTaps: NotificationTaps
    let onSignOut: () -> Void
    let onAccountDeleted: () -> Void

    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedTab: MasterTab = .schedule
    @State private var toastCenter: ToastCenter
    @State private var scheduleViewModel: ScheduleViewModel
    @State private var statsViewModel: StatsViewModel
    @State private var cabinetViewModel: CabinetViewModel
    @State private var clientListViewModel: ClientListViewModel
    @State private var tour: OnboardingTour
    @State private var currencySetting: CurrencySetting
    @State private var deviceCalendar: DeviceCalendar
    @State private var googleCalendar: GoogleCalendar
    @State private var morningDigest: MorningDigest
    @State private var bookingPush: BookingPushSetting
    @State private var refusalAlerts: RefusalAlerts
    @State private var offlineWarning: OfflineWarning
    @State private var notificationFeed: BookingNotificationFeed
    @State private var contentBottomInset: CGFloat = 0
    @State private var homeIndicatorInset: CGFloat = 0

    init(
        profile: UserProfile,
        repositories: AppRepositories,
        notificationTaps: NotificationTaps,
        pushDevice: BookingPushDevice,
        onSignOut: @escaping () -> Void,
        onAccountDeleted: @escaping () -> Void
    ) {
        self.profile = profile
        self.repositories = repositories
        self.notificationTaps = notificationTaps
        self.onSignOut = onSignOut
        self.onAccountDeleted = onAccountDeleted
        let toastCenter = ToastCenter()
        _toastCenter = State(initialValue: toastCenter)
        let deviceCalendar = DeviceCalendar(repository: repositories.deviceCalendar)
        _deviceCalendar = State(initialValue: deviceCalendar)
        let googleCalendar = GoogleCalendar(
            repository: repositories.googleCalendar,
            toastCenter: toastCenter
        )
        _googleCalendar = State(initialValue: googleCalendar)
        let morningDigest = MorningDigest(
            scheduler: repositories.notifications,
            slotRepository: repositories.slots,
            eventRepository: repositories.events,
            clientRepository: repositories.clients
        )
        _morningDigest = State(initialValue: morningDigest)
        _bookingPush = State(
            initialValue: BookingPushSetting(
                device: pushDevice,
                scheduler: repositories.notifications,
                toastCenter: toastCenter
            )
        )
        _refusalAlerts = State(initialValue: RefusalAlerts(slotRepository: repositories.slots))
        _offlineWarning = State(
            initialValue: OfflineWarning(
                connectionMonitor: repositories.connection,
                pageRepository: repositories.bookingPage
            )
        )
        let notificationFeed = BookingNotificationFeed(repository: repositories.bookingNotifications)
        _notificationFeed = State(initialValue: notificationFeed)
        _scheduleViewModel = State(
            initialValue: ScheduleViewModel(
                toastCenter: toastCenter,
                slotRepository: repositories.slots,
                clientRepository: repositories.clients,
                serviceRepository: repositories.services,
                templateRepository: repositories.eventTemplates,
                eventRepository: repositories.events,
                messageTemplateRepository: repositories.messageTemplates,
                eventFeeds: [deviceCalendar, googleCalendar]
            )
        )
        let statsViewModel = StatsViewModel(
            slotRepository: repositories.slots,
            summaryRepository: repositories.monthlySummaries
        )
        _statsViewModel = State(initialValue: statsViewModel)
        #if DEBUG
        let calendars: [any CalendarSourceControl] = [deviceCalendar, googleCalendar]
        #else
        let calendars: [any CalendarSourceControl] = [deviceCalendar]
        #endif
        _cabinetViewModel = State(
            initialValue: CabinetViewModel(
                serviceRepository: repositories.services,
                templateRepository: repositories.eventTemplates,
                pageRepository: repositories.bookingPage,
                stats: statsViewModel,
                feed: notificationFeed,
                digest: morningDigest,
                calendars: calendars
            )
        )
        _clientListViewModel = State(
            initialValue: ClientListViewModel(
                clientRepository: repositories.clients,
                slotRepository: repositories.slots
            )
        )
        _tour = State(initialValue: OnboardingTour(step: profile.tourStep, repository: repositories.onboarding))
        _currencySetting = State(
            initialValue: CurrencySetting(
                currency: profile.selectedCurrency,
                toastCenter: toastCenter,
                repository: repositories.currency
            )
        )
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(MasterTab.allCases) { tab in
                Tab(
                    tab.titleKey,
                    systemImage: tab.systemImage,
                    value: tab
                ) {
                    Group {
                        switch tab {
                        case .schedule:
                            ScheduleView(viewModel: scheduleViewModel)
                        case .clients:
                            ClientsView(viewModel: clientListViewModel)
                        case .cabinet:
                            CabinetView(
                                viewModel: cabinetViewModel,
                                statsViewModel: statsViewModel,
                                repositories: repositories,
                                toastCenter: toastCenter,
                                profile: profile,
                                onSelectCurrency: currencySetting.select,
                                onSignOut: onSignOut,
                                onAccountDeleted: onAccountDeleted
                            )
                        }
                    }
                    .tint(Color.accentColor)
                    .environment(tour)
                    .environment(toastCenter)
                    .environment(deviceCalendar)
                    .environment(googleCalendar)
                    .environment(morningDigest)
                    .environment(bookingPush)
                    .environment(offlineWarning)
                    .environment(notificationFeed)
                    .environment(\.currency, currencySetting.currency)
                    .environment(\.popupPresenceChanged) { [tour, toastCenter, refusalAlerts] isOpen in
                        tour.popupPresenceChanged(isOpen)
                        toastCenter.popupPresenceChanged(isOpen)
                        refusalAlerts.popupPresenceChanged(isOpen)
                    }
                    .onGeometryChange(for: CGFloat.self) { proxy in
                        proxy.safeAreaInsets.bottom
                    } action: { inset in
                        contentBottomInset = inset
                    }
                }
            }
        }
        .tint(Color.ink)
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.safeAreaInsets.bottom
        } action: { inset in
            homeIndicatorInset = inset
        }
        .overlay {
            OnboardingOverlay(
                tour: tour,
                selectedTab: selectedTab,
                contentBottomInset: contentBottomInset,
                homeIndicatorInset: homeIndicatorInset,
                currency: currencySetting.currency,
                onSelectCurrency: currencySetting.select
            )
        }
        .bookingBanner(notificationFeed, onOpen: openBanner)
        .toast($toastCenter.message)
        .alert(
            refusalAlerts.notice?.title ?? "",
            isPresented: $refusalAlerts.isPresented,
            presenting: refusalAlerts.notice
        ) { _ in
            Button("common.action.ok", role: .cancel) {}
        } message: { notice in
            Text(verbatim: notice.message)
        }
        .onChange(of: isBannerHeld, initial: true) { _, isHeld in
            notificationFeed.isHeld = isHeld
        }
        .onChange(of: toastCenter.message) { _, message in
            guard let message else { return }

            UINotificationFeedbackGenerator().notificationOccurred(message.style.feedback)
        }
        .task {
            await statsViewModel.syncMonthArchive()
        }
        .task(id: notificationFeed.attempt) {
            await notificationFeed.observe()
        }
        .task {
            await deviceCalendar.observeChanges()
        }
        .task {
            await morningDigest.observe()
        }
        .task {
            await bookingPush.refreshAtLaunch()
        }
        .task {
            await refusalAlerts.observe()
        }
        .task {
            await offlineWarning.observeConnection()
        }
        .task {
            await offlineWarning.observePage()
        }
        .task(id: selectedTab == .schedule) {
            guard selectedTab == .schedule else { return }

            await googleCalendar.keepRefreshed()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }

            Task {
                await morningDigest.refreshAccess()
            }

            Task {
                await bookingPush.refreshAccess()
            }

            guard selectedTab == .schedule else { return }

            Task {
                await googleCalendar.refresh()
            }
        }
        .onChange(of: notificationTaps.opensToday, initial: true) { _, opensToday in
            guard opensToday else { return }

            openToday()
        }
        .onChange(of: notificationTaps.booking, initial: true) { _, booking in
            guard let booking else { return }

            openPushed(booking)
        }
    }

    private var isBannerHeld: Bool {
        tour.step != nil || tour.openPopups > 0 || toastCenter.message != nil || refusalAlerts.isPresented
    }

    private func openBanner(_ banner: BookingBanner) {
        selectedTab = .schedule

        switch banner {
        case .one(let notification): scheduleViewModel.openBooking(notification)
        case .several: scheduleViewModel.destination = .notifications
        }
    }

    private func openPushed(_ booking: BookingReference) {
        selectedTab = .schedule
        scheduleViewModel.openBooking(booking, keepsPushedScreen: tour.openPopups > 0)
        notificationFeed.opened(booking.notificationId)
        notificationTaps.consume()
    }

    private func openToday() {
        selectedTab = .schedule
        scheduleViewModel.openDay(DateFormat.date.string(from: .now), keepsPushedScreen: tour.openPopups > 0)
        notificationTaps.consume()
    }
}

#if DEBUG
#Preview {
    MasterRootView(
        profile: ProfilePreviewData.profile,
        repositories: .fake(),
        notificationTaps: NotificationTaps(),
        pushDevice: BookingPushDevice(registrar: FakePushRegistrar(), repository: FakeDeviceRepository()),
        onSignOut: {},
        onAccountDeleted: {}
    )
}
#endif
