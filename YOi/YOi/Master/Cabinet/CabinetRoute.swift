enum CabinetRoute: Hashable {
    case stats
    case services
    case plans
    case calendars
    case calendarSource(CalendarSource)
    case digest
    case onlineBooking
    case profile
}

extension CabinetRoute {
    init(tile: CabinetTile) {
        self = switch tile {
        case .services: .services
        case .plans: .plans
        case .calendars: .calendars
        case .digest: .digest
        }
    }
}
