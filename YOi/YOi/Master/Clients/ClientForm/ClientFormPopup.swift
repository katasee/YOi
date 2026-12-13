import SwiftUI

struct ClientFormPopup: View {
    private enum Field {
        case name
        case handle
        case phone
    }

    @Binding var fields: ClientFormFields
    @FocusState private var focusedField: Field?

    let mode: ClientFormMode
    let errors: ClientFormErrors
    let isSaving: Bool
    let onSubmit: () async -> Bool
    let onDelete: (() async -> Bool)?
    let blursBackground: Bool
    let onDismiss: () -> Void

    init(
        fields: Binding<ClientFormFields>,
        mode: ClientFormMode = .add,
        errors: ClientFormErrors,
        isSaving: Bool,
        onSubmit: @escaping () async -> Bool,
        onDelete: (() async -> Bool)? = nil,
        blursBackground: Bool = false,
        onDismiss: @escaping () -> Void
    ) {
        _fields = fields
        self.mode = mode
        self.errors = errors
        self.isSaving = isSaving
        self.onSubmit = onSubmit
        self.onDelete = onDelete
        self.blursBackground = blursBackground
        self.onDismiss = onDismiss
    }

    var body: some View {
        PopupContainer(blursBackground: blursBackground, onDismiss: onDismiss) { dismiss in
            title
            nameInput
            handleInput
            phoneInput
            saveError
            actions(dismiss: dismiss)

            if onDelete != nil {
                Color.hairline
                    .frame(height: ClientsMetrics.Size.dividerHeight)

                ClientDeleteButton(isDisabled: isSaving) {
                    delete(then: dismiss)
                }
            }
        }
        .onAppear(perform: focusFirstFieldIfAdding)
    }

    private var title: some View {
        Text(mode.titleKey)
            .font(.elmsSans(.bold, 18))
            .foregroundStyle(Color.ink)
            .accessibilityAddTraits(.isHeader)
    }

    private var handleInput: some View {
        inputRow(ClientChannelItem.fieldLabelKey(for: fields.network), error: errors.handle) {
            HStack(spacing: ClientsMetrics.Spacing.fieldPrefixSpacing) {
                HandleNetworkMenu(network: $fields.network)

                Text(verbatim: "@")
                    .foregroundStyle(Color.textSecondary)
                    .accessibilityHidden(true)

                TextField("clients.form.instagram.placeholder", text: $fields.handle)
                    .keyboardType(.asciiCapable)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focusedField, equals: .handle)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .phone }
            }
        }
    }

    private var nameInput: some View {
        inputRow("clients.form.name.label", error: errors.name) {
            TextField("clients.form.name.placeholder", text: $fields.name)
                .textInputAutocapitalization(.words)
                .focused($focusedField, equals: .name)
                .submitLabel(.next)
                .onSubmit { focusedField = .handle }
        }
    }

    private var phoneInput: some View {
        VStack(alignment: .leading, spacing: ClientsMetrics.Spacing.fieldLabelSpacing) {
            inputRow("clients.form.phone.label", error: errors.phone) {
                HStack(spacing: ClientsMetrics.Spacing.fieldPrefixSpacing) {
                    PhoneCountryMenu(country: $fields.country)

                    TextField(fields.country.placeholder, text: $fields.phone)
                        .keyboardType(.numberPad)
                        .focused($focusedField, equals: .phone)
                }
            }

            MessengerChips(
                offered: fields.offeredMessengers,
                selected: fields.messengers,
                onToggle: toggleMessenger
            )
            .animation(.default, value: fields.offeredMessengers)
        }
    }

    @ViewBuilder
    private var saveError: some View {
        if let error = errors.save {
            errorLine(error)
        }
    }

    private func actions(dismiss: @escaping () -> Void) -> some View {
        HStack {
            PopupDismissButton(titleKey: "common.action.cancel", action: dismiss)
                .disabled(isSaving)

            Spacer()

            CapsuleButton(
                titleKey: mode.submitKey,
                role: .primary,
                isLoading: isSaving,
                action: { save(then: dismiss) }
            )
        }
    }

    private func save(then dismiss: @escaping () -> Void) {
        focusedField = nil

        Task { @MainActor in
            if await onSubmit() {
                dismiss()
            }
        }
    }

    private func delete(then dismiss: @escaping () -> Void) {
        guard let onDelete else { return }

        Task { @MainActor in
            if await onDelete() {
                dismiss()
            }
        }
    }

    private func toggleMessenger(_ messenger: ClientMessenger) {
        fields.toggle(messenger)
    }

    private func focusFirstFieldIfAdding() {
        guard mode == .add else { return }

        focusedField = .name
    }

    private func inputRow(
        _ labelKey: LocalizedStringKey,
        error: ClientFormError? = nil,
        @ViewBuilder field: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: ClientsMetrics.Spacing.fieldLabelSpacing) {
            SectionLabel(titleKey: labelKey)
                .accessibilityHidden(true)

            field()
                .accessibilityLabel(Text(labelKey))
                .inputFieldStyle()

            if let error {
                errorLine(error)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func errorLine(_ error: ClientFormError) -> some View {
        Text(error.messageKey)
            .font(.elmsSans(.regular, 13))
            .foregroundStyle(Color.destructive)
            .fixedSize(horizontal: false, vertical: true)
    }
}

private extension PhoneCountry {
    var placeholder: String {
        PhoneFormat.grouped(sampleNational, country: self)
    }

    private var sampleNational: String {
        switch self {
        case .poland: "600123456"
        case .ukraine: "501234567"
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var fields = ClientFormFields(
        handle: "olya.nails",
        name: "Оля",
        phone: "50 123",
        messengers: [.viber],
        country: .ukraine
    )

    Color.background
        .overlay {
            ClientFormPopup(
                fields: $fields,
                mode: .edit,
                errors: ClientFormErrors(
                    name: .missingNameOrHandle,
                    handle: .duplicateHandle,
                    phone: .incompletePhone
                ),
                isSaving: false,
                onSubmit: { false },
                onDelete: { true },
                onDismiss: {}
            )
        }
}
#endif
