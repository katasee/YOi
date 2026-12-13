struct ClientHandle: Hashable {
    let network: ClientNetwork
    let value: String

    var nickname: String {
        "@" + value
    }

    var normalized: ClientHandle {
        ClientHandle(network: network, value: Client.normalizedHandle(value, network: network))
    }
}
