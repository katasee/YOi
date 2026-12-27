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

    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    private let repositories: AppRepositories

    init() {
        repositories = Self.makeRepositories()

        guard Self.isHostingTests == false, Self.isUITesting == false else { return }

        AppCheck.setAppCheckProviderFactory(AppCheckFactory())
        FirebaseApp.configure()
        GIDSignIn.sharedInstance.configuration = FirebaseApp.app()?.options.clientID
            .map { GIDConfiguration(clientID: $0) }
    }

    var body: some Scene {
        WindowGroup {
            if Self.isHostingTests {
                Color.clear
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
