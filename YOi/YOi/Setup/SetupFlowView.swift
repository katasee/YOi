import SwiftUI

struct SetupFlowView: View {
    private static let providerName = "Claude"

    @State private var flow: SetupFlow
    @State private var importModel: ImportViewModel
    @State private var reviewModel: ReviewViewModel
    @State private var servicesModel: ServicesViewModel
    @State private var professionModel: ProfessionViewModel

    init(
        flow: SetupFlow,
        importModel: ImportViewModel,
        reviewModel: ReviewViewModel,
        servicesModel: ServicesViewModel,
        professionModel: ProfessionViewModel
    ) {
        _flow = State(initialValue: flow)
        _importModel = State(initialValue: importModel)
        _reviewModel = State(initialValue: reviewModel)
        _servicesModel = State(initialValue: servicesModel)
        _professionModel = State(initialValue: professionModel)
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
                onContinue: leaveImport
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
                onBack: back,
                onContinue: chooseCalendars
            )
        case .review:
            ReviewView(
                model: reviewModel,
                onBack: back,
                onOtherProfession: openProfession,
                onContinue: leaveReview
            )
        case .profession:
            ProfessionView(
                tiles: professionModel.tiles,
                onBack: back,
                onChoose: choose,
                onOther: openOtherProfessions
            )
        case .otherProfessions:
            OtherProfessionsView(
                model: professionModel,
                onBack: back,
                onChoose: choose
            )
        case .services:
            ServicesView(
                model: servicesModel,
                onBack: back,
                onContinue: flow.finishServices
            )
        case .usualServices:
            ServicesView(
                model: professionModel.usualServices,
                onBack: back,
                onContinue: flow.finishServices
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

    private func openProfession() {
        flow.open(.profession)
    }

    private func leaveReview() {
        flow.open(reviewModel.nextScreen)
    }

    private func openSource(_ source: ImportViewModel.Source) {
        switch source {
        case .photo:
            flow.open(.photo)
        case .text:
            flow.open(.text)
        case .calendars(let calendars):
            importModel.openCalendars(calendars)
            flow.open(.calendars)
        }
    }

    private func leaveImport() {
        flow.open(importModel.hasImport ? .review : .profession)
    }

    private func openOtherProfessions() {
        professionModel.query = ""
        flow.open(.otherProfessions)
    }

    private func choose(_ profession: Profession?) {
        professionModel.choose(profession)
        reviewModel.rejectProfession()
        flow.finishProfession(hasBookings: reviewModel.hasBookings)
    }

    private func chooseCalendars() {
        let source = ImportViewModel.Source.calendars(importModel.openedSource)

        if importModel.selectedCalendarIds.isEmpty {
            send(source)
        } else {
            request(source)
        }
    }

    private func request(_ source: ImportViewModel.Source) {
        var isAllowed = false
        withoutPresentationAnimation {
            isAllowed = importModel.request(source)
        }

        if isAllowed {
            send(source)
        }
    }

    private func agree() {
        var source: ImportViewModel.Source?
        withoutPresentationAnimation {
            source = importModel.giveConsent()
        }

        if let source {
            send(source)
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
        case .calendars:
            importModel.confirmCalendars()
            flow.goBack()
        }
    }
}

#if DEBUG
#Preview {
    SetupFlowView(
        flow: SetupFlow(),
        importModel: .sample,
        reviewModel: .sample,
        servicesModel: ServicesViewModel(services: SetupPreviewData.services, currency: .pln),
        professionModel: ProfessionViewModel(catalog: SetupPreviewData.catalog, currency: .pln)
    )
}
#endif
