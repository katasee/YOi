import SwiftUI

private enum SchedulePopup: Identifiable {
    case fillMonth(FillMonthViewModel, AddPlanViewModel)
    case jumpToDate(JumpToDateViewModel)
    case sendSchedule(SendScheduleViewModel)
    case bookClient(BookClientViewModel)
    case bookingActions(BookingActionsViewModel)
    case planActions(PlanActionsViewModel)
    case quickAdd(QuickBookViewModel, AddPlanViewModel?)
    case cancelNotice(CancelNotice)

    var id: AnyHashable {
        switch self {
        case .fillMonth(let viewModel, _): viewModel.id
        case .jumpToDate(let viewModel): viewModel.id
        case .sendSchedule(let viewModel): viewModel.id
        case .bookClient(let viewModel): viewModel.id
        case .bookingActions(let viewModel): viewModel.id
        case .planActions(let viewModel): viewModel.id
        case .quickAdd(let viewModel, _): viewModel.id
        case .cancelNotice(let notice): notice.id
        }
    }
}

struct ScheduleView: View {
    @Environment(\.currency) private var currency
    @State private var viewModel: ScheduleViewModel
    @State private var openRowId: String?
    @State private var highlightedRowId: String?
    @State private var popup: SchedulePopup?
    @State private var monthScrollRequest = 0
    @State private var pendingCardClientId: String?
    @State private var pendingDayId: String?
    @State private var pendingDelete: SlotItem?
    @State private var isConfirmingDelete = false
    @Environment(OnboardingTour.self) private var tour: OnboardingTour?
    @Environment(ToastCenter.self) private var toastCenter: ToastCenter?
    @Environment(OfflineWarning.self) private var offlineWarning: OfflineWarning?
    @Environment(BookingNotificationFeed.self) private var notificationFeed: BookingNotificationFeed?

    init(viewModel: ScheduleViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScheduleHeader(monthTitle: viewModel.monthTitle(), onOpenMonth: openJumpToDate) {
                    NotificationBell(
                        hasUnseen: notificationFeed?.hasUnseen == true,
                        action: openNotifications
                    )

                    RoundIconButton(
                        systemImage: "paperplane",
                        accessibilityLabel: "schedule.action.sendSchedule",
                        action: openSendSchedule
                    )
                    .onboardingTarget(.sendSchedule)
                    .disabled(viewModel.areSlotsReady == false)

                    RoundIconButton(
                        systemImage: "calendar.badge.plus",
                        accessibilityLabel: "schedule.action.addSlots",
                        action: openFillMonth
                    )
                    .onboardingTarget(.fillMonth)
                    .disabled(viewModel.areSlotsReady == false)
                }

                ScheduleModeSwitch(
                    mode: $viewModel.mode,
                    canShowPreviousMonth: viewModel.canShowPreviousMonth(),
                    onPreviousMonth: { viewModel.showPreviousMonth() },
                    onNextMonth: { viewModel.showNextMonth() }
                )
                .padding(.horizontal, ScheduleMetrics.Spacing.horizontalPadding)
                .padding(.top, ScheduleMetrics.Spacing.modeSwitchTopPadding)
                .padding(.bottom, ScheduleMetrics.Spacing.modeSwitchBottomPadding)

                if offlineWarning?.isVisible == true {
                    OfflineStrip()
                        .padding(.horizontal, ScheduleMetrics.Spacing.horizontalPadding)
                        .padding(.vertical, ScheduleMetrics.Spacing.offlineStripVerticalPadding)
                }

                switch viewModel.mode {
                case .week:
                    week
                case .month:
                    month
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.background)
            .weekSwipe(selectedDate: $viewModel.selectedDate, isEnabled: viewModel.mode == .week)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $viewModel.destination, destination: destinationView)
            .simultaneousGesture(TapGesture().onEnded(closeOpenRow))
            .task {
                await viewModel.observeSlots()
            }
            .task {
                await viewModel.observeClients()
            }
            .task {
                await viewModel.observeServices()
            }
            .task {
                await viewModel.observePlans()
            }
            .task {
                await viewModel.observeTemplates()
            }
            .task {
                await viewModel.observeMessageTemplate()
            }
            .task(id: viewModel.requestedBookingId) {
                await viewModel.confirmRequestedBooking()
            }
            .onChange(of: viewModel.selectedDate, closeOpenRow)
            .onChange(of: isBookingStepReady, initial: true, showFreeWindowForBooking)
            .onChange(of: viewModel.isRequestedBookingReady, initial: true, highlightRequestedBooking)
            .task(id: highlightedRowId, fadeHighlight)
            .onChange(of: onboardingProgress, initial: true) { _, steps in
                tour?.record(steps)
            }
            .fullScreenCover(item: $popup, onDismiss: applyPending) { popup in
                popupView(popup)
                    .presentationBackground(.clear)
            }
            .alert(
                "schedule.delete.booked.title",
                isPresented: $isConfirmingDelete,
                presenting: pendingDelete
            ) { item in
                Button("schedule.delete.booked.action", role: .destructive) {
                    delete(item)
                }

                Button("common.action.cancel", role: .cancel) {}
            } message: { item in
                Text("schedule.delete.booked.message \(item.booking?.guestName ?? "")")
            }
        }
    }

    @ViewBuilder
    private func destinationView(_ destination: ScheduleDestination) -> some View {
        switch destination {
        case .clientCard(let clientId):
            ClientCardView(viewModel: viewModel.makeClientCardViewModel(clientId: clientId))
        case .notifications:
            if let notificationFeed {
                BookingNotificationsView(feed: notificationFeed, onOpen: viewModel.openBooking)
            }
        }
    }

    @ViewBuilder
    private var week: some View {
        WeekDayStrip(selectedDate: $viewModel.selectedDate)
            .padding(.vertical, ScheduleMetrics.Spacing.stripVerticalPadding)

        TimelineView(.everyMinute) { context in
            content(
                viewModel.items(now: context.date, currency: currency),
                canQuickAdd: viewModel.canQuickAdd(now: context.date)
            )
        }
    }

    @ViewBuilder
    private var month: some View {
        if viewModel.areSlotsReady {
            TimelineView(.everyMinute) { context in
                MonthTableView(
                    table: viewModel.monthTable(now: context.date, currency: currency),
                    scrollTargetDayId: viewModel.monthScrollTarget(now: context.date),
                    scrollRequest: monthScrollRequest,
                    onOpenSlot: openSlot,
                    onOpenPlan: openPlanActions,
                    onOpenDay: { viewModel.openDay($0) }
                )
            }
        } else {
            statusOverlay(isEmpty: true)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    @ViewBuilder
    private func popupView(_ popup: SchedulePopup) -> some View {
        switch popup {
        case .fillMonth(let fillMonth, let addPlan):
            FillMonthPopup(
                viewModel: fillMonth,
                addPlan: addPlan,
                onAddPlans: viewModel.addPlans,
                onReplacePlans: viewModel.replaceWindows(_:with:),
                onCutPlans: viewModel.applyingCuts(_:to:),
                onAdded: noteAdded,
                onDismiss: closePopup
            )
        case .jumpToDate(let jumpToDate):
            JumpToDatePopup(
                viewModel: jumpToDate,
                onPick: jump(toDayId:),
                onDismiss: closePopup
            )
        case .sendSchedule(let sendSchedule):
            SendSchedulePopup(
                viewModel: sendSchedule,
                onCopied: { tour?.record([.sendSchedule]) },
                onDismiss: closePopup
            )
        case .bookClient(let bookClient):
            BookClientPopup(
                viewModel: bookClient,
                onCutPlans: viewModel.applyingCuts(_:to:),
                onAdded: noteAdded,
                onDismiss: closePopup
            )
        case .bookingActions(let bookingActions):
            BookingActionsPopup(
                viewModel: bookingActions,
                onOpenCard: { pendingCardClientId = $0 },
                onRescheduled: { pendingDayId = $0 },
                onCutPlans: viewModel.cutPlans,
                onDismiss: closePopup
            )
        case .planActions(let planActions):
            PlanActionsPopup(
                viewModel: planActions,
                onUpdate: { plan in
                    viewModel.updatePlan(plan)
                    pendingDayId = plan.date
                },
                onDelete: viewModel.deletePlan(id:),
                onReplace: { windows, plan in
                    viewModel.replaceWindows(windows, moving: plan)
                    pendingDayId = plan.date
                },
                onDismiss: closePopup
            )
        case .quickAdd(let quickBook, let addPlan):
            QuickAddPopup(
                quickBook: quickBook,
                addPlan: addPlan,
                onAddPlans: viewModel.addPlans,
                onReplacePlans: viewModel.replaceWindows(_:with:),
                onCutPlans: viewModel.applyingCuts(_:to:),
                onAdded: noteAdded,
                onDismiss: closePopup
            )
        case .cancelNotice(let notice):
            CancelNoticePopup(notice: notice, onDismiss: closePopup)
        }
    }

    private func content(_ items: [ScheduleItem], canQuickAdd: Bool) -> some View {
        VStack(spacing: ScheduleMetrics.Spacing.rowSpacing) {
            if viewModel.hasFailed == false {
                ForEach(viewModel.unavailableSources) { source in
                    CalendarUnavailableLine(source: source)
                        .padding(.horizontal, ScheduleMetrics.Spacing.horizontalPadding)
                }
            }

            day(items, canQuickAdd: canQuickAdd)
        }
    }

    private func day(_ items: [ScheduleItem], canQuickAdd: Bool) -> some View {
        ZStack {
            if items.isEmpty == false {
                list(items, canQuickAdd: canQuickAdd)
            }

            if items.isEmpty && canQuickAdd {
                VStack(spacing: ScheduleMetrics.Spacing.quickAddSpacing) {
                    statusOverlay(isEmpty: true)
                        .fixedSize(horizontal: false, vertical: true)

                    QuickAddDayButton(action: openQuickAdd)
                }
                .padding(.horizontal, ScheduleMetrics.Spacing.horizontalPadding)
            } else {
                statusOverlay(isEmpty: items.isEmpty)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func statusOverlay(isEmpty: Bool) -> some View {
        ListStatusOverlay(
            hasLoaded: viewModel.hasLoaded,
            isEmpty: isEmpty,
            titleKey: emptyTitleKey,
            messageKey: emptyMessageKey,
            hasFailed: viewModel.hasFailed
        )
    }

    private var emptyTitleKey: LocalizedStringKey {
        viewModel.hasFailed ? "schedule.loadFailed.title" : "schedule.empty.title"
    }

    private var emptyMessageKey: LocalizedStringKey {
        viewModel.hasFailed ? "schedule.loadFailed.message" : "schedule.empty.message"
    }

    private func list(_ items: [ScheduleItem], canQuickAdd: Bool) -> some View {
        let firstFreeSlotId = viewModel.firstFreeSlotId(in: items)

        return ScrollViewReader { proxy in
            dayList(items, canQuickAdd: canQuickAdd, firstFreeSlotId: firstFreeSlotId)
                .environment(\.onboardingScroll, proxy)
                .onChange(of: highlightedRowId, initial: true) { _, rowId in
                    guard let rowId else { return }

                    withAnimation {
                        proxy.scrollTo(rowId, anchor: .center)
                    }
                }
        }
    }

    private func dayList(
        _ items: [ScheduleItem],
        canQuickAdd: Bool,
        firstFreeSlotId: String?
    ) -> some View {
        ScrollView {
            LazyVStack(spacing: ScheduleMetrics.Spacing.rowSpacing) {
                ForEach(items) { item in
                    switch item {
                    case .slot(let slot):
                        slotRow(slot)
                            .onboardingTarget(slot.id == firstFreeSlotId ? .freeSlot : nil)
                    case .plan(let plan):
                        planRow(plan)
                    case .externalEvent(let event):
                        ScheduleExternalEventRow(item: event)
                    case .allDayEvent(let event):
                        ScheduleAllDayRow(item: event)
                    }
                }

                if canQuickAdd {
                    QuickAddDayButton(action: openQuickAdd)
                        .padding(.top, ScheduleMetrics.Spacing.quickAddTopPadding)
                }
            }
            .padding(.horizontal, ScheduleMetrics.Spacing.horizontalPadding)
            .padding(.top, ScheduleMetrics.Spacing.listTopPadding)
            .padding(.bottom, ScheduleMetrics.Spacing.contentBottomPadding)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
    }

    private var onboardingProgress: Set<OnboardingStep> {
        guard tour?.step != nil else { return [] }

        return viewModel.completedOnboardingSteps(now: .now)
    }

    private var isBookingStepReady: Bool {
        tour?.step == .booking && viewModel.areSlotsReady
    }

    private func showFreeWindowForBooking() {
        guard isBookingStepReady else { return }

        viewModel.showNearestFreeWindow()
    }

    private func slotRow(_ item: SlotItem) -> some View {
        SwipeToDelete(
            id: item.id,
            openId: $openRowId,
            cornerRadius: ScheduleMetrics.Size.rowCornerRadius,
            onDelete: { requestDelete(item) }
        ) {
            ScheduleSlotRow(
                item: item,
                onBook: { openBookClient(item) },
                onOpenActions: { openBookingActions(item) }
            )
            .rowHighlight(item.id == highlightedRowId)
            .accessibilityAction(named: Text("schedule.action.deleteSlot")) {
                requestDelete(item)
            }
        }
    }

    private func planRow(_ item: PlanItem) -> some View {
        SwipeToDelete(
            id: item.id,
            openId: $openRowId,
            cornerRadius: ScheduleMetrics.Size.rowCornerRadius,
            onDelete: { deletePlan(item) }
        ) {
            SchedulePlanRow(item: item, onOpenActions: { openPlanActions(item) })
                .accessibilityAction(named: Text("schedule.action.deletePlan")) {
                    deletePlan(item)
                }
        }
    }

    private func closeOpenRow() {
        openRowId = nil
    }

    private func openNotifications() {
        viewModel.destination = .notifications
    }

    private func openFillMonth() {
        open(.fillMonth(viewModel.makeFillMonthViewModel(), viewModel.makeAddPlanViewModel(currency: currency)))
    }

    private func openQuickAdd() {
        open(.quickAdd(viewModel.makeQuickBookViewModel(), viewModel.makeQuickAddPlanViewModel(currency: currency)))
    }

    private func openSendSchedule() {
        open(.sendSchedule(viewModel.makeSendScheduleViewModel()))
    }

    private func openJumpToDate() {
        open(.jumpToDate(viewModel.makeJumpToDateViewModel()))
    }

    private func jump(toDayId dayId: String) {
        viewModel.select(dayId: dayId)
        monthScrollRequest += 1
    }

    private func openSlot(_ item: SlotItem) {
        if item.booking == nil {
            openBookClient(item)
        } else {
            openBookingActions(item)
        }
    }

    private func openBookClient(_ item: SlotItem) {
        open(viewModel.makeBookClientViewModel(slotId: item.id).map(SchedulePopup.bookClient))
    }

    private func openBookingActions(_ item: SlotItem) {
        open(viewModel.makeBookingActionsViewModel(slotId: item.id).map(SchedulePopup.bookingActions))
    }

    private func highlightRequestedBooking() {
        guard let slotId = viewModel.takeRequestedBooking() else { return }

        highlightedRowId = slotId
    }

    @MainActor
    @Sendable
    private func fadeHighlight() async {
        guard highlightedRowId != nil, (try? await Task.sleep(for: .seconds(2))) != nil else { return }

        highlightedRowId = nil
    }

    private func openPlanActions(_ item: PlanItem) {
        open(viewModel.makePlanActionsViewModel(planId: item.id, currency: currency).map(SchedulePopup.planActions))
    }

    private func open(_ popup: SchedulePopup?) {
        withoutPresentationAnimation {
            self.popup = popup
        }
    }

    private func closePopup() {
        withoutPresentationAnimation {
            popup = nil
        }
    }

    private func applyPending() {
        if let pendingDayId {
            viewModel.select(dayId: pendingDayId)
            self.pendingDayId = nil
        }

        if let pendingCardClientId {
            viewModel.destination = .clientCard(pendingCardClientId)
            self.pendingCardClientId = nil
        }
    }

    private func noteAdded(_ notice: AddedNotice?) {
        guard let notice else { return }

        toastCenter?.show(notice.toast)

        if let dayId = notice.dayId {
            pendingDayId = dayId
        }
    }

    private func requestDelete(_ item: SlotItem) {
        guard item.booking != nil else {
            delete(item)
            return
        }

        pendingDelete = item
        isConfirmingDelete = true
    }

    private func delete(_ item: SlotItem) {
        guard let notice = viewModel.delete(item.shownWindow) else { return }

        open(.cancelNotice(notice))
    }

    private func deletePlan(_ item: PlanItem) {
        viewModel.deletePlan(id: item.id)
    }
}
