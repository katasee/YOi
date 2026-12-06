import Testing
@testable import YOi

@MainActor
struct PlanFormViewModelTests {
    @Test func addStartsWithDefaultEmoji() {
        let viewModel = PlanFormViewModel(mode: .add)

        #expect(viewModel.name.isEmpty)
        #expect(viewModel.emoji == EventTemplate.defaultEmoji)
        #expect(viewModel.canSubmit == false)
        #expect(viewModel.makeTemplate() == nil)
    }

    @Test func blankNameCannotSubmit() {
        let viewModel = PlanFormViewModel(mode: .add)
        viewModel.name = "   "

        #expect(viewModel.canSubmit == false)
        #expect(viewModel.makeTemplate() == nil)
    }

    @Test func addMakesTrimmedTemplateWithoutId() throws {
        let viewModel = PlanFormViewModel(mode: .add)
        viewModel.name = "  Gym "
        viewModel.emoji = "🥊"

        let template = try #require(viewModel.makeTemplate())

        #expect(template.id == nil)
        #expect(template.name == "Gym")
        #expect(template.emoji == "🥊")
    }

    @Test func editLoadsAndKeepsId() {
        let existing = EventTemplate(id: "t1", emoji: "🦷", name: "Dentist")
        let viewModel = PlanFormViewModel(mode: .edit(existing))

        #expect(viewModel.name == "Dentist")
        #expect(viewModel.emoji == "🦷")

        viewModel.name = "Doctor"
        let template = viewModel.makeTemplate()

        #expect(template?.id == "t1")
        #expect(template?.name == "Doctor")
        #expect(template?.emoji == "🦷")
    }
}
