struct CabinetState {
    let monthName: String
    let income: CabinetIncome?
    let booking: CabinetBooking
    let statuses: [CabinetTile: CabinetTileStatus]
}
