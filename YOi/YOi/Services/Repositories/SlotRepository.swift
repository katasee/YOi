protocol SlotRepository {
    func observeSlots() -> AsyncThrowingStream<[Slot], Error>
    func refusedChanges() -> AsyncStream<RefusedChange>
    func fetchSlots(from: String, to: String) async throws -> [Slot]
    func add(_ slots: [Slot]) throws
    func book(_ window: ShownWindow, _ booking: SlotBooking) throws
    func addBooked(
        _ slots: [Slot],
        _ booking: SlotBooking,
        replacingOnline onlineIds: Set<String>
    ) throws
    func clearBooking(_ window: ShownWindow) throws
    func reschedule(
        _ window: ShownWindow,
        _ booking: SlotBooking,
        toDate date: String,
        time: String
    ) throws
    func delete(_ window: ShownWindow) throws
}
