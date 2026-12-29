import SwiftUI

struct IncomeBar: Shape {
    let share: Double

    func path(in rect: CGRect) -> Path {
        guard share > 0 else { return Path() }

        let width = max(rect.width * min(share, 1), rect.height)

        return Capsule().path(
            in: CGRect(
                x: rect.minX,
                y: rect.minY,
                width: width,
                height: rect.height
            )
        )
    }
}

#if DEBUG
#Preview {
    IncomeBar(share: 0.6)
        .fill(Color.wine)
        .frame(height: 8)
        .background(Color.wineSoft, in: .capsule)
        .padding()
        .background(Color.background)
}
#endif
