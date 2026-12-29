import Foundation
import Testing
@testable import YOi

@MainActor
struct StatsViewModelTests {
    @Test func startsOnThisMonth() {
        let viewModel = StatsViewModel(
            slotRepository: FakeSlotRepository(),
            summaryRepository: FakeMonthlySummaryRepository()
        )

        #expect(viewModel.canGoForward == false)
        #expect(viewModel.canGoBack)
        #expect(viewModel.monthTitle == title(of: thisMonth))
    }

    @Test func liveMonthCountsSlots() async {
        let lastMonth = month(-1, from: thisMonth)
        let repository = FakeSlotRepository(slots: [
            slot(lastMonth, "10:00", client: "a", price: 500), slot(lastMonth, "12:00"),
        ])
        let viewModel = StatsViewModel(
            slotRepository: repository,
            summaryRepository: FakeMonthlySummaryRepository()
        )
        let listening = Task { await viewModel.observeSlots() }
        defer { listening.cancel() }

        await eventually { viewModel.hasLoaded }
        viewModel.showPreviousMonth()
        let stats = viewModel.stats(currency: .pln)

        #expect(stats?.revenueLabel == price(500))
        #expect(stats?.visitsLabel == "1")
        #expect(stats?.freeSlotsLabel == "1")
        #expect(stats?.isMonthFinished == true)
        #expect(viewModel.canGoForward)
    }

    @Test func backStopsAtTheLiveWindow() {
        let viewModel = StatsViewModel(
            slotRepository: FakeSlotRepository(),
            summaryRepository: FakeMonthlySummaryRepository()
        )

        goBackAll(viewModel)

        #expect(viewModel.monthTitle == title(of: liveStart))
    }

    @Test func storedSummaryExtendsBack() async {
        let oldest = month(-2, from: liveStart)
        let viewModel = StatsViewModel(
            slotRepository: FakeSlotRepository(),
            summaryRepository: FakeMonthlySummaryRepository(summaries: [summary(oldest, revenue: 900)])
        )
        goBackAll(viewModel)
        let listening = Task { await viewModel.observeSummaries() }
        defer { listening.cancel() }

        await eventually { viewModel.canGoBack }
        goBackAll(viewModel)
        let stats = viewModel.stats(currency: .pln)

        #expect(viewModel.monthTitle == title(of: oldest))
        #expect(stats?.revenueLabel == price(900))
        #expect(stats?.isMonthFinished == true)
    }

    @Test func monthWithoutSummaryShowsNoStats() async {
        let oldest = month(-2, from: liveStart)
        let viewModel = StatsViewModel(
            slotRepository: FakeSlotRepository(),
            summaryRepository: FakeMonthlySummaryRepository(summaries: [summary(oldest, revenue: 900)])
        )
        goBackAll(viewModel)
        let listening = Task { await viewModel.observeSummaries() }
        defer { listening.cancel() }

        await eventually { viewModel.canGoBack }
        goBackAll(viewModel)
        viewModel.showNextMonth()

        #expect(viewModel.monthTitle == title(of: month(-1, from: liveStart)))
        #expect(viewModel.stats(currency: .pln) == nil)
    }

    @Test func failedSlotsListenerShowsFailure() async {
        let repository = FakeSlotRepository()
        let viewModel = StatsViewModel(
            slotRepository: repository,
            summaryRepository: FakeMonthlySummaryRepository()
        )
        let listening = Task { await viewModel.observeSlots() }
        defer { listening.cancel() }

        await eventually { viewModel.hasLoaded }
        repository.failListeners()
        await eventually { viewModel.hasFailed }

        #expect(viewModel.hasLoaded)
    }

    @Test func failedSummariesListenerShowsFailure() async {
        let repository = FakeMonthlySummaryRepository(summaries: [
            summary(month(-2, from: liveStart), revenue: 900),
        ])
        let viewModel = StatsViewModel(
            slotRepository: FakeSlotRepository(),
            summaryRepository: repository
        )
        goBackAll(viewModel)
        let listening = Task { await viewModel.observeSummaries() }
        defer { listening.cancel() }

        await eventually { viewModel.canGoBack }
        repository.failListeners()
        await eventually { viewModel.hasFailed }

        #expect(viewModel.canGoBack == false)
    }

    @Test func currentTotalsStayWhileAnotherMonthIsOpen() async {
        let viewModel = StatsViewModel(
            slotRepository: FakeSlotRepository(slots: [
                slot(thisMonth, "00:00", client: "a", price: 300),
                slot(month(-1, from: thisMonth), "10:00", client: "a", price: 500),
            ]),
            summaryRepository: FakeMonthlySummaryRepository()
        )
        let listening = Task { await viewModel.observeSlots() }
        defer { listening.cancel() }

        await eventually { viewModel.hasLoaded }
        viewModel.showPreviousMonth()

        #expect(viewModel.stats(currency: .pln)?.revenueLabel == price(500))
        #expect(viewModel.currentTotals?.revenue == 300)
        #expect(viewModel.currentMonthName == DateFormat.monthName.string(from: thisMonth))
    }

    @Test func currentTotalsAreBlankUntilLoadedAndAfterAFailure() async {
        let repository = FakeSlotRepository()
        let viewModel = StatsViewModel(
            slotRepository: repository,
            summaryRepository: FakeMonthlySummaryRepository()
        )
        #expect(viewModel.currentTotals == nil)

        let listening = Task { await viewModel.observeSlots() }
        await eventually { viewModel.currentTotals != nil }
        repository.failListeners()
        await listening.value
        #expect(viewModel.currentTotals == nil)

        repository.holdsSnapshots = true
        let second = Task { await viewModel.observeSlots() }
        defer { second.cancel() }
        await settle()

        #expect(viewModel.currentTotals == nil)
    }

    @Test func showCurrentMonthReturns() {
        let viewModel = StatsViewModel(
            slotRepository: FakeSlotRepository(),
            summaryRepository: FakeMonthlySummaryRepository()
        )
        goBackAll(viewModel)

        viewModel.showCurrentMonth()

        #expect(viewModel.monthTitle == title(of: thisMonth))
    }

    @Test func archiveWritesTheMonthBeforeTheLiveWindow() async {
        let missing = month(-1, from: liveStart)
        let summaries = FakeMonthlySummaryRepository()
        let viewModel = StatsViewModel(
            slotRepository: FakeSlotRepository(slots: [slot(missing, "10:00", client: "a", price: 500)]),
            summaryRepository: summaries
        )

        await viewModel.syncMonthArchive()

        #expect(summaries.summaries.map(\.id) == [StatsCalculator.monthId(missing)])
        #expect(summaries.summaries.first?.revenue == 500)
    }

    @Test func archiveDeletesALiveMonthSummary() async {
        let liveId = StatsCalculator.monthId(liveStart)
        let summaries = FakeMonthlySummaryRepository(summaries: [summary(liveStart, revenue: 300)])
        let viewModel = StatsViewModel(
            slotRepository: FakeSlotRepository(),
            summaryRepository: summaries
        )

        await viewModel.syncMonthArchive()

        #expect(summaries.summaries.contains { $0.id == liveId } == false)
    }

    @Test func archiveKeepsAStoredMonth() async {
        let stored = month(-1, from: liveStart)
        let summaries = FakeMonthlySummaryRepository(summaries: [summary(stored, revenue: 100)])
        let viewModel = StatsViewModel(
            slotRepository: FakeSlotRepository(slots: [slot(stored, "10:00", client: "a", price: 500)]),
            summaryRepository: summaries
        )

        await viewModel.syncMonthArchive()

        #expect(summaries.summaries.map(\.revenue) == [100])
    }

    private var thisMonth: Date {
        StatsCalculator.monthStart(containing: .now)
    }

    private var liveStart: Date {
        Slot.liveMonthsStartDate(now: .now)
    }

    private func month(_ offset: Int, from start: Date) -> Date {
        DateFormat.calendar.date(byAdding: .month, value: offset, to: start)!
    }

    private func title(of month: Date) -> String {
        DateFormat.monthYear.string(from: month)
    }

    private func price(_ value: Int) -> String {
        ServiceFormat.price(value, currency: .pln)
    }

    private func slot(
        _ month: Date,
        _ time: String,
        client: String? = nil,
        price: Int? = nil
    ) -> Slot {
        Slot(
            date: DateFormat.date.string(from: month),
            time: time,
            clientId: client,
            servicePrice: price
        )
    }

    private func summary(_ month: Date, revenue: Int) -> MonthlySummary {
        MonthlySummary(
            id: StatsCalculator.monthId(month),
            revenue: revenue,
            visits: 1,
            clients: 1,
            windows: 1,
            bookedWindows: 1
        )
    }

    private func goBackAll(_ viewModel: StatsViewModel) {
        while viewModel.canGoBack {
            viewModel.showPreviousMonth()
        }
    }
}
