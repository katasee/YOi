import Testing
@testable import YOi

struct BookingSlugTests {
    @Test(arguments: [
        ("Anna.Nails", "anna.nails"), ("anna nails", "annanails"), ("Аня_nails", "_nails"),
        ("a/b?c", "abc"), (String(repeating: "a", count: 40), String(repeating: "a", count: 30)),
    ])
    func normalizes(typed: String, expected: String) {
        #expect(BookingSlug.normalized(typed) == expected)
    }

    @Test(arguments: ["ann", "anna.nails", "a-1_b", "007", String(repeating: "a", count: 30)])
    func acceptsValidSlug(slug: String) {
        #expect(BookingSlug.problem(in: slug) == nil)
    }

    @Test(arguments: ["", "an", ".anna", "anna-", "Anna", "аня", String(repeating: "a", count: 31)])
    func refusesWrongFormat(slug: String) {
        #expect(BookingSlug.problem(in: slug) == .format)
    }

    @Test(arguments: ["api", "yoi", "support"])
    func refusesReservedSlug(slug: String) {
        #expect(BookingSlug.problem(in: slug) == .unavailable)
    }
}
