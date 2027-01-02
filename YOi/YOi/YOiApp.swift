import SwiftUI
import FirebaseCore
import FirebaseAppCheck
import GoogleSignIn

private final class AppCheckFactory: NSObject, AppCheckProviderFactory {
    func createProvider(with app: FirebaseApp) -> AppCheckProvider? {
        #if targetEnvironment(simulator)
        AppCheckDebugProvider(app: app)
        #else
        AppAttestProvider(app: app)
        #endif
    }
}

@main
struct YOiApp: App {
    private static let isHostingTests = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    static let isUITesting = ProcessInfo.processInfo.arguments.contains("-uiTesting")

    #if DEBUG
    private static let isShowingSetup = ProcessInfo.processInfo.arguments.contains("-setupFlow")
    #else
    private static let isShowingSetup = false
    #endif

    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    private let repositories: AppRepositories

    init() {
        repositories = Self.makeRepositories()

        guard
            Self.isHostingTests == false,
            Self.isUITesting == false,
            Self.isShowingSetup == false
        else { return }

        AppCheck.setAppCheckProviderFactory(AppCheckFactory())
        FirebaseApp.configure()
        GIDSignIn.sharedInstance.configuration = FirebaseApp.app()?.options.clientID
            .map { GIDConfiguration(clientID: $0) }
    }

    var body: some Scene {
        WindowGroup {
            if Self.isHostingTests {
                Color.clear
            } else if Self.isShowingSetup {
                SetupFlowView(
                    flow: SetupFlow(screen: Self.firstSetupScreen),
                    importModel: Self.makeSetupImport(),
                    reviewModel: Self.makeSetupReview(),
                    servicesModel: Self.makeSetupServices(),
                    professionModel: Self.makeSetupProfession()
                )
            } else {
                RootView(
                    repositories: repositories,
                    notificationTaps: appDelegate.taps,
                    pushRegistrar: appDelegate.pushRegistrar
                )
                .onOpenURL { GIDSignIn.sharedInstance.handle($0) }
            }
        }
    }

    private static var firstSetupScreen: SetupScreen {
        UserDefaults.standard.string(forKey: "setupFlow").flatMap(SetupScreen.init) ?? .welcome
    }

    private static func makeSetupImport() -> ImportViewModel {
        #if DEBUG
        firstSetupScreen == .photo ? .sample : .sampleWithoutPages
        #else
        ImportViewModel(calendars: [], readPage: { _ in 0 })
        #endif
    }

    private static func makeSetupReview() -> ReviewViewModel {
        #if DEBUG
        .sample
        #else
        ReviewViewModel(
            entries: [],
            questions: [],
            profession: nil
        )
        #endif
    }

    private static func makeSetupServices() -> ServicesViewModel {
        #if DEBUG
        ServicesViewModel(services: SetupPreviewData.services, currency: .regional(.current))
        #else
        ServicesViewModel(services: [], currency: .regional(.current))
        #endif
    }

    private static func makeSetupProfession() -> ProfessionViewModel {
        let language = Bundle.main.preferredLocalizations.first ?? "en"

        return ProfessionViewModel(
            professions: (try? ProfessionCatalog(language: language))?.professions ?? [],
            currency: .regional(.current)
        )
    }

    private static func makeRepositories() -> AppRepositories {
        #if DEBUG
        if isUITesting {
            return .fake(now: uiTestingNow)
        }
        #endif

        return .firestore
    }

    #if DEBUG
    private static var uiTestingNow: Date {
        ProcessInfo.processInfo.environment["UITEST_NOW"]
            .flatMap(TimeInterval.init)
            .map(Date.init(timeIntervalSince1970:)) ?? .now
    }
    #endif
}
