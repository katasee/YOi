import Foundation

struct ClientPicker {
    static let maxOptions = 5

    var searchText = ""

    func options(from clients: [Client]) -> [BookClientOption] {
        clients
            .bestMatches(for: searchText, limit: Self.maxOptions)
            .map { BookClientOption(client: $0, isSelected: false) }
    }
}
