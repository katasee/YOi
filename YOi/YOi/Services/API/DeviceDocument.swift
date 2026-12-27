struct DeviceDocument: Codable, Equatable {
    enum Environment: String, Codable {
        case sandbox
        case production

        static var current: Environment {
            #if DEBUG
            .sandbox
            #else
            .production
            #endif
        }
    }

    let environment: Environment
    let language: String
}
