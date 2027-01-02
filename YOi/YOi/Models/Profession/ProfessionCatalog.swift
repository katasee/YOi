import Foundation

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

struct ProfessionCatalog {
    private static let firstTileIds = [
        "nails",
        "hair",
        "barber",
        "browsAndLashes",
        "massage",
        "cosmetologist",
        "hairRemoval"
    ]
    private static let browsAndLashesName = LocalizedName(
        uk: "Брови та вії",
        en: "Brows and lashes",
        pl: "Brwi i rzęsy"
    )

    let professions: [Profession]
    let tiles: [Profession]

    init(language: String, bundle: Bundle = .main) throws {
        guard let url = bundle.url(forResource: "professions", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }

        let stored = try JSONDecoder().decode([StoredProfession].self, from: Data(contentsOf: url))
        professions = stored.map { $0.profession(in: language) }

        let browIds = ["brows", "lashes"]
        let browsAndLashes = Self.join(
            professions.filter { browIds.contains($0.id) },
            id: "browsAndLashes",
            name: Self.browsAndLashesName.text(in: language)
        )
        let known = professions.filter { browIds.contains($0.id) == false } + [browsAndLashes]
        let first = Self.firstTileIds.compactMap { id in known.first { $0.id == id } }
        tiles = first + known.filter { first.contains($0) == false }
    }

    private static func join(
        _ parts: [Profession],
        id: String,
        name: String
    ) -> Profession {
        let usual = parts.flatMap { $0.services.prefix($0.preselected) }
        let rest = parts.flatMap { $0.services.dropFirst($0.preselected) }.filter { usual.contains($0) == false }

        return Profession(
            id: id,
            emoji: parts.first?.emoji ?? "",
            name: name,
            services: usual + rest,
            preselected: usual.count
        )
    }
}
