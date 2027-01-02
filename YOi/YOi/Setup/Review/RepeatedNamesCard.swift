import SwiftUI

struct RepeatedNamesCard: View {
    let names: [RepeatedName]
    let onDone: (Set<RepeatedName.ID>) -> Void

    @State private var onePerson: Set<RepeatedName.ID>

    init(names: [RepeatedName], onDone: @escaping (Set<RepeatedName.ID>) -> Void) {
        self.names = names
        self.onDone = onDone
        _onePerson = State(initialValue: Set(names.map(\.id)))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: ReviewMetrics.Spacing.card) {
            QuestionHeading(title: Text("setup.question.names"), hintKey: "setup.question.names.hint")

            VStack(spacing: 0) {
                ForEach(names) { repeated in
                    row(repeated)
                }
            }

            ReviewChoiceButton(title: Text("common.action.done"), isSelected: true, action: finish)
        }
        .questionCard()
    }

    private func row(_ repeated: RepeatedName) -> some View {
        Button {
            onePerson.formSymmetricDifference([repeated.id])
        } label: {
            HStack(spacing: ReviewMetrics.Spacing.rowItems) {
                Text(verbatim: repeated.name)
                    .font(.elmsSans(.semiBold, ReviewMetrics.FontSize.row))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)

                Text("setup.question.names.count \(repeated.count)")
                    .font(.elmsSans(.regular, ReviewMetrics.FontSize.hint))
                    .foregroundStyle(SetupPalette.note)
                    .layoutPriority(1)

                Spacer(minLength: 0)

                ReviewTick(isOn: onePerson.contains(repeated.id))
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private func finish() {
        onDone(onePerson)
    }
}

#if DEBUG
#Preview {
    RepeatedNamesCard(
        names: [
            RepeatedName(id: "катя", name: "Катя", count: 3),
            RepeatedName(id: "оля", name: "Оля", count: 2)
        ],
        onDone: { _ in }
    )
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
