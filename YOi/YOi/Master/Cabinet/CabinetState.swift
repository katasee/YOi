struct CabinetState {
    var monthName: String
    var income: CabinetIncome?
    var booking: CabinetBooking
    var statuses: [CabinetTile: CabinetTileStatus]
}
