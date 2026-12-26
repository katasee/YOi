enum BookingPageError: Error, Equatable {
    case slugTaken
    case invalid(BookingPageField)
    case network
    case generic
}
