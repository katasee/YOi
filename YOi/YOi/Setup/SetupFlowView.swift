import SwiftUI

struct SetupFlowView: View {
    private static let providerName = "Claude"

    @State private var flow: SetupFlow
    @State private var importModel: ImportViewModel
    @State private var calendarSource = CalendarSource.iPhone

    init(flow: SetupFlow, importModel: ImportViewModel) {
        _flow = State(initialValue: flow)
        _importModel = State(initialValue: importModel)
    }

    var body: some View {
        ZStack {
            screen
                .id(flow.screen)
                .transition(.opacity)
        }
        .animation(SetupMetrics.screenFade, value: flow.screen)
        .preferredColorScheme(.dark)
        .fullScreenCover(isPresented: .constant(importModel.pendingSource != nil)) {
            ImportConsentPopup(
                providerName: Self.providerName,
                onAgree: agree,
                onDecline: decline
            )
            .presentationBackground(.clear)
        }
    }

    private var back: (() -> Void)? {
        guard flow.canGoBack else { return nil }

        return { flow.goBack() }
    }

    @ViewBuilder
    private var screen: some View {
        switch flow.screen {
        case .welcome:
            WelcomeView(
                isEnabled: true,
                onAppleRequest: { _ in },
                onAppleCompletion: { _ in openBenefits() },
                onGoogle: openBenefits,
                onEmail: openBenefits
            )
        case .benefits:
            BenefitsView(onContinue: openImport)
        case .importing:
            ImportView(
                model: importModel,
                onBack: back,
                onOpen: openSource,
                onNext: leaveImport
            )
        case .photo:
            photo
        case .text:
            TextImportView(
                model: importModel,
                onBack: back,
                onContinue: { request(.text) }
            )
        case .calendars:
            CalendarChoiceView(
                model: importModel,
                source: calendarSource,
                onBack: back,
                onContinue: chooseCalendars
            )
        default:
            SetupScreenLayout(glow: .importing) {
                SetupHeader(progress: flow.screen.progress, onBack: back)
            } footer: {
                EmptyView()
            }
        }
    }

    @ViewBuilder
    private var photo: some View {
        if importModel.isReadingShown {
            PhotoReadingView(
                model: importModel,
                onStop: importModel.stopReading,
                onContinue: openReview
            )
        } else {
            PhotoImportView(
                model: importModel,
                onBack: back,
                onRead: { request(.photo) }
            )
        }
    }

    private func openBenefits() {
        flow.open(.benefits)
    }

    private func openImport() {
        flow.open(.importing)
    }

    private func openReview() {
        flow.open(.review)
    }

    private func openSource(_ source: ImportViewModel.Source) {
        switch source {
        case .photo:
            flow.open(.photo)
        case .text:
            flow.open(.text)
        case .calendars(let calendars):
            calendarSource = calendars
            flow.open(.calendars)
        }
    }

    private func leaveImport() {
        switch importModel.nextStep {
        case .withoutBookings:
            flow.open(.profession)
        case .withoutNotebook, .review:
            openReview()
        }
    }

    private func chooseCalendars() {
        if importModel.hasSelection(in: calendarSource) {
            request(.calendars(calendarSource))
        } else {
            send(.calendars(calendarSource))
        }
    }

    private func request(_ source: ImportViewModel.Source) {
        withoutPresentationAnimation {
            if importModel.request(source) {
                send(source)
            }
        }
    }

    private func agree() {
        withoutPresentationAnimation {
            if let source = importModel.giveConsent() {
                send(source)
            }
        }
    }

    private func decline() {
        withoutPresentationAnimation {
            importModel.declineConsent()
        }
    }

    private func send(_ source: ImportViewModel.Source) {
        switch source {
        case .photo:
            importModel.startReading()
        case .text:
            importModel.sendText()
            openReview()
        case .calendars(let calendars):
            importModel.confirmCalendars(of: calendars)
            flow.goBack()
        }
    }
}

#if DEBUG
#Preview {
    SetupFlowView(flow: SetupFlow(), importModel: .sample)
}
#endif
