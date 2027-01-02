import SwiftUI

struct ReviewView: View {
    let model: ReviewViewModel
    let currency: Currency
    let onBack: (() -> Void)?
    let onOtherProfession: () -> Void
    let onContinue: () -> Void

    @State private var editedEntry: ImportedEntry?

    var body: some View {
        SetupScreenLayout(glow: .review) {
            VStack(alignment: .leading, spacing: 0) {
                SetupHeader(progress: SetupScreen.review.progress, onBack: onBack)

                Text("setup.review.title")
                    .font(.elmsSans(.semiBold, SetupMetrics.FontSize.title))
                    .tracking(SetupMetrics.FontSize.titleTracking)
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(ReviewMetrics.textScale)
                    .padding(.top, ReviewMetrics.Spacing.titleTop)
                    .padding(.bottom, ReviewMetrics.Spacing.titleBottom)

                cards

                if model.bookings.isEmpty == false {
                    ReviewEntryList(
                        titleKey: model.question == nil ? "setup.review.all" : "setup.review.rest",
                        hintKey: "setup.review.hint",
                        entries: model.bookings,
                        currency: currency,
                        onEdit: edit
                    )
                }

                if model.personalEvents.isEmpty == false {
                    ReviewEntryList(
                        titleKey: "setup.review.personal",
                        hintKey: "setup.review.personal.hint",
                        entries: model.personalEvents,
                        currency: currency,
                        onToggle: { model.toggleIncluded($0.id) },
                        onEdit: edit
                    )
                }
            }
            .animation(ReviewMetrics.change, value: model.question?.id)
        } footer: {
            SetupPrimaryButton(
                titleKey: "setup.review.confirm",
                systemImage: "arrow.right",
                isEnabled: model.canConfirm,
                action: onContinue
            )
        }
        .fullScreenCover(item: $editedEntry) { entry in
            EntryFormPopup(
                entry: entry,
                currency: currency,
                onFinish: finishEditing
            )
            .presentationBackground(.clear)
        }
    }

    private var cards: some View {
        VStack(spacing: ReviewMetrics.Spacing.cards) {
            if let profession = model.profession {
                ProfessionCard(
                    profession: profession,
                    isConfirmed: model.isProfessionConfirmed,
                    onConfirm: model.confirmProfession,
                    onReject: onOtherProfession
                )
            }

            if let question = model.question {
                ReviewQuestionCard(
                    question: question,
                    model: model,
                    currency: currency,
                    onEdit: edit
                )
                .id(question.id)
                .transition(.opacity)
            }
        }
    }

    private func edit(_ entry: ImportedEntry) {
        withoutPresentationAnimation {
            editedEntry = entry
        }
    }

    private func finishEditing(_ outcome: EntryFormPopup.Outcome) {
        withoutPresentationAnimation {
            editedEntry = nil
        }

        switch outcome {
        case .saved(let entry):
            model.save(entry)
        case .deleted(let id):
            model.delete(id)
        case .closed:
            break
        }
    }
}

#if DEBUG
#Preview {
    ReviewView(
        model: .sample,
        currency: .pln,
        onBack: {},
        onOtherProfession: {},
        onContinue: {}
    )
    .preferredColorScheme(.dark)
}
#endif
