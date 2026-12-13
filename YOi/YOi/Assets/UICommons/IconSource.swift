import SwiftUI

enum IconSource {
    case symbol(String)
    case asset(ImageResource)

    var image: Image {
        switch self {
        case .symbol(let name): Image(systemName: name)
        case .asset(let resource): Image(resource)
        }
    }
}
