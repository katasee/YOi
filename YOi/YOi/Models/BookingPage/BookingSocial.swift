struct BookingSocial: Equatable, Identifiable {
    let network: BookingNetwork
    var contact = ""

    var id: BookingNetwork { network }
}
