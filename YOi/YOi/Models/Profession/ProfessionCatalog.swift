import Foundation

struct ProfessionCatalog {
    let professions: [Profession]

    init(language: String, bundle: Bundle = .main) throws {
        guard let url = bundle.url(forResource: "professions", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }

        let stored = try JSONDecoder().decode([StoredProfession].self, from: Data(contentsOf: url))
        professions = stored.map { $0.profession(in: language) }
    }
}

private struct StoredProfession: Decodable {
    let id: String
    let emoji: String
    let name: LocalizedName
    let preselected: Int
    let services: [LocalizedName]

    func profession(in language: String) -> Profession {
        Profession(
            id: id,
            emoji: emoji,
            name: name.text(in: language),
            services: services.map { $0.text(in: language) },
            preselected: preselected
        )
    }
}

private struct LocalizedName: Decodable {
    let uk: String
    let en: String
    let pl: String

    func text(in language: String) -> String {
        switch language {
        case "uk": uk
        case "pl": pl
        default: en
        }
    }
}
