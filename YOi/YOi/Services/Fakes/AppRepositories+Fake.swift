import Foundation

#if DEBUG
extension AppRepositories {
    static func fake() -> AppRepositories {
        AppRepositories(
            auth: FakeAuthRepository(profile: fakeProfile),
            slots: FakeSlotRepository(),
            clients: FakeClientRepository(),
            services: FakeServiceRepository(),
            eventTemplates: FakeEventTemplateRepository(),
            events: FakeEventRepository(),
            messageTemplates: FakeMessageTemplateRepository(),
            monthlySummaries: FakeMonthlySummaryRepository(),
            onboarding: FakeOnboardingRepository(),
            currency: FakeCurrencyRepository()
        )
    }

    private static var fakeProfile: UserProfile {
        UserProfile(
            uid: "ui-test",
            name: "Test",
            email: "test@yoi.app",
            onboardingStep: OnboardingStep.finished.rawValue,
            currency: Currency.pln.rawValue
        )
    }
}
#endif
