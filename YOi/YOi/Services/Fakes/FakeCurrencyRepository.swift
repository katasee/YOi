#if DEBUG
final class FakeCurrencyRepository: CurrencyRepository {
    private(set) var saved: [Currency] = []
    var failsWrites = false

    func save(_ currency: Currency) throws {
        try FakeWriteError.throwIf(failsWrites)
        saved.append(currency)
    }
}
#endif
