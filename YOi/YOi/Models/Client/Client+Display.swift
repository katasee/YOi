import Foundation

extension Client {
    var displayName: String {
        presentName ?? handle?.nickname ?? ""
    }

    private var presentName: String? {
        guard let name, name.isEmpty == false else { return nil }

        return name
    }
}
