import Foundation
import Testing
@testable import YOi

@MainActor
struct SendScheduleViewModelTests {
    @Test func noFreeWindowMakesNoText() {
        let viewModel = makeViewModel(slots: [
            slot("2026-12-11", "10:00", client: "a"), slot("2026-12-09", "10:00"),
        ])

        #expect(viewModel.text == nil)
    }

    @Test func freeWindowMakesText() {
        let viewModel = makeViewModel(slots: [slot("2026-12-11", "10:00")])

        #expect(viewModel.text?.contains(MessageLanguage.uk.defaultHeader) == true)
    }

    @Test func nextMonthPagesAndBackReturns() {
        let viewModel = makeViewModel(slots: [slot("2027-01-05", "10:00")])

        viewModel.showNextMonth()

        #expect(viewModel.canGoBack)
        #expect(viewModel.text != nil)

        viewModel.showPreviousMonth()

        #expect(viewModel.canGoBack == false)
        #expect(viewModel.text == nil)
    }

    @Test func languageChangeSavesAtOnce() {
        let repository = FakeMessageTemplateRepository()
        let viewModel = makeViewModel(repository: repository)

        viewModel.language = .pl

        #expect(repository.saved.last?.messageLanguage == .pl)
    }

    @Test func failedLanguageSaveReportsSave() {
        let repository = FakeMessageTemplateRepository()
        repository.failsWrites = true
        let toastCenter = ToastCenter()
        let viewModel = makeViewModel(repository: repository, toastCenter: toastCenter)

        viewModel.language = .pl

        #expect(toastCenter.showsSaveFailure)
    }

    @Test func templateEditSavesOnBack() {
        let repository = FakeMessageTemplateRepository()
        let viewModel = makeViewModel(repository: repository)

        viewModel.customize()
        viewModel.headerText = "Hi"

        #expect(repository.saved.isEmpty)

        viewModel.back()

        #expect(repository.saved.last?.header(for: .uk) == "Hi")
        #expect(viewModel.isEditingTemplate == false)
    }

    @Test func unchangedTemplateSavesNothing() {
        let repository = FakeMessageTemplateRepository()
        let viewModel = makeViewModel(repository: repository)

        viewModel.customize()
        viewModel.back()

        #expect(repository.saved.isEmpty)
    }

    @Test func failedTemplateSaveRetriesOnNextBack() {
        let repository = FakeMessageTemplateRepository()
        repository.failsWrites = true
        let toastCenter = ToastCenter()
        let viewModel = makeViewModel(repository: repository, toastCenter: toastCenter)

        viewModel.customize()
        viewModel.headerText = "Hi"
        viewModel.back()

        #expect(toastCenter.showsSaveFailure)

        repository.failsWrites = false
        viewModel.customize()
        viewModel.back()

        #expect(repository.saved.count == 1)
    }

    @Test func resetHeaderReturnsDefault() {
        let viewModel = makeViewModel()

        viewModel.headerText = "Hi"
        viewModel.resetHeader()

        #expect(viewModel.hasCustomHeader == false)
        #expect(viewModel.headerText == MessageLanguage.uk.defaultHeader)
    }

    @Test(arguments: [
        (99.0, MessageDayStyle.compact), (-3.0, .dash), (2.4, .list),
    ])
    func styleIndexClamps(index: Double, style: MessageDayStyle) {
        let viewModel = makeViewModel()

        viewModel.styleIndex = index

        #expect(viewModel.dayStyle == style)
    }

    @Test func pickOpensContactsAndBackClearsSearch() {
        let viewModel = makeViewModel()

        viewModel.startSending()
        viewModel.searchText = "Ан"
        viewModel.pick("x")

        #expect(isRecipient(viewModel.mode))

        viewModel.pick("a")

        #expect(isContacts(viewModel.mode))

        viewModel.back()
        viewModel.back()

        #expect(isText(viewModel.mode))
        #expect(viewModel.searchText == "")
    }

    private var now: Date {
        TestDate.make(2026, 12, 10, 12)
    }

    private func makeViewModel(
        slots: [Slot] = [],
        repository: FakeMessageTemplateRepository? = nil,
        toastCenter: ToastCenter? = nil
    ) -> SendScheduleViewModel {
        SendScheduleViewModel(
            slots: slots,
            clients: [
                Client(id: "a", name: "Аня", createdAt: now),
                Client(id: "b", name: "Богдана", createdAt: now),
            ],
            now: now,
            toastCenter: toastCenter ?? ToastCenter(),
            fallbackLanguage: .uk,
            repository: repository ?? FakeMessageTemplateRepository()
        )
    }

    private func slot(_ date: String, _ time: String, client: String? = nil) -> Slot {
        Slot(date: date, time: time, clientId: client)
    }

    private func isText(_ mode: SendScheduleMode) -> Bool {
        if case .text = mode { true } else { false }
    }

    private func isRecipient(_ mode: SendScheduleMode) -> Bool {
        if case .recipient = mode { true } else { false }
    }

    private func isContacts(_ mode: SendScheduleMode) -> Bool {
        if case .contacts = mode { true } else { false }
    }
}
