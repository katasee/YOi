import Testing

@MainActor
func eventually(
    _ condition: () -> Bool,
    sourceLocation: SourceLocation = #_sourceLocation
) async {
    let deadline = ContinuousClock.now.advanced(by: .seconds(2))

    while condition() == false {
        guard ContinuousClock.now < deadline else {
            Issue.record("Condition not met", sourceLocation: sourceLocation)
            return
        }

        try? await Task.sleep(for: .milliseconds(5))
    }
}

@MainActor
func settle() async {
    try? await Task.sleep(for: .milliseconds(50))
}
