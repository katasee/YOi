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

    init() {
        guard Self.isHostingTests == false else { return }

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
                RootView()
                    .onOpenURL { GIDSignIn.sharedInstance.handle($0) }
            }
        }
    }
}
