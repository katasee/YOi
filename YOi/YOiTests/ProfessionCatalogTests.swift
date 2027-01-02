import Foundation
import Testing
import UIKit
@testable import YOi

struct ProfessionCatalogTests {
    @Test(arguments: ["uk", "en", "pl"])
    func everyProfessionIsComplete(language: String) throws {
        let professions = try ProfessionCatalog(language: language).professions

        #expect(professions.count == 25)
        #expect(Set(professions.map(\.id)).count == 25)
        #expect(Set(professions.map(\.name)).count == 25)

        for profession in professions {
            let names = profession.services.map { $0.trimmingCharacters(in: .whitespaces).lowercased() }

            #expect(profession.name.isEmpty == false, "\(profession.id)")
            #expect(names.count > profession.preselected, "\(profession.id)")
            #expect(names.contains("") == false, "\(profession.id)")
            #expect(Set(names).count == names.count, "\(profession.id)")
            #expect((2...4).contains(profession.preselected), "\(profession.id)")
            #expect(Service.emojiChoices.contains(profession.emoji), "\(profession.id)")
        }
    }

    @Test func namesFollowTheLanguage() throws {
        let ukrainian = try ProfessionCatalog(language: "uk").professions.first
        let polish = try ProfessionCatalog(language: "pl").professions.first

        #expect(ukrainian?.name == "Нігті")
        #expect(ukrainian?.services.first == "Манікюр з гель-лаком")
        #expect(polish?.name == "Paznokcie")
        #expect(polish?.services.first == "Manicure hybrydowy")
    }

    @Test func everyProfessionHasATileWithItsPicture() throws {
        let catalog = try ProfessionCatalog(language: "uk")
        let ids = catalog.tiles.map(\.id)

        #expect(ids.count == 24)
        #expect(ids.prefix(4) == ["nails", "hair", "barber", "browsAndLashes"])
        #expect(Set(ids) == Set(catalog.professions.map(\.id) + ["browsAndLashes"]).subtracting(["brows", "lashes"]))

        for id in ids + ["other"] {
            #expect(UIImage(named: "profession-\(id)") != nil, "\(id)")
        }
    }

    @Test func browsAndLashesShareOneTile() throws {
        let catalog = try ProfessionCatalog(language: "uk")
        let joined = try #require(catalog.tiles.first { $0.id == "browsAndLashes" })
        let brows = try #require(catalog.professions.first { $0.id == "brows" })
        let lashes = try #require(catalog.professions.first { $0.id == "lashes" })

        #expect(joined.name == "Брови та вії")
        #expect(Set(joined.services) == Set(brows.services + lashes.services))
        #expect(Set(joined.services).count == joined.services.count)
        #expect(joined.preselected == brows.preselected + lashes.preselected)
        let usual = [brows, lashes].flatMap { $0.services.prefix($0.preselected) }
        #expect(Array(joined.services.prefix(joined.preselected)) == usual)
    }

    @Test func anotherLanguageFallsBackToEnglish() throws {
        let german = try ProfessionCatalog(language: "de").professions
        let english = try ProfessionCatalog(language: "en").professions

        #expect(german == english)
        #expect(german.first?.name == "Nails")
    }
}
