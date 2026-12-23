enum BookingPageError: Error, Equatable {
    case slugTaken
    case noOfferedService
    case invalid(BookingPageField)
    case network
    case generic
}
