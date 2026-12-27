protocol BookingPageRepository {
    func observePage() -> AsyncThrowingStream<BookingPage?, Error>
    func save(_ page: BookingPage) async throws -> BookingPage
    func isSlugFree(_ slug: String) async throws -> Bool
}
