protocol ConnectionMonitor {
    func observeConnection() -> AsyncStream<Bool>
}
