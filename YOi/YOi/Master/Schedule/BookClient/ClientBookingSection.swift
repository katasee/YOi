import SwiftUI

struct ClientBookingSection: View {
    @Bindable var choice: ClientBookingChoice
    var focusesGuestOnAppear = false
    let onRegularBooking: () -> Void

    @State private var newClientForm: ClientFormViewModel?
    @State private var newServiceForm: ServiceFormViewModel?

    var body: some View {
        VStack(alignment: .leading, spacing: PopupContainerLayout.rowSpacing) {
            GuestEntry(choice: choice, focusesOnAppear: focusesGuestOnAppear)

            CapsuleButton(
                titleKey: "schedule.book.newClient",
                role: .secondary,
                systemImage: "plus",
                fillsWidth: true,
                action: openNewClientForm
            )

            RegularBookingRow(isEnabled: choice.hasGuest, action: onRegularBooking)

            SectionLabel(titleKey: "schedule.book.service")

            ChoiceChips(
                chips: choice.services,
                onToggle: choice.toggleService,
                add: ChoiceChipsAdd(titleKey: "schedule.book.newService", action: openNewServiceForm),
                reorder: ChoiceChipsReorder(move: choice.moveService, commit: choice.commitServiceOrder)
            )
        }
        .fullScreenCover(item: $newClientForm) { form in
            @Bindable var form = form

            ClientFormPopup(
                fields: $form.fields,
                errors: form.errors,
                isSaving: form.isSaving,
                onSubmit: form.submit,
                blursBackground: true,
                onDismiss: closeNewClientForm
            )
            .onChange(of: form.fields) {
                form.applyMasks()
            }
            .presentationBackground(.clear)
        }
        .newServiceForm($newServiceForm, onSaved: choice.select(newService:))
    }

    private func openNewClientForm() {
        withoutPresentationAnimation {
            newClientForm = choice.makeNewClientForm()
        }
    }

    private func openNewServiceForm() {
        withoutPresentationAnimation {
            newServiceForm = choice.makeNewServiceForm()
        }
    }

    private func closeNewClientForm() {
        if let client = newClientForm?.savedClient {
            choice.select(newClient: client)
        }

        withoutPresentationAnimation {
            newClientForm = nil
        }
    }
}

#if DEBUG
#Preview {
    ClientBookingSection(choice: SchedulePreviewData.bookClient.choice, onRegularBooking: {})
        .padding()
        .background(Color.card)
}
#endif
