import SwiftUI

struct CabinetTileStatus {
    enum Tone {
        case neutral
        case invite
        case active

        var color: Color {
            switch self {
            case .neutral, .active: Color.textSecondary
            case .invite: Color.wine
            }
        }
    }

    let text: String
    let tone: Tone
}
