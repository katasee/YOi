import SwiftUI

struct CabinetView: View {
    @State private var path: [CabinetRoute] = []
    @Environment(DeviceCalendar.self) private var deviceCalendar
    @Environment(GoogleCalendar.self) private var googleCalendar
    @Environment(\.currency) private var currency

    let viewModel: CabinetViewModel
    let statsViewModel: StatsViewModel
    let repositories: AppRepositories
    let toastCenter: ToastCenter
    let profile: UserProfile
    let onSelectCurrency: (Currency) -> Void
    let onSignOut: () -> Void
    let onAccountDeleted: () -> Void

    var body: some View {
        NavigationStack(path: $path) {
            CabinetContent(
                state: viewModel.state(currency: currency),
                onOpenProfile: showProfile,
                onOpenStats: showStats,
                onOpenBooking: showOnlineBooking,
                onCopyLink: copyLink,
                onOpenTile: open
            )
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: CabinetRoute.self, destination: destination)
            .task {
                await statsViewModel.observeSlots()
            }
            .task {
                await statsViewModel.observeSummaries()
            }
            .task {
                await statsViewModel.refreshStats()
            }
            .task {
                await viewModel.observeServices()
            }
            .task {
                await viewModel.observeTemplates()
            }
            .task {
                await viewModel.observePage()
            }
        }
    }

    @ViewBuilder
    private func destination(_ route: CabinetRoute) -> some View {
        switch route {
        case .stats:
            StatsView(viewModel: statsViewModel)
        case .services:
            MyServicesView(viewModel: MyServicesViewModel(serviceRepository: repositories.services))
        case .plans:
            MyPlansView(
                viewModel: MyPlansViewModel(
                    templateRepository: repositories.eventTemplates,
                    eventRepository: repositories.events
                )
            )
        case .calendars:
            CalendarsView(onOpenSource: showCalendarSource)
        case .calendarSource(.iPhone):
            CalendarSourceView(control: deviceCalendar)
        case .calendarSource(.google):
            CalendarSourceView(control: googleCalendar)
        case .digest:
            MorningDigestView()
        case .onlineBooking:
            OnlineBookingView(
                viewModel: OnlineBookingViewModel(
                    displayName: profile.name,
                    pageRepository: repositories.bookingPage,
                    serviceRepository: repositories.services,
                    toastCenter: toastCenter
                ),
                onOpenServices: showServices
            )
        case .profile:
            ProfileView(
                viewModel: ProfileViewModel(),
                profile: profile,
                onSelectCurrency: onSelectCurrency,
                onSignOut: onSignOut,
                onAccountDeleted: onAccountDeleted
            )
        }
    }

    private func showProfile() {
        path.append(.profile)
    }

    private func showStats() {
        statsViewModel.showCurrentMonth()
        path.append(.stats)
    }

    private func showOnlineBooking() {
        path.append(.onlineBooking)
    }

    private func showServices() {
        path.append(.services)
    }

    private func showCalendarSource(_ source: CalendarSource) {
        guard path.last == .calendars else { return }

        path.append(.calendarSource(source))
    }

    private func open(_ tile: CabinetTile) {
        path.append(CabinetRoute(tile: tile))
    }

    private func copyLink() {
        guard let link = viewModel.bookingLink else { return }

        UIPasteboard.general.string = link.absoluteString
        toastCenter.show(.linkCopied)
    }
}

#if DEBUG
#Preview {
    let repositories = AppRepositories.fake()
    let toastCenter = ToastCenter()
    let deviceCalendar = DeviceCalendar(repository: repositories.deviceCalendar)
    let googleCalendar = GoogleCalendar(repository: repositories.googleCalendar, toastCenter: toastCenter)
    let digest = MorningDigest(
        scheduler: repositories.notifications,
        slotRepository: repositories.slots,
        eventRepository: repositories.events,
        clientRepository: repositories.clients
    )
    let stats = StatsViewModel(
        slotRepository: FakeSlotRepository(slots: StatsPreviewData.slots),
        summaryRepository: repositories.monthlySummaries
    )

    CabinetView(
        viewModel: CabinetViewModel(
            serviceRepository: repositories.services,
            templateRepository: repositories.eventTemplates,
            pageRepository: FakeBookingPageRepository(page: OnlineBookingPreviewData.page),
            stats: stats,
            feed: BookingNotificationFeed(repository: repositories.bookingNotifications),
            digest: digest,
            calendars: [deviceCalendar, googleCalendar]
        ),
        statsViewModel: stats,
        repositories: repositories,
        toastCenter: toastCenter,
        profile: ProfilePreviewData.profile,
        onSelectCurrency: { _ in },
        onSignOut: {},
        onAccountDeleted: {}
    )
    .environment(deviceCalendar)
    .environment(googleCalendar)
    .environment(digest)
}
#endif
