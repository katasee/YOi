struct ClientHandle: Hashable {
    let network: ClientNetwork
    let value: String

    var nickname: String {
        "@" + value
    }
}
