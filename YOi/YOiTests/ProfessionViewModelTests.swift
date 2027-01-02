import Foundation
import Testing
@testable import YOi

@MainActor
struct ProfessionViewModelTests {
    @Test func sheChoosesAtLeastOne() {
        let model = makeModel()
        #expect(model.canContinue == false)

        model.toggle("nails")
        #expect(model.canContinue)

        model.toggle("nails")
        #expect(model.canContinue == false)
    }

    @Test func severalProfessionsGiveOneListWithoutRepeats() {
        let model = makeModel()
        model.toggle("hair")
        model.toggle("colourist")

        model.confirm()

        let services = model.usualServices.services
        #expect(services.map(\.name) == ["Стрижка", "Тонування", "Фарбування", "Мелірування"])
        #expect(services.map(\.isKept) == [true, true, false, false])
        #expect(services.map(\.emoji) == ["💇‍♀️", "🎨", "💇‍♀️", "🎨"])
    }

    @Test func typedPricesSurviveAnotherChoice() {
        let model = makeModel()
        model.toggle("hair")
        model.confirm()
        model.usualServices.currency = .eur
        model.usualServices.services[0].price = 120

        model.toggle("nails")
        model.confirm()

        let services = model.usualServices.services
        #expect(services.first { $0.name == "Стрижка" }?.price == 120)
        #expect(services.contains { $0.name == "Манікюр" })
        #expect(model.usualServices.currency == .eur)
    }

    @Test func changedTicksSurviveAnotherChoice() {
        let model = makeModel()
        model.toggle("hair")
        model.confirm()
        model.usualServices.services[0].isKept = false
        model.usualServices.services[2].isKept = true

        model.toggle("nails")
        model.confirm()

        let services = model.usualServices.services
        #expect(services.first { $0.name == "Стрижка" }?.isKept == false)
        #expect(services.first { $0.name == "Фарбування" }?.isKept == true)
    }

    @Test func aNewProfessionTicksItsServiceSharedWithAnother() {
        let model = makeModel()
        model.toggle("hair")
        model.confirm()

        model.toggle("colourist")
        model.confirm()

        #expect(model.usualServices.services.first { $0.name == "Тонування" }?.isKept == true)
    }

    @Test func herOwnServiceIsNotRepeatedByAProfession() {
        let model = makeModel()
        model.toggle(ProfessionViewModel.otherId)
        model.confirm()
        model.usualServices.services[0].name = "Манікюр"

        model.toggle("nails")
        model.confirm()

        #expect(model.usualServices.services.map(\.name) == ["Манікюр"])
    }

    @Test func aRemovedProfessionTakesItsServicesButNotHerOwn() {
        let model = makeModel()
        model.toggle("hair")
        model.toggle("nails")
        model.confirm()
        let id = model.usualServices.addEmpty()
        let index = model.usualServices.services.firstIndex { $0.id == id } ?? 0
        model.usualServices.services[index].name = "Плетіння"

        model.toggle("hair")
        model.confirm()

        #expect(model.usualServices.services.map(\.name) == ["Манікюр", "Плетіння"])
    }

    @Test func otherAddsOneEmptyService() {
        let model = makeModel()
        model.toggle(ProfessionViewModel.otherId)
        model.confirm()

        #expect(model.usualServices.source == .own)
        #expect(model.usualServices.services.map(\.isBlank) == [true])

        model.toggle("nails")
        model.confirm()

        #expect(model.usualServices.source == .profession)
        #expect(model.usualServices.services.map(\.isBlank) == [false, true])
    }

    private func makeModel() -> ProfessionViewModel {
        ProfessionViewModel(
            professions: [
                makeProfession("nails", emoji: "💅", services: ["Манікюр"]),
                makeProfession("hair", emoji: "💇‍♀️", services: ["Стрижка", "Тонування", "Фарбування"]),
                makeProfession("colourist", emoji: "🎨", services: ["Тонування", "Мелірування"])
            ],
            currency: .pln
        )
    }

    private func makeProfession(
        _ id: String,
        emoji: String,
        services: [String]
    ) -> Profession {
        Profession(
            id: id,
            emoji: emoji,
            name: id,
            services: services,
            preselected: 1
        )
    }
}
