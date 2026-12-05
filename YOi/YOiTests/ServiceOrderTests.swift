import Testing
@testable import YOi

struct ServiceOrderTests {
    @Test func sortedByOrderPutsUnpositionedFirstThenPosition() {
        let services = [
            service("p", "Педикюр", position: nil),
            service("a", "Брови", position: nil),
            service("x", "X", position: 1),
            service("y", "Y", position: 0),
            service("z", "A", position: 1),
        ]

        #expect(services.sortedByOrder().map(\.name) == ["Брови", "Педикюр", "Y", "A", "X"])
    }

    @Test func sortedByOrderComparesNumbersInNames() {
        let services = [
            service("b", "Service 10", position: nil),
            service("a", "Service 2", position: nil),
        ]

        #expect(services.sortedByOrder().map(\.name) == ["Service 2", "Service 10"])
    }

    @Test func nextPositionFollowsTheHighest() {
        let services = [
            service("a", "A", position: nil),
            service("b", "B", position: 2),
            service("c", "C", position: 5),
        ]

        #expect(services.nextPosition == 6)
    }

    @Test func nextPositionStartsAtZero() {
        #expect([Service]().nextPosition == 0)
        #expect([service("a", "A", position: nil)].nextPosition == 0)
    }

    @Test func movingDown() {
        #expect(abc.moving("a", to: "c").ids == ["b", "c", "a"])
    }

    @Test func movingUp() {
        #expect(abc.moving("c", to: "a").ids == ["c", "a", "b"])
    }

    @Test(arguments: [("b", "b"), ("q", "a"), ("a", "q")])
    func movingNowhereKeepsOrder(id: String, targetId: String) {
        #expect(abc.moving(id, to: targetId).ids == ["a", "b", "c"])
    }

    private var abc: [Service] {
        [
            service("a", "A", position: 0),
            service("b", "B", position: 1),
            service("c", "C", position: 2),
        ]
    }

    private func service(
        _ id: String,
        _ name: String,
        position: Int?
    ) -> Service {
        Service(
            id: id,
            name: name,
            price: 0,
            position: position
        )
    }
}
