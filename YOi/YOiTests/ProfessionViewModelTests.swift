import Testing
@testable import YOi

@MainActor
struct ProfessionViewModelTests {
    @Test func theSameProfessionKeepsTypedPrices() {
        let model = makeModel()
        model.usualServices.services[0].price = 120

        model.confirm()

        #expect(model.usualServices.services[0].price == 120)
    }

    @Test func anotherProfessionBringsItsServicesAndKeepsTheCurrency() {
        let model = makeModel()
        model.usualServices.currency = .eur

        model.selectedIndex = 1
        model.confirm()

        #expect(model.usualServices.services.map(\.name) == ["Стрижка"])
        #expect(model.usualServices.currency == .eur)
    }

    @Test func theRowAfterTheLastProfessionIsOther() {
        let model = makeModel()

        model.selectedIndex = 2
        model.confirm()

        #expect(model.selected == nil)
        #expect(model.usualServices.source == .own)
    }

    private func makeModel() -> ProfessionViewModel {
        ProfessionViewModel(
            professions: [
                Profession(id: "nails", emoji: "💅", name: "Нігті", services: ["Манікюр"], preselected: 1),
                Profession(id: "hair", emoji: "💇‍♀️", name: "Волосся", services: ["Стрижка"], preselected: 1)
            ],
            currency: .pln
        )
    }
}
