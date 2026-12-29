import SwiftUI

struct CabinetTileStatus {
    enum Tone {
        case neutral
        case invite
        case active

        var color: Color {
            switch self {
            case .neutral: Color.textSecondary
            case .invite: Color.wine
            case .active: Color.statusConfirmed
            }
        }
    }

    let text: String
    let tone: Tone
}
