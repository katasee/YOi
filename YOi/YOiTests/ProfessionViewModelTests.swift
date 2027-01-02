import Testing
@testable import YOi

@MainActor
struct ProfessionViewModelTests {
    @Test func theSameProfessionKeepsTypedPrices() throws {
        let model = try makeModel()
        model.choose(model.tiles[0])
        model.usualServices.services[0].price = 120

        model.choose(model.tiles[0])

        #expect(model.usualServices.services[0].price == 120)
    }

    @Test func anotherProfessionBringsItsServicesAndKeepsTheCurrency() throws {
        let model = try makeModel()
        model.choose(model.tiles[0])
        model.usualServices.currency = .eur

        model.choose(model.tiles[1])

        #expect(model.usualServices.services.map(\.name) == model.tiles[1].services)
        #expect(model.usualServices.currency == .eur)
    }

    @Test func noProfessionStartsWithHerOwnServices() throws {
        let model = try makeModel()
        model.choose(model.tiles[0])

        model.choose(nil)

        #expect(model.usualServices.source == .own)
    }

    private func makeModel() throws -> ProfessionViewModel {
        ProfessionViewModel(catalog: try ProfessionCatalog(language: "uk"), currency: .pln)
    }
}
