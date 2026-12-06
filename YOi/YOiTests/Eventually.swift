import Testing

@MainActor
func eventually(
    _ condition: () -> Bool,
    sourceLocation: SourceLocation = #_sourceLocation
) async {
    for _ in 0..<200 {
        if condition() { return }

        try? await Task.sleep(for: .milliseconds(5))
    }

    Issue.record("Condition not met", sourceLocation: sourceLocation)
}

@MainActor
func settle() async {
    try? await Task.sleep(for: .milliseconds(50))
}
