import Testing
@testable import YOi

@MainActor
struct CurrencySettingTests {
    @Test func selectSavesTheCurrency() {
        let repository = FakeCurrencyRepository()
        let setting = makeSetting(repository)

        setting.select(.eur)

        #expect(setting.currency == .eur)
        #expect(repository.saved == [.eur])
    }

    @Test func sameCurrencySavesNothing() {
        let repository = FakeCurrencyRepository()
        let setting = makeSetting(repository)

        setting.select(.pln)

        #expect(repository.saved.isEmpty)
    }

    @Test func failedSaveKeepsChoiceAndReports() {
        let repository = FakeCurrencyRepository()
        repository.failsWrites = true
        let toastCenter = ToastCenter()
        let setting = makeSetting(repository, toastCenter: toastCenter)

        setting.select(.eur)

        #expect(setting.currency == .eur)
        #expect(toastCenter.showsSaveFailure)
    }

    private func makeSetting(_ repository: FakeCurrencyRepository, toastCenter: ToastCenter? = nil) -> CurrencySetting {
        CurrencySetting(
            currency: .pln,
            toastCenter: toastCenter ?? ToastCenter(),
            repository: repository
        )
    }
}
