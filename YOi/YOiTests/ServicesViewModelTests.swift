import Foundation
import Testing
@testable import YOi

@MainActor
struct ServicesViewModelTests {
    @Test func aKeptServiceNeedsAPrice() {
        let model = makeModel(ImportedService(name: "Стрижка"))

        #expect(model.canContinue == false)

        model.services[0].isKept = false

        #expect(model.canContinue)
    }

    @Test func aFreeServiceBlocks() {
        let model = makeModel(ImportedService(name: "Стрижка", price: 0))

        #expect(model.canContinue == false)
    }

    @Test(arguments: [
        ("120 zł", "120"),
        ("", ""),
        ("99999999999999999999", "999999")
    ])
    func priceKeepsDigitsOnly(text: String, digits: String) {
        #expect(ImportedService.priceDigits(in: text) == digits)
    }

    @Test func anEmptyNewServiceIsIgnored() {
        let model = makeModel(ImportedService(name: "Стрижка", price: 120))

        _ = model.addEmpty()

        #expect(model.services.count == 2)
        #expect(model.canContinue)
        #expect(model.canAdd == false)
    }

    @Test func aHalfFilledNewServiceBlocks() {
        let model = makeModel()
        _ = model.addEmpty()

        model.services[0].name = "Укладка"
        #expect(model.canContinue == false)

        model.services[0].name = "  "
        model.services[0].price = 90
        #expect(model.canContinue == false)

        model.services[0].name = "Укладка"
        #expect(model.canContinue)
    }

    @Test func professionStartsWithItsUsualServices() {
        let model = ServicesViewModel(profession: makeProfession(), currency: .pln)

        #expect(model.services.map(\.isKept) == [true, true, false])
        #expect(model.services.allSatisfy { $0.price == nil && $0.emoji == "💅" })
        #expect(model.source == .profession)
    }

    @Test func sheMayKeepNoService() {
        let model = ServicesViewModel(profession: makeProfession(), currency: .pln)

        for index in model.services.indices {
            model.services[index].isKept = false
        }

        #expect(model.canContinue)
    }

    @Test func anotherProfessionStartsWithOneEmptyService() {
        let model = ServicesViewModel(profession: nil, currency: .pln)

        #expect(model.source == .own)
        #expect(model.services.map(\.isBlank) == [true])
    }

    private func makeModel(_ services: ImportedService...) -> ServicesViewModel {
        ServicesViewModel(services: services, currency: .pln)
    }

    private func makeProfession() -> Profession {
        Profession(
            id: "nails",
            emoji: "💅",
            name: "Нігті",
            services: ["Манікюр", "Педикюр", "Френч"],
            preselected: 2
        )
    }
}
