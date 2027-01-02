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

    @Test func everyProfessionHasAPicture() throws {
        let ids = try ProfessionCatalog(language: "uk").professions.map(\.id)

        for id in ids + [ProfessionViewModel.otherId] {
            #expect(UIImage(named: "profession-\(id)") != nil, "\(id)")
        }
    }

    @Test func anotherLanguageFallsBackToEnglish() throws {
        let german = try ProfessionCatalog(language: "de").professions
        let english = try ProfessionCatalog(language: "en").professions

        #expect(german == english)
        #expect(german.first?.name == "Nails")
    }
}
