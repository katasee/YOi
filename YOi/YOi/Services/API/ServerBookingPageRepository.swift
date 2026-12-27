import FirebaseFirestore

final class ServerBookingPageRepository: BookingPageRepository {
    private struct Refusal: Decodable {
        let code: String
        let field: String?
    }

    private let accountRepository: AccountRepository
    private let api: YOiAPI
    private let timeZone: () -> String

    private var db: Firestore { Firestore.firestore() }

    init(
        accountRepository: AccountRepository = FirebaseAccountRepository(),
        api: YOiAPI = YOiAPI(),
        timeZone: @escaping () -> String = { TimeZone.autoupdatingCurrent.identifier }
    ) {
        self.accountRepository = accountRepository
        self.api = api
        self.timeZone = timeZone
    }

    func observePage() -> AsyncThrowingStream<BookingPage?, Error> {
        .listening { onSnapshot in
            try document().addSnapshotListener(includeMetadataChanges: true) { snapshot, error in
                guard Self.isUnconfirmedAbsence(snapshot) == false else { return }

                onSnapshot(snapshot, error)
            }
        } read: { snapshot in
            guard snapshot.exists else { return nil }

            return try snapshot.data(as: BookingPageDocument.self).page
        }
    }

    func save(_ page: BookingPage) async throws -> BookingPage {
        do {
            let idToken = try await accountRepository.idToken()
            let document = BookingPageDocument(page: page, timeZone: timeZone())

            return try await api.saveBookingPage(document, idToken: idToken).page
        } catch {
            throw Self.pageError(error)
        }
    }

    func isSlugFree(_ slug: String) async throws -> Bool {
        do {
            let idToken = try await accountRepository.idToken()

            return try await api.isSlugFree(slug, idToken: idToken)
        } catch {
            throw Self.pageError(error)
        }
    }

    private func document() throws -> DocumentReference {
        try db.userCollection("settings").document("bookingPage")
    }

    private static func isUnconfirmedAbsence(_ snapshot: DocumentSnapshot?) -> Bool {
        guard let snapshot else { return false }

        return snapshot.exists == false && snapshot.metadata.isFromCache
    }

    private static func pageError(_ error: Error) -> BookingPageError {
        switch error {
        case HTTPError.status(409, let body): refusal(in: body)?.code == "slug-taken" ? .slugTaken : .generic
        case HTTPError.status(400, let body): refusedField(in: body).map(BookingPageError.invalid) ?? .generic
        case is URLError, AccountError.network: .network
        default: .generic
        }
    }

    private static func refusedField(in body: Data) -> BookingPageField? {
        guard
            let refusal = refusal(in: body),
            refusal.code == "invalid",
            let field = refusal.field
        else { return nil }

        return BookingPageField(serverName: field)
    }

    private static func refusal(in body: Data) -> Refusal? {
        try? JSONDecoder().decode(Refusal.self, from: body)
    }
}
