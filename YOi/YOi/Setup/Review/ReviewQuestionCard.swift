import SwiftUI

struct ReviewQuestionCard: View {
    let question: ImportQuestion
    let model: ReviewViewModel
    let currency: Currency
    let onEdit: (ImportedEntry) -> Void

    var body: some View {
        switch question {
        case .crossedOut(let entry):
            card(Text(verbatim: entry.summary), hintKey: "setup.question.crossedOut") {
                HStack(spacing: ReviewMetrics.Spacing.choices) {
                    ReviewChoiceButton(title: Text("setup.question.crossedOut.keep")) {
                        model.keepCrossedOut(entry)
                    }

                    ReviewChoiceButton(title: Text("setup.entry.delete")) {
                        model.delete(entry.id)
                    }
                }
            }
        case .missingDate(let entry):
            card(Text(verbatim: entry.summary), hintKey: "setup.question.date") {
                ReviewChoiceButton(title: Text("setup.question.date.action")) { onEdit(entry) }
            }
        case .missingTime(let entry):
            card(Text(verbatim: entry.summary), hintKey: "setup.question.time") {
                timeChoices(entry)
            }
        case .missingName(let entry):
            card(Text(verbatim: entry.summary), hintKey: "setup.question.name") {
                ReviewChoiceButton(title: Text("setup.question.name.action")) { onEdit(entry) }
            }
        case .sameTime(let entries):
            card(Text("setup.question.sameTime"), hintKey: "setup.question.sameTime.hint") {
                rows(entries)
            }
        case .tellApart(let entries):
            card(Text("setup.question.tellApart"), hintKey: "setup.question.tellApart.hint") {
                rows(entries)
            }
        case .repeatedNames(let names):
            RepeatedNamesCard(names: names) { onePerson in
                model.answerNames(names, onePerson: onePerson)
            }
        }
    }

    private func card(
        _ title: Text,
        hintKey: LocalizedStringKey,
        @ViewBuilder answers: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: ReviewMetrics.Spacing.card) {
            QuestionHeading(title: title, hintKey: hintKey)

            answers()
        }
        .questionCard()
    }

    private func timeChoices(_ entry: ImportedEntry) -> some View {
        HStack(spacing: ReviewMetrics.Spacing.choices) {
            ForEach(entry.timeChoices, id: \.self) { time in
                ReviewChoiceButton(title: Text(verbatim: DateFormat.displayTime(time))) {
                    model.chooseTime(time, for: entry)
                }
            }

            ReviewChoiceButton(title: Text("setup.question.time.other")) { onEdit(entry) }
        }
    }

    private func rows(_ entries: [ImportedEntry]) -> some View {
        VStack(spacing: 0) {
            ForEach(entries) { entry in
                ReviewEntryRow(entry: entry, currency: currency, onEdit: { onEdit(entry) })
            }
        }
    }
}

#if DEBUG
#Preview {
    let model = ReviewViewModel.sample

    ScrollView {
        VStack(spacing: ReviewMetrics.Spacing.cards) {
            ForEach(model.questions) { question in
                ReviewQuestionCard(
                    question: question,
                    model: model,
                    currency: .pln,
                    onEdit: { _ in }
                )
            }
        }
        .padding()
    }
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
