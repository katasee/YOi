import Foundation

#if DEBUG
final class FakeMonthlySummaryRepository: MonthlySummaryRepository {
    private let collection: FakeCollection<MonthlySummary>

    init(summaries: [MonthlySummary] = []) {
        collection = FakeCollection(summaries)
    }

    var summaries: [MonthlySummary] {
        collection.elements
    }

    func observeSummaries() -> AsyncThrowingStream<[MonthlySummary], Error> {
        collection.observe { $0 }
    }

    func fetchSummaryIds() async throws -> Set<String> {
        Set(collection.elements.compactMap(\.id))
    }

    func add(_ summaries: [MonthlySummary]) throws {
        try collection.write { stored in
            for summary in summaries {
                guard let id = summary.id else { continue }
                guard stored.contains(where: { $0.id == id }) == false else { continue }

                stored.append(summary)
            }
        }
    }

    func delete(ids: [String]) throws {
        try collection.write { stored in
            stored.removeAll { $0.id.map(ids.contains) ?? false }
        }
    }

    func failListeners() {
        collection.failListeners()
    }
}
#endif
